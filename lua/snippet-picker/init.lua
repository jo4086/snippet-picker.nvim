local source = require("snippet-picker.source")
local preview = require("snippet-picker.preview")
local details = require("snippet-picker.details")
local actions = require("snippet-picker.actions")

local M = {}

local defaults = {
  title = "Snippets",
  layout = { width = 0.9, height = 0.85, preview_ratio = 0.6 },
  keys = { copy = "<C-y>" },
}
local config = defaults

function M.setup(opts)
  vim.validate("opts", opts, "table", true)
  local settings = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
  vim.validate("title", settings.title, "string")
  vim.validate("layout", settings.layout, "table")
  vim.validate("keys", settings.keys, "table")
  for _, name in ipairs({ "width", "height", "preview_ratio" }) do
    local value = settings.layout[name]
    assert(type(value) == "number" and value > 0 and value < 1, "layout." .. name .. " must be between 0 and 1")
  end
  local copy = settings.keys.copy
  assert(copy == false or (type(copy) == "string" and copy ~= ""), "keys.copy must be a key mapping or false")
  config = settings
end

local function dependency(module, plugin)
  local ok, result = pcall(require, module)
  if ok then
    return result
  end
  vim.notify(("Unable to load %s (%s): %s"):format(plugin, module, result), vim.log.levels.ERROR, {
    title = "Snippet Picker",
  })
end

function M.open()
  local ls = dependency("luasnip", "LuaSnip")
  local snacks = dependency("snacks", "Snacks.nvim")
  if not ls or not snacks then
    return
  end

  local items = source.get_items(ls)
  local input_keys, list_keys = {}, {}
  if config.keys.copy then
    input_keys[config.keys.copy] = { "copy_snippet", mode = { "n", "i" } }
    list_keys[config.keys.copy] = "copy_snippet"
  end

  local origins = setmetatable({}, { __mode = "k" })
  local origin = actions.current_location()
  local picker = snacks.picker.pick({
    title = config.title,
    items = items,

    layout = {
      layout = {
        box = "horizontal",
        width = config.layout.width,
        height = config.layout.height,
        border = "none",

        {
          box = "vertical",
          width = 0.5,
          border = "rounded",
          title = config.title,

          { win = "input", height = 1, border = "bottom" },
          { win = "list", border = "none" },
        },

        {
          box = "vertical",

          {
            win = "preview",
            height = config.layout.preview_ratio,
            border = "rounded",
            title = "Preview",
          },

          {
            box = "vertical",
            border = "rounded",
            title = "Details",
            w = { snippet_picker_details = true },
          },
        },
      },
    },

    format = function(item, picker)
      local win = picker.list.win.win
      local list_width = vim.api.nvim_win_is_valid(win or -1) and vim.api.nvim_win_get_width(win)
        or math.floor(vim.o.columns * 0.45)

      local trigger_width = math.min(20, math.max(8, math.floor(list_width * 0.3)))

      local name_width = math.max(1, list_width - trigger_width - 3)

      local function truncate(text, width)
        if vim.fn.strdisplaywidth(text) <= width then
          return text
        end

        local chars = math.min(vim.fn.strchars(text), width - 1)
        while chars > 0 do
          local prefix = vim.fn.strcharpart(text, 0, chars, 1)
          if vim.fn.strdisplaywidth(prefix .. "…") <= width then
            return prefix .. "…"
          end
          chars = chars - 1
        end
        return "…"
      end

      local trigger = truncate(item.trigger, trigger_width - 1)
      local name = truncate(item.name, name_width)

      local padding = math.max(1, trigger_width - vim.fn.strdisplaywidth(trigger))

      return {
        { trigger, "Special" },
        { string.rep(" ", padding) },
        { name, "Normal" },
      }
    end,

    preview = preview.show,
    confirm = function(p, item)
      actions.expand(p, item, ls, origins[p])
    end,

    on_show = function(p)
      if origins[p] then
        return
      end
      if origin then
        origins[p] = origin
      elseif vim.api.nvim_win_is_valid(p.main) then
        origins[p] = actions.current_location(p.main)
      end
    end,

    on_change = details.update,
    on_close = details.close,

    actions = {
      copy_snippet = actions.copy,
    },

    win = {
      input = {
        keys = input_keys,
      },

      list = {
        keys = list_keys,
      },

      preview = {
        focusable = true,
        wo = {
          number = true,
          wrap = true,
          linebreak = true,
          breakindent = true,
          cursorline = true,
        },
      },
    },
  })
  if picker then
    origins[picker] = origin
  end
  origin = nil
  return picker
end

return M
