-- Personal options on top of the ones in init.lua.
vim.o.relativenumber = true
vim.o.swapfile = false
vim.o.tabline = ''

-- Defaults; vim-sleuth adjusts them per buffer.
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.tabstop = 2
vim.o.expandtab = true

if vim.g.neovide then
  vim.g.neovide_cursor_animation_length = 0
  vim.g.neovide_cursor_trail_length = 0
end
