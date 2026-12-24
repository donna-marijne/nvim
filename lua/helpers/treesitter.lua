-- Turns on Tree-sitter highlighting, installing missing parsers as you open files
local M = {}

function M.setup()
  local treesitter = require('nvim-treesitter')
  local available = treesitter.get_available()

  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('config.treesitter', { clear = true }),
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
end

return M
