-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local parser = require("mybatis.parser")

describe("mybatis.parser", function()
  describe("trim", function()
    it("removes leading and trailing whitespace", function()
      assert.equals("hello", parser.trim("  hello  "))
      assert.equals("world", parser.trim("\tworld\n"))
      assert.equals("", parser.trim("   "))
    end)
  end)

  describe("regex_escape", function()
    it("escapes regex metacharacters", function()
      assert.equals("com\\.example\\.Mapper", parser.regex_escape("com.example.Mapper"))
      assert.equals("test\\(1\\)", parser.regex_escape("test(1)"))
      assert.equals("a\\+b\\*c", parser.regex_escape("a+b*c"))
    end)
  end)

  describe("normalize_java_type_name", function()
    it("returns nil for empty/nil input", function()
      assert.is_nil(parser.normalize_java_type_name(nil))
      assert.is_nil(parser.normalize_java_type_name(""))
      assert.is_nil(parser.normalize_java_type_name("   "))
    end)

    it("trims whitespace", function()
      assert.equals("com.example.Mapper", parser.normalize_java_type_name("  com.example.Mapper  "))
    end)

    it("removes quotes", function()
      assert.equals("com.example.Mapper", parser.normalize_java_type_name("'com.example.Mapper'"))
      assert.equals("com.example.Mapper", parser.normalize_java_type_name('"com.example.Mapper"'))
    end)

    it("converts slashes to dots", function()
      assert.equals("com.example.Mapper", parser.normalize_java_type_name("com/example/Mapper"))
    end)

    it("removes .java suffix", function()
      assert.equals("com.example.Mapper", parser.normalize_java_type_name("com.example.Mapper.java"))
    end)

    it("removes array brackets", function()
      assert.equals("java.lang.String", parser.normalize_java_type_name("java.lang.String[]"))
    end)
  end)

  describe("mapper_namespace_pattern", function()
    it("builds namespace regex pattern", function()
      local pattern = parser.mapper_namespace_pattern("com.example.UserMapper")
      assert.truthy(pattern:find("namespace"))
      assert.truthy(pattern:find("com\\.example\\.UserMapper"))
    end)
  end)

  describe("statement_id_pattern", function()
    it("builds statement id regex pattern", function()
      local pattern = parser.statement_id_pattern("getUserById")
      assert.truthy(pattern:find("select|insert|update|delete"))
      assert.truthy(pattern:find("getUserById"))
    end)

    it("escapes special characters in id", function()
      local pattern = parser.statement_id_pattern("get.user")
      assert.truthy(pattern:find("get\\.user"))
    end)
  end)

  describe("statement_ref_from_text", function()
    it("extracts session.selectOne reference", function()
      local ns, id = parser.statement_ref_from_text('session.selectOne("com.example.Mapper.getUserById")')
      assert.equals("com.example.Mapper", ns)
      assert.equals("getUserById", id)
    end)

    it("extracts session.selectList reference", function()
      local ns, id = parser.statement_ref_from_text('session.selectList("com.example.Mapper.getAll")')
      assert.equals("com.example.Mapper", ns)
      assert.equals("getAll", id)
    end)

    it("extracts plain quoted namespace.method", function()
      local ns, id = parser.statement_ref_from_text('"com.example.Mapper.insertUser"')
      assert.equals("com.example.Mapper", ns)
      assert.equals("insertUser", id)
    end)

    it("returns nil for non-matching text", function()
      local ns, id = parser.statement_ref_from_text("hello world")
      assert.is_nil(ns)
      assert.is_nil(id)
    end)

    it("returns nil for empty string", function()
      local ns, id = parser.statement_ref_from_text("")
      assert.is_nil(ns)
      assert.is_nil(id)
    end)
  end)

  describe("namespace_looks_like_package", function()
    it("returns true for package-like namespace", function()
      assert.is_true(parser.namespace_looks_like_package("com.example.mapper"))
    end)

    it("returns false for class-like namespace", function()
      assert.is_false(parser.namespace_looks_like_package("com.example.Mapper"))
    end)

    it("returns false for nil", function()
      assert.is_false(parser.namespace_looks_like_package(nil))
    end)

    it("returns false for empty", function()
      assert.is_false(parser.namespace_looks_like_package(""))
    end)
  end)

  describe("best_java_usage_match", function()
    it("returns nil for empty items", function()
      assert.is_nil(parser.best_java_usage_match({}, "token", "method"))
    end)

    it("returns first item when no scoring differences", function()
      local items = {
        { text = "line one", filename = "a.java", lnum = 1, col = 1 },
        { text = "line two", filename = "b.java", lnum = 2, col = 1 },
      }
      local result = parser.best_java_usage_match(items, "other", "other")
      assert.equals("a.java", result.filename)
    end)

    it("prefers items with session.select", function()
      local items = {
        { text = "import com.Mapper", filename = "a.java", lnum = 1, col = 1 },
        { text = 'session.selectOne("com.Mapper.get")', filename = "b.java", lnum = 2, col = 1 },
      }
      local result = parser.best_java_usage_match(items, "com.Mapper.get", "get")
      assert.equals("b.java", result.filename)
    end)

    it("prefers items containing token", function()
      local items = {
        { text = "unrelated code", filename = "a.java", lnum = 1, col = 1 },
        { text = "com.Mapper.get called", filename = "b.java", lnum = 2, col = 1 },
      }
      local result = parser.best_java_usage_match(items, "com.Mapper.get", "get")
      assert.equals("b.java", result.filename)
    end)
  end)
end)
