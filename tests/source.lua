local source = require("snippet-picker.source")
local function docstring(value)
  return source.docstring({
    get_docstring = function()
      return value
    end,
  })
end

assert(vim.deep_equal(docstring("first\nsecond"), { "first", "second" }))
assert(vim.deep_equal(docstring({ "first", "second" }), { "first", "second" }))
assert(docstring({ 42 }) == nil)
assert(docstring({ text = "first" }) == nil)
assert(source.docstring({}) == nil)

local items = source.get_items({
  get_snippet_filetypes = function()
    return { "lua" }
  end,
  get_snippets = function()
    return {
      { trigger = "z", description = { "one", "two" } },
      { trigger = "a", name = "Alpha" },
      { trigger = "hidden", hidden = true },
      { trigger = "invalid", invalidated = true },
    }
  end,
})

assert(#items == 2)
assert(items[1].text == "a Alpha  lua")
assert(items[2].text == "z z one two lua")
