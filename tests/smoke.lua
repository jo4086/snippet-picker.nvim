local api = vim.api
local ls = require("luasnip")
local sp = require("snippet-picker")
local notes = {}
vim.notify = function(msg, level)
  notes[#notes + 1] = msg
  assert(not level or level < vim.log.levels.WARN or msg == "No results", msg)
end

vim.o.columns = 110
vim.o.lines = 38
local origin = api.nvim_get_current_win()
vim.bo.filetype = "lua"
ls.filetype_extend("lua", { "extra" })
local s, t = ls.snippet, ls.text_node
ls.add_snippets("lua", {
  s({
    trig = "alpha",
    name = "한글긴이름한글긴이름한글긴이름한글긴이름한글긴이름",
    desc = "searchme",
  }, { t("alpha body") }),
  s({ trig = "hidden", hidden = true }, { t("hidden") }),
})
ls.add_snippets("extra", { s("extra", { t("extra body") }) })
ls.add_snippets("all", { s("zzz", { t("all body") }) })
local function wait_for(fn)
  assert(vim.wait(1200, fn, 10), "timed out")
end
local function detail()
  for _, win in ipairs(api.nvim_list_wins()) do
    local cfg = api.nvim_win_get_config(win)
    if cfg.relative == "win" and vim.w[cfg.win].snippet_picker_details then
      return win
    end
  end
end

assert(not pcall(sp.setup, { layout = { width = 1 } }))
sp.setup({ title = "Custom", layout = { width = 0.8, preview_ratio = 0.3 }, keys = { copy = false } })
local p = sp.open()
wait_for(function()
  return p.shown and detail()
end)
assert(p.title == "Custom")
assert(p.opts.win.input.keys["<c-y>"] == nil)
assert(p:count() == 3)
assert(p.opts.layout.layout.height == 0.85)
assert(api.nvim_win_get_height(detail()) > api.nvim_win_get_height(p.preview.win.win))
assert(
  table.concat(api.nvim_buf_get_lines(api.nvim_win_get_buf(detail()), 0, -1, false), "\n"):find("searchme", 1, true)
)
assert(table.concat(api.nvim_buf_get_lines(p.preview.win.buf, 0, -1, false), "\n"):find("alpha body", 1, true))
vim.o.columns = 96
vim.o.lines = 32
api.nvim_exec_autocmds("VimResized", {})
wait_for(function()
  local win = detail()
  return win and api.nvim_win_get_width(win) == api.nvim_win_get_width(api.nvim_win_get_config(win).win) - 2
end)
p.input:set("does-not-match", "")
p:find()
wait_for(function()
  return not p:current() and not detail()
end)
p:close()
assert(not detail())

sp.setup()
local copied
vim.g.clipboard = {
  name = "test",
  copy = {
    ["+"] = function(lines)
      copied = table.concat(lines, "\n")
    end,
    ["*"] = function() end,
  },
  paste = {
    ["+"] = function()
      return { {}, "v" }
    end,
    ["*"] = function()
      return { {}, "v" }
    end,
  },
}
p = sp.open()
wait_for(function()
  return p.shown and detail()
end)
assert(p.title == "Snippets")
assert(
  vim.tbl_contains(
    vim.tbl_map(function(m)
      return m.lhs
    end, api.nvim_buf_get_keymap(p.input.win.buf, "i")),
    "<C-Y>"
  ),
  vim.inspect(p.opts.win.input.keys)
)
p.opts.actions.copy_snippet(p, p:current())
assert(copied == "alpha body$0", vim.inspect(copied))
p.opts.confirm(p, p:current())
wait_for(function()
  return api.nvim_get_current_line() == "alpha body"
end)
assert(api.nvim_get_current_win() == origin)
assert(not detail())
vim.cmd.stopinsert()
vim.bo.filetype = "unknown_type"
ls.cleanup()
p = sp.open()
wait_for(function()
  return p.closed or p.shown
end)
assert(p:count() == 0 and not detail())
if not p.closed then
  p:close()
end
print("snippet picker smoke passed")
