-- Leader key (must be set before any <leader> mappings)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes'
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.scrolloff = 8

-- Completion popup as you type
vim.o.autocomplete = true
vim.o.complete = 'o'
vim.o.completeopt = 'menuone,noselect,popup'

-- Show error messages at the end of the line
vim.diagnostic.config({ virtual_text = true })

-- Keymaps
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

-- Plugins, using the built-in manager (:help vim.pack)
vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-mini/mini.pick',
})

require('mini.pick').setup()
vim.keymap.set('n', '<leader>f', '<cmd>Pick files<CR>', { desc = 'Find files' })
vim.keymap.set('n', '<leader>g', '<cmd>Pick grep_live<CR>', { desc = 'Search in files' })
vim.keymap.set('n', '<leader>b', '<cmd>Pick buffers<CR>', { desc = 'Switch buffer' })
vim.keymap.set('n', '<leader>h', '<cmd>Pick help<CR>', { desc = 'Search help' })

-- Language servers (each one must be installed on your system)
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { library = { vim.env.VIMRUNTIME } },
    },
  },
})
vim.lsp.enable('lua_ls')
