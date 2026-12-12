-- Images go to <git root>/assets, or <file dir>/assets outside a repository.
-- img-clip wants the path relative to the current file.
local function img_dir()
  local file_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local base = vim.fs.root(0, '.git') or file_dir
  local rel = vim.fs.relpath(base, file_dir)
  if not rel or rel == '.' then
    return 'assets'
  end
  return string.rep('../', #vim.split(rel, '/', { plain = true })) .. 'assets'
end

return {
  'HakonHarnes/img-clip.nvim',
  event = 'VeryLazy',
  opts = {
    default = {
      dir_path = img_dir,
      prompt_for_file_name = false,
      relative_to_current_file = true,
    },
  },
  keys = {
    { '<leader>pi', '<cmd>PasteImage<cr>', desc = 'Paste image from system clipboard' },
  },
}
