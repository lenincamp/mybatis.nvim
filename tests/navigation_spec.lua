-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local navigation = require("mybatis.navigation")

describe("mybatis.navigation", function()
  describe("peek_definition", function()
    it("returns false for unsupported filetype", function()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      vim.bo[buf].filetype = "lua"
      assert.is_false(navigation.peek_definition())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("attempts java navigation for java filetype", function()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      vim.bo[buf].filetype = "java"
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "// no refs here" })
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      -- Should return false since no valid context
      assert.is_false(navigation.peek_definition())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    it("attempts xml navigation for xml filetype", function()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      vim.bo[buf].filetype = "xml"
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "<root></root>" })
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      -- Should return false since no mapper context
      assert.is_false(navigation.peek_definition())
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)
end)
