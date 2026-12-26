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

-- Autocommands go in one group, so re-sourcing this file replaces them
local group = vim.api.nvim_create_augroup('config', { clear = true })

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
vim.o.clipboard = 'unnamedplus'
vim.o.showmode = false
vim.o.scrolloff = 8
vim.o.confirm = true
vim.o.list = true
vim.opt.listchars = { lead = '·', trail = '·', tab = '» ', nbsp = '␣' }
vim.o.winborder = 'rounded'

-- Completion popup, only when asked for with <C-Space>
vim.o.complete = 'o'
vim.o.completeopt = 'menuone,noselect,popup'
vim.o.pumheight = 10

-- Show error messages at the end of the line
vim.diagnostic.config({ virtual_text = true })

-- Keymaps
local function nmap(lhs, rhs, opts)
  vim.keymap.set('n', lhs, rhs, opts)
end
local function imap(lhs, rhs, opts)
  vim.keymap.set('i', lhs, rhs, opts)
end
-- <C-l> normally clears extra cursors too, but it moves between splits here
nmap('<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
end, { desc = 'Clear highlights and extra cursors' })
imap('<C-Space>', '<C-x><C-o>', { desc = 'Complete' })
imap('<C-y>', function()
  -- with nothing highlighted in the completion popup, accept the first item
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected == -1 then
    return '<C-n><C-y>'
  end
  return '<C-y>'
end, { expr = true, desc = 'Accept completion' })

nmap('<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics list' })
nmap('<leader>e', '<cmd>Lexplore %:p:h<CR>', { desc = 'File explorer' })

-- Move between splits
nmap('<C-h>', '<C-w><C-h>', { desc = 'Focus left window' })
nmap('<C-j>', '<C-w><C-j>', { desc = 'Focus lower window' })
nmap('<C-k>', '<C-w><C-k>', { desc = 'Focus upper window' })
nmap('<C-l>', '<C-w><C-l>', { desc = 'Focus right window' })

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Don't re-indent the line when typing ':' in Python
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'python',
  callback = function()
    vim.opt_local.cinkeys:remove(':')
    vim.opt_local.indentkeys:remove(':')
    vim.opt_local.indentkeys:remove('<:>')
  end,
})

-- Update parsers whenever nvim-treesitter is updated (must come before vim.pack.add)
vim.api.nvim_create_autocmd('PackChanged', {
  group = group,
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
  'https://github.com/windwp/nvim-ts-autotag',
})

-- Match the indentation of the file you open. Otherwise the filetype's own default
-- applies (4 spaces for Python, tabs for Go), and then the options above (2 spaces)
require('guess-indent').setup({})

-- onedark color scheme
local comment = { fg = '#646a76' } -- lighter than the theme's grey, to be readable
require('onedark').setup({
  style = 'darker',
  code_style = {
    comments = 'none',
  },
  highlights = {
    Comment = comment,
    ['@comment'] = comment,
    ['@lsp.type.comment'] = comment,
    Whitespace = { fg = '#363b45' }, -- the listchars markers: barely visible
  },
})
vim.cmd.colorscheme('onedark')

-- mini.nvim is a collection: each module is off until you call its setup()
require('mini.icons').setup()
require('mini.statusline').setup()
-- more text objects, like `cia` (change inside argument). Its "next" mappings are
-- off so that `an` and `in` keep growing and shrinking the Tree-sitter selection
require('mini.ai').setup({
  mappings = { around_next = '', inside_next = '' },
  custom_textobjects = {
    c = require('helpers.textobjects').css_class, -- lua/helpers/textobjects.lua
  },
})
require('mini.surround').setup() -- add `sa`, delete `sd`, replace `sr`
require('mini.pairs').setup() -- auto-close brackets and quotes
require('mini.diff').setup() -- mark lines changed since the last git stage
require('mini.extra').setup() -- extra pickers for mini.pick
local MiniPick = require('mini.pick')
MiniPick.setup()

-- Snippets: your own live in snippets/<language>.json
local snippets = require('mini.snippets')
snippets.setup({ snippets = { snippets.gen_loader.from_lang() } })
snippets.start_lsp_server({ match = false }) -- show them in the completion popup

local pickers = require('helpers.pickers') -- lua/helpers/pickers.lua
nmap('<leader>sh', '<cmd>Pick help<CR>', { desc = 'Search help' })
nmap('<leader>sk', '<cmd>Pick keymaps<CR>', { desc = 'Search keymaps' })
nmap('<leader><leader>', pickers.files, { desc = 'Search files' })
nmap('<leader>sg', '<cmd>Pick grep_live<CR>', { desc = 'Search by grep' })
nmap('<leader>sd', '<cmd>Pick diagnostic<CR>', { desc = 'Search diagnostics' })
nmap('<leader>sr', '<cmd>Pick resume<CR>', { desc = 'Resume last search' })
nmap('<leader>s.', '<cmd>Pick oldfiles<CR>', { desc = 'Search recent files' })
nmap('<leader>sb', '<cmd>Pick buffers include_current=false<CR>', { desc = 'Search buffers' })
nmap('<leader>/', '<cmd>Pick buf_lines scope="current"<CR>', { desc = 'Search this buffer' })
nmap('<leader>s/', '<cmd>Pick buf_lines scope="all"<CR>', { desc = 'Search open buffers' })
nmap('<leader>sw', function()
  MiniPick.builtin.grep({ pattern = vim.fn.expand('<cword>') })
end, { desc = 'Search current word' })
nmap('<leader>sn', function()
  MiniPick.builtin.files(nil, { source = { cwd = vim.fn.stdpath('config') } })
end, { desc = 'Search Neovim config' })
nmap('<leader>ss', pickers.select, { desc = 'Select a picker' })
vim.keymap.set({ 'n', 'x' }, '<leader>f', function()
  require('conform').format({ async = true })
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
  group = group,
  callback = function(event)
    -- the snippet server isn't a real language server, so it gets no keymaps
    if vim.lsp.get_client_by_id(event.data.client_id).name == 'mini.snippets' then
      return
    end

    local lsp_map = function(keys, action, desc)
      nmap(keys, action, { buffer = event.buf, desc = desc })
    end

    lsp_map('grn', function()
      -- in Angular projects tsc can rename too, but only the Angular server updates
      -- templates, and asking both would prompt twice and apply the edit twice
      local angular = #vim.lsp.get_clients({ bufnr = event.buf, name = 'angularls' }) > 0
      vim.lsp.buf.rename(nil, angular and { name = 'angularls' } or nil)
    end, 'Rename')
    lsp_map('grd', vim.lsp.buf.definition, 'Go to definition')
    lsp_map('grD', vim.lsp.buf.declaration, 'Go to declaration')
    lsp_map('grr', '<cmd>Pick lsp scope="references"<CR>', 'References')
    lsp_map('gri', '<cmd>Pick lsp scope="implementation"<CR>', 'Implementations')
    lsp_map('grt', '<cmd>Pick lsp scope="type_definition"<CR>', 'Type definition')
    lsp_map('gO', '<cmd>Pick lsp scope="document_symbol"<CR>', 'Symbols in file')
    lsp_map('gW', '<cmd>Pick lsp scope="workspace_symbol_live"<CR>', 'Symbols in project')
    lsp_map('<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
    end, 'Toggle inlay hints')
  end,
})

-- Auto-close tags
require('nvim-ts-autotag').setup({ opts = { enable_rename = false } })

-- Editing one tag renames its partner. In Angular, `html` covers .html templates and
-- `angularls` the ones inside .ts files
vim.api.nvim_create_autocmd('LspAttach', {
  group = group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client.name == 'tsc' or client.name == 'angularls' or client.name == 'html' then
      vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
    end
  end,
})

-- Show colors reported by language servers (like Tailwind classes) as a small patch
-- before the text, instead of recoloring the text itself
vim.lsp.document_color.enable(true, nil, { style = '■ ' })

-- Tree-sitter highlighting, installing missing parsers as you open files
require('helpers.treesitter').setup()

-- Formatting (confirm)
-- prettier will use the node_modules version
local prettier = { 'prettier' }
require('conform').setup({
  formatters_by_ft = {
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    css = prettier,
    scss = prettier,
    html = prettier,
    htmlangular = prettier,
    json = prettier,
    jsonc = prettier,
    go = { 'goimports' }, -- gofmt, plus adding and removing imports
    lua = { 'stylua' },
    python = { 'isort', 'black' },
  },
  formatters = {
    isort = { prepend_args = { '--profile', 'black' } }, -- so the two agree
  },
  -- with no formatter listed above, use the language server's (also for <leader>f)
  default_format_opts = { lsp_format = 'fallback' },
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

-- ESLint only reports problems and offers fixes: formatting is Prettier's job
vim.lsp.config('eslint', { settings = { format = false } })

-- Only start these in projects set up for them: without this, both would also start
-- for unrelated TypeScript files
vim.lsp.config('angularls', { workspace_required = true })
vim.lsp.config('oxlint', { workspace_required = true })

-- HTML tags and attributes; formatting is Prettier's job
vim.lsp.config('html', {
  filetypes = { 'html', 'htmlangular' },
  init_options = { provideFormatter = false },
})

vim.lsp.enable({
  'lua_ls',
  'gopls',
  'pyright',
  'tsc',
  'eslint',
  'oxlint',
  'tailwindcss',
  'angularls',
  'html',
})
