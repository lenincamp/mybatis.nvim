-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local config = require("mybatis.config")

describe("mybatis.config", function()
  before_each(function()
    config.opts = {}
  end)

  describe("setup", function()
    it("uses defaults when no opts provided", function()
      config.setup({})
      local cfg = config.get()
      assert.equals("*-sqlmap.xml", cfg.xml_glob)
      assert.is_true(cfg.keymaps)
      assert.is_true(cfg.peek_integration)
      assert.equals("<leader>m", cfg.keymap_prefix)
      assert.is_nil(cfg.on_peek)
    end)

    it("overrides defaults with user opts", function()
      config.setup({
        xml_glob = "*.xml",
        keymaps = false,
        keymap_prefix = "<leader>b",
      })
      local cfg = config.get()
      assert.equals("*.xml", cfg.xml_glob)
      assert.is_false(cfg.keymaps)
      assert.equals("<leader>b", cfg.keymap_prefix)
    end)

    it("deep-extends root_markers", function()
      config.setup({
        root_markers = { ".git", "custom.marker" },
      })
      local cfg = config.get()
      assert.equals(2, #cfg.root_markers)
      assert.equals(".git", cfg.root_markers[1])
      assert.equals("custom.marker", cfg.root_markers[2])
    end)

    it("accepts on_peek callback", function()
      local called = false
      config.setup({
        on_peek = function()
          called = true
          return true
        end,
      })
      local cfg = config.get()
      assert.is_function(cfg.on_peek)
      cfg.on_peek({})
      assert.is_true(called)
    end)
  end)

  describe("get", function()
    it("auto-initializes if not setup", function()
      local cfg = config.get()
      assert.equals("*-sqlmap.xml", cfg.xml_glob)
    end)
  end)
end)
