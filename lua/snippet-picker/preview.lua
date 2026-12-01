local source = require("snippet-picker.source")

local M = {}

function M.show(ctx)
  local item = ctx.item
  if not item or not item.snippet then
    return
  end

  ctx.preview:reset()
  ctx.preview:set_lines(source.docstring(item.snippet) or { "Preview unavailable" })
  ctx.preview:highlight({ ft = item.ft })
end

return M
