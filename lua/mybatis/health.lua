local M = {}

function M.check()
  vim.health.start("mybatis.nvim")

  -- Check Neovim version
  if vim.fn.has("nvim-0.10") == 1 then
    vim.health.ok("Neovim >= 0.10")
  else
    vim.health.error("Neovim >= 0.10 required")
  end

  -- Check ripgrep
  if vim.fn.executable("rg") == 1 then
    local result = vim.system({ "rg", "--version" }, { text = true }):wait()
    local version = (result.stdout or ""):match("^(%S+%s+%S+)")
    vim.health.ok("ripgrep found: " .. (version or "unknown version"))
  else
    vim.health.error("ripgrep (rg) not found in PATH", {
      "Install ripgrep: https://github.com/BurntSushi/ripgrep#installation",
    })
  end

  -- Check treesitter xml parser
  local has_xml_parser = pcall(vim.treesitter.language.inspect, "xml")
  if has_xml_parser then
    vim.health.ok("Treesitter xml parser installed (SQL injection active)")
  else
    vim.health.warn("Treesitter xml parser not installed", {
      "SQL highlighting inside mapper XML requires the xml parser.",
      "Install with: :TSInstall xml",
    })
  end

  -- Check configuration
  local config = require("mybatis.config")
  local cfg = config.get()
  vim.health.ok("xml_glob: " .. cfg.xml_glob)
  vim.health.ok("keymap_prefix: " .. cfg.keymap_prefix)
  vim.health.ok("keymaps: " .. tostring(cfg.keymaps))
  vim.health.ok("on_peek: " .. (cfg.on_peek and "configured" or "not set"))
end

return M
