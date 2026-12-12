-- :ClangdKernelConfig[!] writes templates/linux-kernel.clangd as .clangd at the
-- root of the kernel tree around the current buffer (else its git root or the
-- cwd), then restarts clangd. ! overwrites an existing .clangd.
vim.api.nvim_create_user_command('ClangdKernelConfig', function(opts)
  local start = vim.api.nvim_buf_get_name(0)
  if start == '' then
    start = vim.fn.getcwd()
  end
  local root = vim.fs.root(start, function(name, path)
    return name == 'MAINTAINERS' and vim.uv.fs_stat(path .. '/Kbuild') ~= nil
  end)
  if not root then
    root = vim.fs.root(start, '.git') or vim.fn.getcwd()
    vim.notify('No kernel tree found; using ' .. root, vim.log.levels.WARN)
  end

  local dest = root .. '/.clangd'
  if vim.uv.fs_stat(dest) and not opts.bang then
    vim.notify(dest .. ' exists; use :ClangdKernelConfig! to overwrite', vim.log.levels.ERROR)
    return
  end
  local ok, err = vim.uv.fs_copyfile(vim.fn.stdpath 'config' .. '/templates/linux-kernel.clangd', dest)
  if not ok then
    vim.notify('Copy failed: ' .. err, vim.log.levels.ERROR)
    return
  end

  local msg = 'Wrote ' .. dest
  if vim.system({ 'git', '-C', root, 'check-ignore', '-q', '.clangd' }):wait().code == 1 then
    msg = msg .. ' (not git-ignored: add it to .git/info/exclude)'
  end
  vim.notify(msg)
  if #vim.lsp.get_clients { name = 'clangd' } > 0 then
    vim.cmd 'lsp restart clangd'
  end
end, { bang = true, desc = 'Write a .clangd for a GCC-built Linux kernel tree' })
