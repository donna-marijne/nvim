-- Inserts the closing tag when you type the `>` of a JSX tag. The TypeScript server
-- works out what to insert, but Neovim doesn't ask it to on its own
local M = {}

local method = 'textDocument/_vs_onAutoInsert' -- TypeScript's own extension to LSP

function M.attach(client, buf)
  if not client.server_capabilities._vs_onAutoInsertProvider then
    return
  end

  vim.api.nvim_create_autocmd('InsertCharPre', {
    group = vim.api.nvim_create_augroup('config.autotag.' .. buf, { clear = true }),
    buffer = buf,
    callback = function()
      if vim.v.char ~= '>' then
        return
      end
      -- the `>` isn't in the buffer yet, so ask once it is
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_get_current_buf() ~= buf then
          return
        end
        local tick = vim.b[buf].changedtick
        local cursor = vim.api.nvim_win_get_cursor(0)
        local position = vim.lsp.util.make_position_params(0, client.offset_encoding)

        client:request(method, {
          _vs_textDocument = position.textDocument,
          _vs_position = position.position,
          _vs_ch = '>',
          _vs_options = { tabSize = vim.fn.shiftwidth(), insertSpaces = vim.bo[buf].expandtab },
        }, function(_, result)
          -- drop the answer if you've typed or moved in the meantime
          if
            result
            and vim.api.nvim_get_current_buf() == buf
            and vim.startswith(vim.api.nvim_get_mode().mode, 'i') -- 'ic' with the popup open
            and vim.b[buf].changedtick == tick
            and vim.deep_equal(vim.api.nvim_win_get_cursor(0), cursor)
          then
            -- a snippet like "$0</div>", which leaves the cursor between the tags
            vim.snippet.expand(result._vs_textEdit.newText)
          end
        end, buf)
      end)
    end,
  })
end

return M
