-- Custom pickers built on mini.pick
local MiniPick = require('mini.pick')

local M = {}

-- File picker with recent files first, so <Space><Space><Enter> goes back to the
-- previous file
local recent = {} -- files entered in this session, newest first
vim.api.nvim_create_autocmd('BufEnter', {
  group = vim.api.nvim_create_augroup('config.pickers', { clear = true }),
  callback = function(event)
    local path = vim.api.nvim_buf_get_name(event.buf)
    if path == '' or vim.bo[event.buf].buftype ~= '' then
      return
    end
    recent = vim.tbl_filter(function(other)
      return other ~= path
    end, recent)
    table.insert(recent, 1, path)
  end,
})

function M.files()
  local cwd = vim.fn.getcwd() .. '/'
  local items, seen = {}, { [vim.api.nvim_buf_get_name(0)] = true } -- skip the current file
  local add = function(path)
    if not seen[path] then
      seen[path] = true
      table.insert(items, vim.startswith(path, cwd) and path:sub(#cwd + 1) or path)
    end
  end

  -- this session, then earlier sessions (this folder only), then everything else
  for _, path in ipairs(recent) do
    if vim.fn.filereadable(path) == 1 then
      add(path)
    end
  end
  for _, path in ipairs(vim.v.oldfiles) do
    if vim.startswith(path, cwd) and vim.fn.filereadable(path) == 1 then
      add(path)
    end
  end
  for _, path in ipairs(vim.fn.systemlist({ 'rg', '--files', '--color=never' })) do
    add(cwd .. path)
  end

  MiniPick.start({
    source = {
      name = 'Files (recent first)',
      items = items,
      show = function(buf_id, shown, query)
        MiniPick.default_show(buf_id, shown, query, { show_icons = true })
      end,
    },
  })
end

-- Choose one of the available pickers from a list
function M.select()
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
end

return M
