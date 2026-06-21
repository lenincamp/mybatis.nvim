-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local java_context = require("mybatis.java_context")

describe("mybatis.java_context", function()
  local function set_buffer_lines(lines, filetype, name)
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].filetype = filetype or "java"
    if name then
      vim.api.nvim_buf_set_name(buf, name)
    end
    return buf
  end

  describe("ensure_java_buffer", function()
    it("returns true for java filetype", function()
      local buf = set_buffer_lines({}, "java")
      assert.is_true(java_context.ensure_java_buffer())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns false for non-java filetype", function()
      local notified
      vim.notify = function(msg) notified = msg end
      local buf = set_buffer_lines({}, "xml")
      assert.is_false(java_context.ensure_java_buffer())
      assert.truthy(notified and notified:find("Java"))
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("current_fqn", function()
    it("extracts fully qualified name from package + classname", function()
      local tmp = vim.fn.tempname() .. "/UserMapper.java"
      vim.fn.mkdir(vim.fn.fnamemodify(tmp, ":h"), "p")
      vim.fn.writefile({
        "package com.example.mapper;",
        "",
        "public interface UserMapper {",
        "}",
      }, tmp)

      vim.cmd("edit " .. vim.fn.fnameescape(tmp))
      local fqn = java_context.current_fqn()
      assert.equals("com.example.mapper.UserMapper", fqn)
      vim.cmd("bdelete!")
      vim.fn.delete(tmp)
    end)

    it("returns class name alone when no package", function()
      local tmp = vim.fn.tempname() .. "/Simple.java"
      vim.fn.mkdir(vim.fn.fnamemodify(tmp, ":h"), "p")
      vim.fn.writefile({
        "public class Simple {",
        "}",
      }, tmp)

      vim.cmd("edit " .. vim.fn.fnameescape(tmp))
      local fqn = java_context.current_fqn()
      assert.equals("Simple", fqn)
      vim.cmd("bdelete!")
      vim.fn.delete(tmp)
    end)

    it("returns nil for unnamed buffer", function()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      vim.bo[buf].filetype = "java"
      assert.is_nil(java_context.current_fqn())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("statement_ref_near_cursor", function()
    it("finds statement ref on current line", function()
      local buf = set_buffer_lines({
        "public void doStuff() {",
        '  session.selectOne("com.example.Mapper.doQuery");',
        "}",
      }, "java", vim.fn.tempname() .. "/Test.java")

      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      local ns, id = java_context.statement_ref_near_cursor()
      assert.equals("com.example.Mapper", ns)
      assert.equals("doQuery", id)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("finds statement ref above cursor within radius", function()
      local lines = { "public void method() {" }
      table.insert(lines, '  session.selectList("com.example.Mapper.getAll");')
      for i = 1, 5 do
        table.insert(lines, "  // line " .. i)
      end
      table.insert(lines, "}")

      local buf = set_buffer_lines(lines, "java", vim.fn.tempname() .. "/Test.java")
      vim.api.nvim_win_set_cursor(0, { 5, 0 })
      local ns, id = java_context.statement_ref_near_cursor()
      assert.equals("com.example.Mapper", ns)
      assert.equals("getAll", id)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("returns nil when no ref in radius", function()
      local lines = {}
      for i = 1, 100 do
        table.insert(lines, "  // comment " .. i)
      end

      local buf = set_buffer_lines(lines, "java", vim.fn.tempname() .. "/Test.java")
      vim.api.nvim_win_set_cursor(0, { 50, 0 })
      local ns, id = java_context.statement_ref_near_cursor()
      assert.is_nil(ns)
      assert.is_nil(id)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  describe("project_root", function()
    it("finds project root from pom.xml marker", function()
      local dir = vim.fn.tempname()
      vim.fn.mkdir(dir .. "/src/main/java", "p")
      vim.fn.writefile({}, dir .. "/pom.xml")
      local java_file = dir .. "/src/main/java/Test.java"
      vim.fn.writefile({ "class Test {}" }, java_file)

      vim.cmd("edit " .. vim.fn.fnameescape(java_file))
      local root = java_context.project_root()
      assert.equals(dir, root)
      vim.cmd("bdelete!")
      vim.fn.delete(dir, "rf")
    end)
  end)
end)
