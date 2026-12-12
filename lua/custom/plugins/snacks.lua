-- Snacks centers each header line on its own; pad them to one width so the
-- ASCII art keeps its shape.
local function block(text)
  local lines = vim.split(text, '\n')
  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l))
  end
  for i, l in ipairs(lines) do
    lines[i] = l .. string.rep(' ', width - vim.fn.strdisplaywidth(l))
  end
  return table.concat(lines, '\n')
end

local header = [==[
 _____ _         _                       _ _                        _
|_   _| |       | |                     ( ) |                      | |
  | | | |_    __| | ___   ___  ___ _ __ |/| |_  __      _____  _ __| | __
  | | | __|  / _` |/ _ \ / _ \/ __| '_ \  | __| \ \ /\ / / _ \| '__| |/ /
 _| |_| |_  | (_| | (_) |  __/\__ \ | | | | |_   \ V  V / (_) | |  |   < _ _ _
|_____|\__|  \__,_|\___/ \___||___/_| |_| _\__|   \_/\_/_\___/|_|  |_|\_(_|_|_)                     _
          /\             | | |_   _|     | |           ( ) |   | |                                 | |
         /  \   _ __   __| |   | |     __| | ___  _ __ |/| |_  | | ___ __   _____      __ __      _| |__  _   _
        / /\ \ | '_ \ / _` |   | |    / _` |/ _ \| '_ \  | __| | |/ / '_ \ / _ \ \ /\ / / \ \ /\ / / '_ \| | | |
 _ _ _ / ____ \| | | | (_| |  _| |_  | (_| | (_) | | | | | |_  |   <| | | | (_) \ V  V /   \ V  V /| | | | |_| |
(_|_|_)_/    \_\_| |_|\__,_| |_____|  \__,_|\___/|_| |_|  \__| |_|\_\_| |_|\___/ \_/\_/     \_/\_/ |_| |_|\__, |
                                                                                                           __/ |
                                                                                                          |___/

                                         (╯°□°)╯︵ ┻━┻]==]

return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    picker = { enabled = true, main = { file = false, current = true } },
    indent = { enabled = true },
    image = { enabled = true },
    dashboard = {
      width = 60,
      preset = {
        header = block(header),
        -- stylua: ignore
        keys = {
          { icon = ' ', key = 'e', desc = 'New file', action = ':ene | startinsert' },
          { icon = ' ', key = 'f', desc = 'Find file', action = function() vim.cmd.cd '~/Projekt' Snacks.picker.files() end },
          { icon = ' ', key = 'rf', desc = 'Recent files', action = function() Snacks.picker.recent() end },
          { icon = ' ', key = 'rp', desc = 'Recent projects', action = function() Snacks.picker.projects() end },
          { icon = ' ', key = 's', desc = 'Settings', action = function() Snacks.picker.files { cwd = vim.fn.stdpath 'config' } end },
          { icon = '󰒲 ', key = 'l', desc = 'Lazy', action = ':Lazy' },
          { icon = '󰈆 ', key = 'q', desc = 'Quit', action = ':qa' },
        },
      },
      sections = {
        { section = 'header' },
        { section = 'keys', gap = 1, padding = 1 },
        { section = 'startup' },
      },
    },
    -- replaces zen-mode.nvim and twilight.nvim
    zen = { enabled = true },
    dim = { enabled = true },
    lazygit = { enabled = true },
  },
  keys = {
    {
      '<leader>sf',
      function()
        Snacks.picker.files()
      end,
      desc = 'Find Files',
    },
    {
      '<leader>sg',
      function()
        Snacks.picker.grep()
      end,
      desc = 'Grep Files',
    },
    {
      '<leader>sj',
      function()
        Snacks.picker.jumps()
      end,
      desc = 'Search [J]umps (<C-o> back, <C-i> forward)',
    },
    {
      '<leader><space>',
      function()
        Snacks.picker.buffers()
      end,
      desc = 'Buffers',
    },
    {
      '<leader>z',
      function()
        Snacks.zen()
      end,
      desc = '[Z]en mode',
    },
    {
      '<leader>Z',
      function()
        if Snacks.dim.enabled then
          Snacks.dim.disable()
        else
          Snacks.dim.enable()
        end
      end,
      desc = 'Toggle dimming outside the current scope',
    },
    -- git
    {
      '<leader>gg',
      function()
        Snacks.lazygit()
      end,
      desc = 'Lazygit',
    },
    {
      '<leader>gb',
      function()
        Snacks.picker.git_branches()
      end,
      desc = 'Git Branches',
    },
    {
      '<leader>gl',
      function()
        Snacks.picker.git_log()
      end,
      desc = 'Git Log',
    },
    {
      '<leader>gL',
      function()
        Snacks.picker.git_log_line()
      end,
      desc = 'Git Log Line',
    },
    {
      '<leader>gR',
      function()
        Snacks.gitbrowse()
      end,
      desc = 'Open Git remote in browser',
    },
    {
      '<leader>gs',
      function()
        Snacks.picker.git_status()
      end,
      desc = 'Git Status',
    },
    {
      '<leader>gS',
      function()
        Snacks.picker.git_stash()
      end,
      desc = 'Git Stash',
    },
    {
      '<leader>gd',
      function()
        Snacks.picker.git_diff()
      end,
      desc = 'Git Diff (Hunks)',
    },
    {
      '<leader>gf',
      function()
        Snacks.picker.git_log_file()
      end,
      desc = 'Git Log File',
    },
  },
}
