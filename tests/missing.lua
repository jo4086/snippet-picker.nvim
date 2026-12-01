local notices = {}
vim.notify = function(msg, level)
  assert(level == vim.log.levels.ERROR)
  notices[#notices + 1] = msg
end
local picker = require("snippet-picker")
picker.setup()
assert(#notices == 0)
assert(picker.open() == nil)
assert(#notices == 2 and notices[1]:find("LuaSnip") and notices[2]:find("Snacks.nvim"))
