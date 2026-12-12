-- Point clangd at a compile_commands.json outside its own search
-- (<root>/ and <root>/build/), and restart clangd when a different one
-- becomes the newest. Regenerating the one in use needs no restart:
-- clangd reloads it by itself.
local M = {}

local SKIP = { node_modules = true, third_party = true }
local chosen = {} -- root_dir -> dir passed to clangd, or false for clangd's own search
local timer

local function find(root)
  if vim.uv.fs_stat(root .. '/compile_commands.json') or vim.uv.fs_stat(root .. '/build/compile_commands.json') then
    return false
  end
  local best, best_mtime = false, -1
  for name, type in
    vim.fs.dir(root, {
      depth = 4,
      skip = function(dir)
        local b = vim.fs.basename(dir)
        return not (b:match '^%.' or SKIP[b])
      end,
    })
  do
    if (type == 'file' or type == 'link') and vim.fs.basename(name) == 'compile_commands.json' then
      local st = vim.uv.fs_stat(root .. '/' .. name)
      local mtime = st and (st.mtime.sec + st.mtime.nsec / 1e9) or -1
      if mtime > best_mtime then
        best, best_mtime = vim.fs.dirname(root .. '/' .. name), mtime
      end
    end
  end
  return best
end

function M.before_init(params, config)
  local root = config.root_dir
  if not root then
    return
  end
  chosen[root] = find(root)
  if chosen[root] then
    params.initializationOptions = vim.tbl_extend('force', params.initializationOptions or {}, {
      compilationDatabasePath = chosen[root],
    })
  end
end

function M.check()
  for _, client in ipairs(vim.lsp.get_clients { name = 'clangd' }) do
    local root = client.root_dir
    if root and chosen[root] ~= nil and find(root) ~= chosen[root] then
      vim.notify('clangd: compile_commands.json changed, restarting', vim.log.levels.INFO)
      vim.cmd 'lsp restart clangd'
      return
    end
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave', 'ShellCmdPost' }, {
    group = vim.api.nvim_create_augroup('clangd-cdb', { clear = true }),
    callback = function()
      if #vim.lsp.get_clients { name = 'clangd' } == 0 then
        return
      end
      timer = timer or vim.uv.new_timer()
      timer:stop()
      timer:start(300, 0, vim.schedule_wrap(M.check))
    end,
  })
end

return M
