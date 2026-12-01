local M = {}
local ns = vim.api.nvim_create_namespace("SnippetPickerDetails")

local states = setmetatable({}, { __mode = "k" })

local function get_lines(item)
  local lines = {
    "",
    "Trigger  : " .. item.trigger,
    "Name     : " .. item.name,
    "Filetype : " .. item.ft,
    "",
    "Description",
    "",
  }

  local description = item.description ~= "" and item.description or "No description"

  for _, line in
    ipairs(vim.split(description, "\n", {
      plain = true,
    }))
  do
    lines[#lines + 1] = line
  end

  return lines
end

local function close_window(state)
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  state.win = nil
end

local function panel_window(picker)
  for _, box in pairs(picker.layout.box_wins or {}) do
    if box.opts.w and box.opts.w.snippet_picker_details and box:valid() then
      return box.win
    end
  end
end

local function render(picker, state)
  local panel = panel_window(picker)
  if not state.item or not panel or not picker.preview.win:valid() then
    close_window(state)
    return
  end

  local width = vim.api.nvim_win_get_width(panel)
  local margin = width > 2 and 1 or 0
  local config = {
    relative = "win",
    win = panel,
    row = 0,
    col = margin,
    width = width - 2 * margin,
    height = vim.api.nvim_win_get_height(panel),
    style = "minimal",
    border = "none",
    focusable = true,
    zindex = (vim.api.nvim_win_get_config(panel).zindex or 50) + 1,
  }

  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    state.win = vim.api.nvim_open_win(buf, false, config)
    vim.wo[state.win].wrap = true
    vim.wo[state.win].linebreak = true
    vim.wo[state.win].breakindent = true
    vim.wo[state.win].signcolumn = "no"
  else
    vim.api.nvim_win_set_config(state.win, config)
  end

  local buf = vim.api.nvim_win_get_buf(state.win)
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, get_lines(state.item))
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for line, length in ipairs({ 7, 4, 8 }) do
    vim.api.nvim_buf_set_extmark(buf, ns, line, 0, {
      end_col = length,
      hl_group = "Special",
    })
  end
  vim.bo[buf].modifiable = false
end

function M.update(picker, item)
  local state = states[picker]
  if not state then
    state = {}
    states[picker] = state
  end
  state.item = item
  if state.pending then
    return
  end
  state.pending = true
  vim.schedule(function()
    state.pending = false
    if states[picker] == state and not picker.closed then
      render(picker, state)
    end
  end)
end

function M.close(picker)
  local state = states[picker]
  if state then
    states[picker] = nil
    close_window(state)
  end
end

return M
