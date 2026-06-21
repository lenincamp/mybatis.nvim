local M = {}

M.defaults = {
  xml_glob = "*-sqlmap.xml",
  root_markers = { ".git", "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", "mvnw", "gradlew" },
  keymaps = true,
  peek_integration = true,
  peek_module = "modules.editor.peek",
  keymap_prefix = "<leader>m",
  on_peek = nil,
}

M.opts = {}

function M.setup(opts)
  M.opts = vim.tbl_deep_extend("force", {}, M.defaults, opts or {})
end

function M.get()
  if not next(M.opts) then
    M.setup({})
  end
  return M.opts
end

return M
