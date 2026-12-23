-- Leader key (must be set before any <leader> mappings)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set up filetype handling before anything below adds autocommands, so that
-- indent detection and our FileType tweaks run after the filetype defaults
vim.cmd('filetype plugin indent on')

-- Let ripgrep (file and text search) include dotfiles, see the ripgreprc file
vim.env.RIPGREP_CONFIG_PATH = vim.fn.stdpath('config') .. '/ripgreprc'

-- File explorer (netrw): narrow side panel without the banner
vim.g.netrw_winsize = 30
vim.g.netrw_banner = 0

-- Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes'
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.scrolloff = 8
vim.o.confirm = true
vim.o.list = true -- show invisible characters
vim.opt.listchars = { lead = '·', trail = '·', tab = '» ', nbsp = '␣' }
vim.o.winborder = 'rounded'

-- Completion popup as you type
vim.o.autocomplete = true
vim.o.complete = 'o'
vim.o.completeopt = 'menuone,noselect,popup'

-- Show error messages at the end of the line
vim.diagnostic.config({ virtual_text = true })

-- Keymaps
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })
vim.keymap.set('i', '<C-y>', function()
  -- with nothing highlighted in the completion popup, accept the first item
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected == -1 then
    return '<C-n><C-y>'
  end
  return '<C-y>'
end, { expr = true, desc = 'Accept completion' })

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics list' })
vim.keymap.set('n', '<leader>e', '<cmd>Lexplore %:p:h<CR>', { desc = 'File explorer' })

-- Move between splits
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Focus left window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Focus lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Focus upper window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Focus right window' })

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Don't re-indent the line when typing ':' in Python
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function()
    vim.opt_local.cinkeys:remove(':')
    vim.opt_local.indentkeys:remove(':')
    vim.opt_local.indentkeys:remove('<:>')
  end,
})

-- Update parsers whenever nvim-treesitter is updated (must come before vim.pack.add)
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(event)
    if event.data.spec.name == 'nvim-treesitter' and event.data.kind == 'update' then
      if not event.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
})

-- Plugins, using the built-in manager (:help vim.pack)
vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/navarasu/onedark.nvim',
  'https://github.com/NMAC427/guess-indent.nvim',
})

-- Match the indentation of the file you open. Otherwise the filetype's own default
-- applies (4 spaces for Python, tabs for Go), and then the options above (2 spaces)
require('guess-indent').setup({})

-- onedark color scheme
require('onedark').setup({
  style = 'darker',
  code_style = {
    comments = 'none',
  },
})
vim.cmd.colorscheme('onedark')

-- mini.nvim is a collection: each module is off until you call its setup()
require('mini.icons').setup()
require('mini.statusline').setup()
require('mini.ai').setup() -- more text objects, like `cia` (change inside argument)
require('mini.surround').setup() -- add `sa`, delete `sd`, replace `sr`
require('mini.pairs').setup() -- auto-close brackets and quotes
require('mini.diff').setup() -- mark lines changed since the last git stage
require('mini.extra').setup() -- extra pickers for mini.pick
require('mini.pick').setup()

-- Snippets: your own live in snippets/<language>.json
local snippets = require('mini.snippets')
snippets.setup({ snippets = { snippets.gen_loader.from_lang() } })
snippets.start_lsp_server({ match = false }) -- show them in the completion popup

local map = vim.keymap.set
map('n', '<leader>sh', '<cmd>Pick help<CR>', { desc = 'Search help' })
map('n', '<leader>sk', '<cmd>Pick keymaps<CR>', { desc = 'Search keymaps' })
map('n', '<leader><leader>', '<cmd>Pick files<CR>', { desc = 'Search files' })
map('n', '<leader>sg', '<cmd>Pick grep_live<CR>', { desc = 'Search by grep' })
map('n', '<leader>sd', '<cmd>Pick diagnostic<CR>', { desc = 'Search diagnostics' })
map('n', '<leader>sr', '<cmd>Pick resume<CR>', { desc = 'Resume last search' })
map('n', '<leader>s.', '<cmd>Pick oldfiles<CR>', { desc = 'Search recent files' })
map('n', '<leader>sb', '<cmd>Pick buffers include_current=false<CR>', { desc = 'Search buffers' })
map('n', '<leader>/', '<cmd>Pick buf_lines scope="current"<CR>', { desc = 'Search this buffer' })
map('n', '<leader>s/', '<cmd>Pick buf_lines scope="all"<CR>', { desc = 'Search open buffers' })
map('n', '<leader>sw', function()
  MiniPick.builtin.grep({ pattern = vim.fn.expand('<cword>') })
end, { desc = 'Search current word' })
map('n', '<leader>sn', function()
  MiniPick.builtin.files(nil, { source = { cwd = vim.fn.stdpath('config') } })
end, { desc = 'Search Neovim config' })
map('n', '<leader>ss', function()
  -- leave out pickers that fail without an argument
  local names = vim.tbl_filter(function(name)
    return name ~= 'lsp' and name ~= 'list' and name ~= 'hipatterns'
  end, vim.tbl_keys(MiniPick.registry))
  table.sort(names)
  vim.ui.select(names, { prompt = 'Pickers' }, function(name)
    if name then
      vim.schedule(function()
        MiniPick.registry[name]()
      end)
    end
  end)
end, { desc = 'Select a picker' })
map({ 'n', 'x' }, '<leader>f', function()
  require('conform').format({ async = true, lsp_format = 'fallback' })
end, { desc = 'Format buffer' })

-- Show which keys can follow
local clue = require('mini.clue')
clue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = 's' },
    { mode = { 'n', 'x' }, keys = 'z' },
    { mode = { 'n', 'x' }, keys = '[' },
    { mode = { 'n', 'x' }, keys = ']' },
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'i', keys = '<C-x>' },
    { mode = 'n', keys = '<C-w>' },
  },
  clues = {
    { mode = 'n', keys = '<Leader>s', desc = '+Search' },
    { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
    clue.gen_clues.builtin_completion(),
    clue.gen_clues.g(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
    clue.gen_clues.square_brackets(),
    clue.gen_clues.windows(),
    clue.gen_clues.z(),
  },
  window = { delay = 300 },
})

-- LSP keymaps, only in buffers that have a language server
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(event)
    -- the snippet server isn't a real language server, so it gets no keymaps
    if vim.lsp.get_client_by_id(event.data.client_id).name == 'mini.snippets' then
      return
    end

    local map = function(keys, action, desc)
      vim.keymap.set('n', keys, action, { buffer = event.buf, desc = desc })
    end

    map('grd', vim.lsp.buf.definition, 'Go to definition')
    map('grD', vim.lsp.buf.declaration, 'Go to declaration')
    map('grr', '<cmd>Pick lsp scope="references"<CR>', 'References')
    map('gri', '<cmd>Pick lsp scope="implementation"<CR>', 'Implementations')
    map('grt', '<cmd>Pick lsp scope="type_definition"<CR>', 'Type definition')
    map('gO', '<cmd>Pick lsp scope="document_symbol"<CR>', 'Symbols in file')
    map('gW', '<cmd>Pick lsp scope="workspace_symbol_live"<CR>', 'Symbols in project')
    map('<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
    end, 'Toggle inlay hints')
  end,
})

-- Tree-sitter highlighting, installing missing parsers as you open files
local treesitter = require('nvim-treesitter')
local available = treesitter.get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if not language then
      return
    end

    local start = function()
      if vim.api.nvim_buf_is_valid(event.buf) and vim.treesitter.language.add(language) then
        vim.treesitter.start(event.buf, language)
      end
    end

    if vim.treesitter.language.add(language) then
      start()
    elseif vim.tbl_contains(available, language) then
      treesitter.install(language):await(start)
    end
  end,
})

-- Format on save
require('conform').setup({
  formatters_by_ft = {
    go = { 'gofmt' },
    lua = { 'stylua' },
    python = { 'isort', 'black' },
  },
  formatters = {
    isort = { prepend_args = { '--profile', 'black' } }, -- so the two agree
  },
  format_on_save = { timeout_ms = 5000 },
})

-- Language servers (each one must be installed on your system)
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { library = { vim.env.VIMRUNTIME } },
    },
  },
})
vim.lsp.enable({ 'lua_ls', 'gopls', 'pyright' })
