-- Custom text objects for mini.ai
local M = {}

-- A CSS class, like `dac` or `cic`: anything between spaces or quotes, so that
-- `hover:bg-blue-700` is one object
function M.css_class(ai_type)
  local regions = {}
  for row, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    for from, to, space in line:gmatch('()[^%s"\'`]+()( *)') do
      local last = to - 1
      if ai_type == 'a' then
        -- take the space after it, or the one before if it's the last one
        if space ~= '' then
          last = last + #space
        elseif line:sub(from - 1, from - 1) == ' ' then
          from = from - 1
        end
      end
      table.insert(regions, { from = { line = row, col = from }, to = { line = row, col = last } })
    end
  end
  return regions
end

return M
