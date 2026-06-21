-- Test helper: add plugin lua path
local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
package.path = plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua;" .. package.path

local mybatis = require("mybatis")

describe("mybatis (init)", function()
  describe("setup", function()
    it("initializes without errors", function()
      assert.has_no.errors(function()
        mybatis.setup({})
      end)
    end)

    it("sets up keymaps by default", function()
      mybatis.setup({})
      local map = vim.fn.maparg("<leader>mx", "n", false, true)
      assert.truthy(map and map.lhs ~= "")
      assert.truthy(map.desc:find("MyBatis"))
    end)

    it("does not set keymaps when keymaps=false", function()
      -- Use a unique prefix that was never registered
      mybatis.setup({ keymaps = false, keymap_prefix = "<leader>Q" })
      local map = vim.fn.maparg("<leader>Qx", "n", false, true)
      assert.truthy(not map or not map.lhs or map.lhs == "")
    end)

    it("uses custom keymap prefix", function()
      mybatis.setup({ keymap_prefix = "<leader>M" })
      local map = vim.fn.maparg("<leader>Mx", "n", false, true)
      assert.truthy(map and map.lhs ~= "")
      assert.truthy(map.desc:find("MyBatis"))
    end)
  end)

  describe("public API", function()
    it("exposes navigation functions", function()
      assert.is_function(mybatis.java_to_mapper_namespace)
      assert.is_function(mybatis.java_to_mapper_statement)
      assert.is_function(mybatis.xml_to_java_namespace)
      assert.is_function(mybatis.xml_to_java_method)
      assert.is_function(mybatis.xml_to_java_parameter_type)
      assert.is_function(mybatis.peek_definition)
    end)
  end)
end)
