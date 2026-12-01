local ls = require("luasnip")
ls.add_snippets("all", { ls.snippet("漢字漢字漢字漢字", { ls.text_node("body") }) })
vim.o.columns = 40
vim.o.lines = 15
local sp = require("snippet-picker")
for _, options in ipairs({
  { width = 0.9, height = 0.85, preview_ratio = 0.6 },
  { width = 0.01, height = 0.01, preview_ratio = 0.99 },
  { width = 0.99, height = 0.99, preview_ratio = 0.01 },
}) do
  sp.setup({ layout = options })
  local p = sp.open()
  assert(vim.wait(1200, function()
    return p.shown
  end, 10))
  p:toggle("preview", { enable = false })
  vim.wait(50)
  p:toggle("preview", { enable = true })
  vim.wait(50)
  p:close()
end
print("edge passed")
