-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local search = require("mybatis.search")

describe("mybatis.search", function()
  describe("parse_vimgrep_lines", function()
    it("parses standard vimgrep format", function()
      local lines = {
        "/path/to/File.java:10:5:  public void method() {",
        "/path/to/Other.java:20:1:import com.example;",
      }
      local items = search.parse_vimgrep_lines(lines)
      assert.equals(2, #items)
      assert.equals("/path/to/File.java", items[1].filename)
      assert.equals(10, items[1].lnum)
      assert.equals(5, items[1].col)
      assert.equals("  public void method() {", items[1].text)
      assert.equals("/path/to/Other.java", items[2].filename)
      assert.equals(20, items[2].lnum)
      assert.equals(1, items[2].col)
    end)

    it("handles empty lines", function()
      local items = search.parse_vimgrep_lines({})
      assert.equals(0, #items)
    end)

    it("skips malformed lines", function()
      local lines = {
        "not a vimgrep line",
        "/valid/File.java:5:3:content",
        "another bad line",
      }
      local items = search.parse_vimgrep_lines(lines)
      assert.equals(1, #items)
      assert.equals("/valid/File.java", items[1].filename)
    end)

    it("handles Windows-style paths with colons", function()
      local lines = {
        "C:/Users/dev/File.java:15:8:some text",
      }
      local items = search.parse_vimgrep_lines(lines)
      assert.equals(1, #items)
      assert.equals("C:/Users/dev/File.java", items[1].filename)
    end)
  end)

  describe("first_vimgrep_item", function()
    it("returns first parsed item", function()
      local lines = {
        "/a.java:1:1:first",
        "/b.java:2:2:second",
      }
      local item = search.first_vimgrep_item(lines)
      assert.equals("/a.java", item.filename)
      assert.equals(1, item.lnum)
    end)

    it("returns nil for empty input", function()
      assert.is_nil(search.first_vimgrep_item({}))
    end)

    it("returns nil for unparseable input", function()
      assert.is_nil(search.first_vimgrep_item({ "garbage" }))
    end)
  end)
end)
