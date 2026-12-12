-- Debugging through the Debug Adapter Protocol.
--
-- C/C++/Rust:
--   * gdb's own DAP mode (`gdb -i dap`, GDB 14+ with Python) for native
--     programs on Linux and for remote targets everywhere: OpenOCD (:3333),
--     J-Link (:2331), gdbserver, or a kernel in QEMU started with `-s -S` (:1234).
--   * lldb-dap for native programs on macOS, where gdb cannot debug.
-- Go uses delve (nvim-dap-go), Python uses debugpy (nvim-dap-python).
-- A project's .vscode/launch.json is picked up too.

local is_mac = vim.fn.has 'mac' == 1

-- gdb-multiarch (Debian/Ubuntu) understands every target architecture; a plain
-- gdb may only know the host's.
local function gdb_command()
  return vim.fn.executable 'gdb-multiarch' == 1 and 'gdb-multiarch' or 'gdb'
end

local function lldb_dap_command()
  if vim.fn.executable 'lldb-dap' == 1 then
    return 'lldb-dap'
  end
  if is_mac then
    local path = vim.trim(vim.fn.system { 'xcrun', '-f', 'lldb-dap' })
    if vim.v.shell_error == 0 then
      return path
    end
  end
end

-- Prompts remember the last answer for the rest of the session.
local last = { program = nil, args = '', target = 'localhost:3333' }

local function ask_program()
  local path = vim.fn.input('Program (ELF): ', last.program or (vim.fn.getcwd() .. '/'), 'file')
  if path == '' then
    return require('dap').ABORT
  end
  last.program = vim.fn.fnamemodify(path, ':p')
  return last.program
end

local function ask_args()
  last.args = vim.fn.input('Arguments: ', last.args)
  return require('dap.utils').splitstr(last.args)
end

local function ask_target()
  local target = vim.fn.input('Remote target (host:port): ', last.target)
  if target == '' then
    return require('dap').ABORT
  end
  last.target = target
  return target
end

local function setup_c_family(dap)
  dap.adapters.gdb = {
    type = 'executable',
    command = gdb_command(),
    args = { '--interpreter=dap', '--eval-command', 'set print pretty on' },
  }

  local lldb_dap = lldb_dap_command()
  if lldb_dap then
    dap.adapters.lldb = { type = 'executable', command = lldb_dap, name = 'lldb' }
  end

  -- Native programs: lldb-dap on macOS, gdb elsewhere.
  local native = (is_mac and lldb_dap) and 'lldb' or 'gdb'

  local configs = {
    {
      name = 'Launch program',
      type = native,
      request = 'launch',
      program = ask_program,
      args = ask_args,
      cwd = '${workspaceFolder}',
      stopAtBeginningOfMainSubprogram = false,
    },
    {
      name = 'Attach to running process',
      type = native,
      request = 'attach',
      pid = function()
        return require('dap.utils').pick_process()
      end,
    },
    {
      -- OpenOCD, J-Link, gdbserver, or QEMU -s -S (localhost:1234) for a kernel.
      -- Commands such as `monitor reset halt` or `load` can be typed into the REPL.
      name = 'Attach to remote target (gdb)',
      type = 'gdb',
      request = 'attach',
      program = ask_program,
      target = ask_target,
      cwd = '${workspaceFolder}',
    },
  }

  for _, ft in ipairs { 'c', 'cpp', 'rust' } do
    dap.configurations[ft] = configs
  end
end

return {
  'mfussenegger/nvim-dap',
  dependencies = {
    'igorlfs/nvim-dap-view',
    'leoluz/nvim-dap-go',
    'mfussenegger/nvim-dap-python',
  },
  -- stylua: ignore
  keys = {
    { '<F5>', function() require('dap').continue() end, desc = 'Debug: Start/Continue' },
    { '<F10>', function() require('dap').step_over() end, desc = 'Debug: Step Over' },
    { '<F11>', function() require('dap').step_into() end, desc = 'Debug: Step Into' },
    { '<F12>', function() require('dap').step_out() end, desc = 'Debug: Step Out' },
    { '<leader>dc', function() require('dap').continue() end, desc = 'Start/[C]ontinue' },
    { '<leader>dn', function() require('dap').step_over() end, desc = 'Step over ([N]ext)' },
    { '<leader>di', function() require('dap').step_into() end, desc = 'Step [I]nto' },
    { '<leader>do', function() require('dap').step_out() end, desc = 'Step [O]ut' },
    { '<leader>dr', function() require('dap').run_to_cursor() end, desc = '[R]un to cursor' },
    { '<leader>dl', function() require('dap').run_last() end, desc = 'Run [L]ast' },
    { '<leader>dt', function() require('dap').terminate() end, desc = '[T]erminate' },
    { '<leader>dd', function() require('dap').disconnect { terminateDebuggee = false } end, desc = '[D]isconnect, leave target running' },
    { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Toggle [B]reakpoint' },
    { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input 'Condition: ') end, desc = 'Conditional [B]reakpoint' },
    { '<leader>dC', function() require('dap').clear_breakpoints() end, desc = '[C]lear breakpoints' },
    { '<leader>de', function() require('dap.ui.widgets').hover() end, desc = '[E]valuate under cursor', mode = { 'n', 'x' } },
    { '<leader>dv', function() require('dap-view').toggle() end, desc = 'Toggle debug [V]iew' },
  },
  config = function()
    local dap = require 'dap'

    vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
    vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticWarn' })
    vim.fn.sign_define('DapBreakpointRejected', { text = '○', texthl = 'DiagnosticHint' })
    vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticOk', linehl = 'Visual' })

    setup_c_family(dap)
    require('dap-go').setup()
    require('dap-python').setup(vim.fn.stdpath 'data' .. '/mason/packages/debugpy/venv/bin/python')

    -- Open the debug view when a session starts and close it when it ends.
    require('dap-view').setup { auto_toggle = true }
  end,
}
