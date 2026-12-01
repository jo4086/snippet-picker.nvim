local M = {}

function M.get_items(ls)
  local items = {}

  for _, ft in ipairs(ls.get_snippet_filetypes()) do
    for _, snippet in ipairs(ls.get_snippets(ft) or {}) do
      if not snippet.hidden and not snippet.invalidated then
        local trigger = snippet.trigger or ""
        local name = snippet.name or trigger
        local description = snippet.description or ""

        if type(description) == "table" then
          description = table.concat(description, " ")
        end

        items[#items + 1] = {
          text = table.concat({
            trigger,
            name,
            description,
            ft,
          }, " "),
          trigger = trigger,
          name = name,
          description = description,
          ft = ft,
          snippet = snippet,
        }
      end
    end
  end

  table.sort(items, function(a, b)
    return a.trigger < b.trigger
  end)

  return items
end

function M.docstring(snippet)
  local ok, lines = pcall(function()
    return snippet:get_docstring()
  end)
  if not ok then
    return nil
  end
  if type(lines) == "string" then
    return vim.split(lines, "\n", { plain = true })
  end
  if type(lines) == "table" and vim.islist(lines) then
    for _, line in ipairs(lines) do
      if type(line) ~= "string" then
        return nil
      end
    end
    return lines
  end
end

return M
