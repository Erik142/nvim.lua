-- Leader keys must be set before lazy.nvim loads plugins.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.have_nerd_font = true

-- [[ Options ]]
-- Personal overrides live in plugin/options.lua.
vim.o.number = true
vim.o.mouse = ''
vim.o.showmode = false -- lualine shows the mode

-- Set after startup: looking up the clipboard provider slows startup down.
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true

-- [[ Keymaps ]]
-- Personal keymaps live in plugin/keymaps.lua.
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- vim-tmux-navigator overrides these with tmux-aware versions when it loads.
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- [[ lazy.nvim ]]
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(buf)
        local gs = require 'gitsigns'
        local function map(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = buf, desc = desc })
        end
        local function sel()
          return { vim.fn.line '.', vim.fn.line 'v' }
        end

        -- in diff mode ]c/[c keep their built-in meaning
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gs.nav_hunk 'next'
          end
        end, 'Next git hunk')
        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gs.nav_hunk 'prev'
          end
        end, 'Previous git hunk')

        map('n', '<leader>hs', gs.stage_hunk, '[S]tage/unstage hunk')
        map('n', '<leader>hr', gs.reset_hunk, '[R]eset hunk')
        map('v', '<leader>hs', function()
          gs.stage_hunk(sel())
        end, '[S]tage/unstage selected lines')
        map('v', '<leader>hr', function()
          gs.reset_hunk(sel())
        end, '[R]eset selected lines')
        map('n', '<leader>hS', gs.stage_buffer, '[S]tage buffer')
        map('n', '<leader>hR', gs.reset_buffer, '[R]eset buffer')
        map('n', '<leader>hp', gs.preview_hunk, '[P]review hunk')
        map('n', '<leader>hi', gs.preview_hunk_inline, 'Preview hunk [i]nline')
        map('n', '<leader>hb', function()
          gs.blame_line { full = true }
        end, '[B]lame line')
        map('n', '<leader>hB', gs.toggle_current_line_blame, 'Toggle line [B]lame')
        map('n', '<leader>hd', gs.diffthis, '[D]iff against index')
        map('n', '<leader>hD', function()
          gs.diffthis '~'
        end, '[D]iff against last commit')
        map('n', '<leader>hq', gs.setqflist, 'Hunks to [q]uickfix')
        map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Inner git hunk')
      end,
    },
  },

  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = {
        mappings = vim.g.have_nerd_font,
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },
      spec = {
        { '<leader>d', group = '[D]ebug' },
        { '<leader>g', group = '[G]it' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
        { '<leader>L', group = '[L]SP' },
        { '<leader>s', group = '[S]earch' },
      },
    },
  },

  {
    -- Lua LSP for the Neovim config, runtime and plugins
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          local function picker(name)
            return function()
              Snacks.picker[name]()
            end
          end

          -- Each action on Neovim's gr* key and under <leader>L, where which-key lists them.
          for _, m in ipairs {
            { 'grd', '<leader>Ld', picker 'lsp_definitions', 'Goto [D]efinition' },
            { 'grD', '<leader>LD', picker 'lsp_declarations', 'Goto [D]eclaration' },
            { 'grr', '<leader>Lr', picker 'lsp_references', '[R]eferences' },
            { 'gri', '<leader>LI', picker 'lsp_implementations', 'Goto [I]mplementation' },
            { 'grt', '<leader>Lt', picker 'lsp_type_definitions', 'Goto [T]ype Definition' },
            { 'grn', '<leader>Ln', vim.lsp.buf.rename, 'Re[n]ame' },
            { 'gra', '<leader>La', vim.lsp.buf.code_action, 'Code [A]ction', { 'n', 'x' } },
            { 'gO', '<leader>Ls', picker 'lsp_symbols', 'Document [S]ymbols' },
            { 'gW', '<leader>LS', picker 'lsp_workspace_symbols', 'Workspace [S]ymbols' },
          } do
            local gr_keys, leader_keys, func, desc, mode = unpack(m)
            map(gr_keys, func, desc, mode)
            map(leader_keys, func, desc, mode)
          end
          map('<leader>Le', vim.diagnostic.open_float, 'Line diagnostics ([E]rrors)')
          map('<leader>LE', picker 'diagnostics_buffer', 'Buffer diagnostics ([E]rrors)')

          local client = vim.lsp.get_client_by_id(event.data.client_id)

          -- Highlight references of the word under the cursor while it rests there.
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>Lh', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, 'Toggle Inlay [H]ints')
          end
        end,
      })

      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = { source = 'if_many', spacing = 2 },
      }

      local capabilities = require('blink.cmp').get_lsp_capabilities()

      -- Overrides merged over nvim-lspconfig's defaults. Every key is also
      -- installed through Mason.
      local servers = {
        ansiblels = {},
        bashls = {},
        clangd = {
          -- Neovim logs a server's stderr at ERROR level; clangd's info output
          -- otherwise grows lsp.log by hundreds of MB.
          cmd = {
            'clangd',
            '--log=error',
            -- ask cross compilers (aarch64-poky-linux-gcc, arm-none-eabi-g++, ...)
            -- for their system include paths and sysroot. clangd runs any
            -- matching compiler named in compile_commands.json, so the globs
            -- stay narrow; set CLANGD_QUERY_DRIVER for other toolchains.
            '--query-driver=' .. (vim.env.CLANGD_QUERY_DRIVER or '**/*-gcc*,**/*-g++*,**/*-cc,**/*-c++'),
            -- clang-tidy checks from the nearest .clang-tidy
            '--clang-tidy',
            -- don't add #include lines on completion
            '--header-insertion=never',
          },
          -- finds compile_commands.json outside <root>/ and <root>/build/
          before_init = require('custom.clangd_cdb').before_init,
        },
        -- cmake-language-server is unmaintained and crashes with pygls 2.x
        neocmake = {},
        docker_compose_language_service = {},
        dockerls = {},
        -- device tree (.dts, .dtsi, .dtso)
        ginko_ls = {},
        gopls = {},
        jsonls = {},
        -- JetBrains' Kotlin server; Mason names its binary intellij-server
        kotlin_lsp = {
          cmd = { 'intellij-server', '--stdio' },
        },
        marksman = {},
        postgres_lsp = {},
        protols = {},
        pyright = {
          settings = {
            -- ruff organizes imports
            pyright = { disableOrganizeImports = true },
          },
        },
        -- lints and formats Python; pyright keeps hover and types
        ruff = {
          on_init = function(client)
            client.server_capabilities.hoverProvider = false
          end,
        },
        rust_analyzer = {
          settings = {
            ['rust-analyzer'] = {
              check = { command = 'clippy' },
            },
          },
        },
        terraformls = {},
        tflint = {},
        yamlls = {},
        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
            },
          },
        },
      }

      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, {
        -- Yocto's BitBake server, configured below
        'language-server-bitbake',
        -- formatters used by conform (gofmt/rustfmt ship with their toolchains)
        'clang-format',
        'dockerfmt',
        'shfmt',
        'stylua',
        'yamlfmt',
        -- linters
        'yamllint',
        -- debug adapters (C/C++/Rust use gdb or lldb-dap from the system)
        'debugpy',
        'delve',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- restart clangd when a different compile_commands.json becomes the newest
      require('custom.clangd_cdb').setup()

      -- mason-lspconfig v2 has no `handlers`: it calls vim.lsp.enable() on installed
      -- servers, which then use whatever vim.lsp.config() holds.
      for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(server_name, server)
      end

      -- nvim-lspconfig has no config for the BitBake server Mason ships
      -- (bitbake_language_server is a different, unmaintained one), so
      -- mason-lspconfig doesn't enable it either.
      vim.lsp.config('bitbake_ls', {
        cmd = { 'language-server-bitbake', '--stdio' },
        filetypes = { 'bitbake' },
        root_markers = { 'oe-init-build-env', '.git' },
        capabilities = capabilities,
      })
      vim.lsp.enable 'bitbake_ls'

      require('mason-lspconfig').setup {
        ensure_installed = {}, -- mason-tool-installer installs everything above
        automatic_installation = false,
      }
    end,
  },

  {
    'stevearc/conform.nvim',
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = true,
      formatters_by_ft = {
        bash = { 'shfmt' },
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        dockerfile = { 'dockerfmt' },
        go = { 'gofmt' },
        lua = { 'stylua' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        rust = { 'rustfmt' },
        sh = { 'shfmt' },
        yaml = { 'yamlfmt' },
      },
    },
  },

  {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          -- Regex support in snippets needs make
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          {
            'rafamadriz/friendly-snippets',
            config = function()
              require('luasnip.loaders.from_vscode').lazy_load()
            end,
          },
        },
        opts = {},
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      -- <C-y> accepts, <C-space> opens the menu or docs, <C-e> hides it,
      -- <C-k> toggles signature help. See :h blink-cmp-config-keymap
      keymap = { preset = 'default' },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
        },
      },
      snippets = { preset = 'luasnip' },
      -- Downloads a prebuilt binary for the pinned version; falls back to Lua
      -- with a warning if that fails.
      fuzzy = { implementation = 'prefer_rust_with_warning' },
      signature = { enabled = true },
    },
  },

  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = {} },

  {
    'nvim-mini/mini.nvim',
    config = function()
      -- Around/inside textobjects: va), yinq, ci'
      require('mini.ai').setup { n_lines = 500 }
      -- Surroundings: saiw), sd', sr)'
      require('mini.surround').setup()
      -- Highlight trailing whitespace
      require('mini.trailspace').setup()
      -- The Snacks dashboard reuses the startup buffer, which trailspace has
      -- already highlighted, and pads its lines with spaces. Snacks sets its
      -- filetype without firing FileType, so use its own event.
      vim.api.nvim_create_autocmd('User', {
        group = vim.api.nvim_create_augroup('trailspace-dashboard', { clear = true }),
        pattern = 'SnacksDashboardOpened',
        callback = function()
          vim.b.minitrailspace_disable = true
          MiniTrailspace.unhighlight()
        end,
      })
      -- Color #rrggbb strings in their own color
      local hipatterns = require 'mini.hipatterns'
      hipatterns.setup { highlighters = { hex_color = hipatterns.gen_highlighter.hex_color() } }
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    branch = 'main',
    config = function()
      local parsers = {
        'bash',
        'c',
        'diff',
        'html',
        'latex',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'bitbake',
        'cpp',
        'css',
        'devicetree',
        'javascript',
        'kconfig',
        'kotlin',
        'scss',
        'typst',
      }
      require('nvim-treesitter').install(parsers)

      ---@param buf integer
      ---@param language string
      local function treesitter_try_attach(buf, language)
        if not vim.treesitter.language.add(language) then
          return
        end
        vim.treesitter.start(buf, language)
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end

      local available_parsers = require('nvim-treesitter').get_available()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-attach', { clear = true }),
        callback = function(args)
          local buf, filetype = args.buf, args.match

          local language = vim.treesitter.language.get_lang(filetype)
          if not language then
            return
          end

          local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

          if vim.tbl_contains(installed_parsers, language) then
            treesitter_try_attach(buf, language)
          elseif vim.tbl_contains(available_parsers, language) then
            -- Install the parser on first use, then attach.
            require('nvim-treesitter').install(language):await(function()
              treesitter_try_attach(buf, language)
            end)
          else
            -- The parser may come from somewhere other than nvim-treesitter.
            treesitter_try_attach(buf, language)
          end
        end,
      })
    end,
  },

  { import = 'custom.plugins' },
}, {
  ui = {
    -- Without a Nerd Font, use emoji for lazy.nvim's icons.
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})
