-- Personal keymaps on top of the ones in init.lua.
vim.keymap.set('i', 'kj', '<Esc>')
vim.keymap.set('i', 'jk', '<Esc>')

-- `:` from Visual mode inserts the '<,'> range, so the selection is filtered.
vim.keymap.set('x', '<leader>T', ":!column -t -s '|'<CR>", { desc = 'Align [T]able columns on |' })
