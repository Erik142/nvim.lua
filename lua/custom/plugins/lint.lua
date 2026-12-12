return {
  'mfussenegger/nvim-lint',
  -- BufReadPre: loading on BufReadPost runs before filetype detection,
  -- so the first buffer would be linted with an empty filetype
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'
    lint.linters_by_ft = {
      yaml = { 'yamllint' },
    }

    -- checkpatch reads the file from disk, so it runs on read and write only.
    -- Without --strict: the default level is what most maintainers ask for.
    local checkpatch = lint.linters.checkpatch
    checkpatch.args = { '--terse', '--file' }

    -- the kernel tree around buf, found from its own scripts/checkpatch.pl
    local function kernel_root(buf)
      return vim.fs.root(buf, function(name, path)
        return name == 'MAINTAINERS' and vim.fn.executable(path .. '/scripts/checkpatch.pl') == 1
      end)
    end

    local group = vim.api.nvim_create_augroup('lint', { clear = true })
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
      group = group,
      callback = function(args)
        if vim.bo[args.buf].modifiable then
          lint.try_lint()
        end
      end,
    })
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
      group = group,
      pattern = { '*.c', '*.h' },
      callback = function(args)
        local root = kernel_root(args.buf)
        if root then
          checkpatch.cmd = root .. '/scripts/checkpatch.pl'
          lint.try_lint('checkpatch', { cwd = root })
        end
      end,
    })
  end,
}
