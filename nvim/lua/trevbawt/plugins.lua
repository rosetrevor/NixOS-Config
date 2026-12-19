local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fin.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- lualine Bubbles Config
local colors = {
  blue   = '#b4befe',
  green   = '#a6e3a1',
  black  = '#11111b',
  peach = '#fab387',
  white  = '#bac2de',
  red    = '#f38ba8',
  violet = '#f5c2e7',
  grey   = '#313244',
}

local bubbles_theme = {
  normal = {
    a = { fg = colors.black, bg = colors.peach },
    b = { fg = colors.white, bg = colors.grey },
    c = { fg = colors.white },
  },

  insert = { a = { fg = colors.black, bg = colors.blue } },
  visual = { a = { fg = colors.black, bg = colors.green } },
  replace = { a = { fg = colors.black, bg = colors.red } },

  inactive = {
    a = { fg = colors.white, bg = colors.black },
    b = { fg = colors.white, bg = colors.black },
    c = { fg = colors.white },
  },
}
-- end lualine bubbles config


local plugins = {
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = { {'nvim-lua/plenary.nvim'} }
  },
  --'nvim-treesitter/nvim-treesitter',
  --'nvim-treesitter/playground',
  'theprimeagen/harpoon',
  'mbbill/undotree',
  'tpope/vim-fugitive',
  {
    'neovim/nvim-lspconfig',
  },
  {
    'echasnovski/mini.nvim',
    config = function()
      local map = require('mini.map')
      map.setup({
        integrations = {
          map.gen_integration.gitsigns(),
          map.gen_integration.diagnostic(),
          map.gen_integration.builtin_search(),
        },
        symbols = {
          encode = map.gen_encode_symbols.dot('4x2'),
        },
        window = {
          width = 4,
          winblend = 25,
          show_integration_count = false,
        },
      })

      local function dim_map_base()
        vim.api.nvim_set_hl(0, 'MiniMapNormal', { fg = '#5c5f77', bg = '#11111b' })
      end
      dim_map_base()
      vim.api.nvim_create_autocmd('ColorScheme', { callback = dim_map_base })
      vim.api.nvim_create_autocmd('VimEnter', { callback = function() pcall(map.open) end })
      vim.keymap.set('n', '<leader>mm', function() map.toggle() end, { desc = 'Toggle minimap' })

      require('mini.pairs').setup()
      require('mini.ai').setup()
      local indentscope = require('mini.indentscope')
      indentscope.setup({
        symbol = '|',
        draw = { animation = indentscope.gen_animation.none() },
      })
    end,
  },
  'ThePrimeagen/vim-be-good',
  { 'folke/which-key.nvim', event = 'VeryLazy', opts = {} },
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    opts = {
      formatters_by_ft = { python = { 'ruff_format' } },
      format_on_save = { lsp_format = 'never', timeout_ms = 2000 },
    },
  },
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = { modes = { char = { enabled = false } } },
    keys = {
      { '<leader>s', mode = { 'n', 'x', 'o' }, function() require('flash').jump() end, desc = 'Flash Jump' },
      { '<leader>S', mode = { 'n', 'x', 'o' }, function() require('flash').treesitter() end, desc = 'Flash Treesitter' },
    },
  },
  { 
    "catppuccin/nvim", 
    name = "catppuccin", 
    priority = 1000,
    config = function()
      require("catppuccin").setup({
      	color_overrides = {
      	  mocha = { base = "#11111b", mantle = "#11111b"}
      	}
      })
    end
  },
  --'folke/tokyonight.nvim',
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    branch = 'main',
    build = ':TSUpdate',
    opts = {
      indent = { enable = true },
      highlight = { enable = true },
      folds = { enable = true },
      ensure_installed = {
	"html",
	"json",
	"lua",
	"luadoc",
	"markdown",
        "python",
	"vim",
	"vimdoc",
	"query",
	"xml",
	"yaml",
      },
    }
  },
  {
    'williamboman/mason.nvim',
    dependencies = {
      'williamboman/mason-lspconfig.nvim',
    },
    config = function()
      require('mason').setup({
        ui = {
	     icons = {
	       package_installed = "✓",
	       package_pending = "→",
	       package_uninstalled = "×"
	     }
	   }
      })

      require('mason-lspconfig').setup({
        ensure_installed = {
	      "pyright",
	      "ruff",
	    },
	    automatic_installation = true,
      })
    end,
  },
  {
    'saghen/blink.cmp',
    dependencies = { 'rafamadriz/friendly-snippets' },
    version = '1.*',
    opts = {
      keymap = { preset = 'default' },
      appearance = {
        nerd_font_variant = 'mono'
      },
      completion = { documentation = { auto_show = false } },
      signature = { enabled = true, window = { border = 'rounded' } },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
      fuzzy = { implementation = "prefer_rust_with_warning" }
    },
    opts_extend = { "sources.default" }
  },
  {
    'christoomey/vim-tmux-navigator',
    lazy=false,
    cmd = {
      'TmuxNavigateLeft',
      'TmuxNavigateDown',
      'TmuxNavigateUp',
      'TmuxNavigateRight',
    },
    keys = {
      { '<c-h>', '<cmd>TmuxNagivateLeft<cr>' },
      { '<c-j>', '<cmd>TmuxNagivateDown<cr>' },
      { '<c-k>', '<cmd>TmuxNagivateUp<cr>' },
      { '<c-l>', '<cmd>TmuxNagivateRight<cr>' },
    },
  },
  {
    'nvim-lualine/lualine.nvim',
    config = function()
      require('lualine').setup({
        options = {
           theme = bubbles_theme,
           component_separators = '',
           section_separators = { left = '', right = '' },
        },
        sections = {
          lualine_a = { { 'mode', separator = { left = '' }, right_padding = 2 } },
          lualine_b = { 'filename', 'branch' },
          lualine_c = {
            '%=', --[[ add your center components here in place of this comment ]]
          },
          lualine_x = {},
          lualine_y = { 'filetype', 'progress' },
          lualine_z = {
            { 'location', separator = { right = '' }, left_padding = 2 },
          },
        },
        inactive_sections = {
          lualine_a = { 'filename' },
          lualine_b = {},
          lualine_c = {},
          lualine_x = {},
          lualine_y = {},
          lualine_z = { 'location' },
        },
        tabline = {},
        extensions = {},
      })
    end
  },
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
	change = { text = '~' },
	delete = { text = '_' },
	topdelete = { text = '‾'},
	changedelete = { text = '~' },
      },
    }
  },
  {
    'nvim-tree/nvim-tree.lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      view = { width = 30 },
      renderer = { group_empty = true },
      filters = { dotfiles = false },
    },
    keys = {
      { '<leader>e', '<cmd>NvimTreeToggle<cd>', desc = 'Toggle file tree' },
    }
  },
  {
    'folke/trouble.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {},
    cmd = 'Trouble',
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer Diagnostics (Trouble)' },
      { '<leader>xs', '<cmd>Trouble symbols toggle focus=false<cr>', desc = 'Symbols (Trouble)' },
    }
  }
 }

local opts = {}

require("lazy").setup({
  spec = {
    plugins
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will automatically be used when installing plugins.
  install = { colorscheme = { "catppuccin" } },
  -- automatically check for plugin updates
  checker = {enabled = true },
  opts = {colorscheme = "catppuccin"},
})
