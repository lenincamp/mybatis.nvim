-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local locations = require("mybatis.locations")

describe("mybatis.locations", function()
  describe("open_items_loclist", function()
    it("returns false for empty items", function()
      assert.is_false(locations.open_items_loclist({}, "title"))
    end)

    it("populates location list with items", function()
      local items = {
        { filename = "a.java", lnum = 1, col = 1, text = "line one" },
        { filename = "b.java", lnum = 5, col = 3, text = "line five" },
      }
      locations.open_items_loclist(items, "test loclist")
      local loclist = vim.fn.getloclist(0)
      assert.equals(2, #loclist)
      vim.cmd("lclose")
    end)

    it("opens first item with open_single option for single result", function()
      local items = {
        { filename = vim.fn.tempname() .. ".java", lnum = 1, col = 1, text = "only" },
      }
      vim.fn.writefile({ "single line" }, items[1].filename)
      locations.open_items_loclist(items, "single", { open_single = true })
      vim.fn.delete(items[1].filename)
    end)
  end)

  describe("open_or_peek", function()
    it("returns false for nil location", function()
      assert.is_false(locations.open_or_peek(nil, {}))
    end)

    it("returns false for location without filename", function()
      assert.is_false(locations.open_or_peek({ lnum = 1 }, {}))
    end)

    it("opens file and positions cursor", function()
      local tmp = vim.fn.tempname() .. ".java"
      vim.fn.writefile({ "line1", "line2", "line3" }, tmp)

      locations.open_or_peek({ filename = tmp, lnum = 2, col = 3 }, {})
      assert.equals(tmp, vim.api.nvim_buf_get_name(0))
      local pos = vim.api.nvim_win_get_cursor(0)
      assert.equals(2, pos[1])
      assert.equals(2, pos[2]) -- col is 0-based in cursor

      vim.cmd("bdelete!")
      vim.fn.delete(tmp)
    end)

    it("calls on_peek callback when peek is true", function()
      local config = require("mybatis.config")
      local peeked = nil
      config.setup({
        on_peek = function(loc)
          peeked = loc
          return true
        end,
      })

      local result = locations.open_or_peek(
        { filename = "test.java", lnum = 5, col = 1 },
        { peek = true, title = "test peek" }
      )

      assert.is_true(result)
      assert.equals("test.java", peeked.filename)
      assert.equals(5, peeked.lnum)
      assert.equals("test peek", peeked.title)

      config.setup({})
    end)
  end)
end)
