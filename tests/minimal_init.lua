vim.cmd([[set rtp+=.]])

-- Add plenary to rtp
local plenary_path = vim.fn.expand("~/.local/share/nvim/site/pack/core/opt/plenary.nvim")
if vim.fn.isdirectory(plenary_path) == 1 then
  vim.opt.rtp:append(plenary_path)
  vim.cmd("runtime plugin/plenary.vim")
end
