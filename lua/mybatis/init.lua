local M = {}

local config = require("mybatis.config")
local navigation = require("mybatis.navigation")

function M.setup(opts)
  config.setup(opts)

  local cfg = config.get()
  if cfg.keymaps then
    M.setup_keymaps(cfg)
  end

  if cfg.peek_integration and cfg.peek_module then
    local ok_peek, peek = pcall(require, cfg.peek_module)
    if ok_peek then
      if not cfg.on_peek and type(peek.preview_location) == "function" then
        cfg.on_peek = function(loc)
          return peek.preview_location(loc)
        end
      end
      if type(peek.register_pre_handler) == "function" then
        peek.register_pre_handler("textDocument/definition", function()
          return M.peek_definition()
        end)
      end
    end
  end
end

function M.setup_keymaps(cfg)
  cfg = cfg or config.get()
  local prefix = cfg.keymap_prefix or "<leader>m"

  vim.keymap.set("n", prefix .. "X", function() navigation.java_to_mapper_namespace() end, { desc = "MyBatis: Java -> mapper namespace" })
  vim.keymap.set("n", prefix .. "x", function() navigation.java_to_mapper_statement() end, { desc = "MyBatis: Java -> mapper statement id" })
  vim.keymap.set("n", prefix .. "J", function() navigation.xml_to_java_namespace() end, { desc = "MyBatis: XML -> Java interface" })
  vim.keymap.set("n", prefix .. "j", function() navigation.xml_to_java_method() end, { desc = "MyBatis: XML -> Java method" })
  vim.keymap.set("n", prefix .. "p", function() navigation.xml_to_java_parameter_type() end, { desc = "MyBatis: XML -> parameterType class" })
end

-- Public API

function M.java_to_mapper_namespace(opts)
  navigation.java_to_mapper_namespace(opts)
end

function M.java_to_mapper_statement(opts)
  navigation.java_to_mapper_statement(opts)
end

function M.xml_to_java_namespace(opts)
  navigation.xml_to_java_namespace(opts)
end

function M.xml_to_java_method(opts)
  navigation.xml_to_java_method(opts)
end

function M.xml_to_java_parameter_type(opts)
  navigation.xml_to_java_parameter_type(opts)
end

function M.peek_definition()
  return navigation.peek_definition()
end

return M
