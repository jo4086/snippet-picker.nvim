local source = require("snippet-picker.source")

local M = {}

function M.current_location(win)
  win = win or vim.api.nvim_get_current_win()
  return {
    win = win,
    buf = vim.api.nvim_win_get_buf(win),
    cursor = vim.api.nvim_win_get_cursor(win),
  }
end

function M.expand(picker, item, ls, origin)
  if not item or not item.snippet or not origin then
    return
  end

  picker:close()

  vim.schedule(function()
    if not vim.api.nvim_win_is_valid(origin.win) or vim.api.nvim_win_get_buf(origin.win) ~= origin.buf then
      return
    end
    if not vim.bo[origin.buf].modifiable or item.snippet.invalidated then
      return
    end

    local ok, err = pcall(function()
      vim.api.nvim_set_current_win(origin.win)
      vim.api.nvim_win_set_cursor(origin.win, origin.cursor)
      vim.cmd.startinsert()
      ls.snip_expand(item.snippet)
    end)
    if not ok then
      vim.notify("Could not expand snippet: " .. err, vim.log.levels.WARN)
    end
  end)
end

function M.copy(_, item)
  if not item or not item.snippet then
    return
  end

  local lines = source.docstring(item.snippet)
  if not lines then
    vim.notify("Snippet text is unavailable", vim.log.levels.WARN)
    return
  end

  if vim.fn.setreg("+", table.concat(lines, "\n")) == 0 then
    vim.notify("Snippet copied")
  end
end

return M
