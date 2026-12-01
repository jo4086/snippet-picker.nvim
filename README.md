# snippet-picker.nvim

Search LuaSnip snippets available in the current buffer with Snacks Picker. Preview the snippet body and metadata, then expand the selected snippet or copy its text.

![Snippets picker showing the snippet list, Preview, and Details](assets/picker.png)

Screenshot layout `{ width = 0.7, height = 0.7, preview_ratio = 0.65 }`.

## Requirements

- Neovim 0.11.3 or later. The vim.pack example requires Neovim 0.12 or later.
- LuaSnip (`L3MON4D3/LuaSnip`) and Snacks.nvim (`folke/snacks.nvim`).
- A Neovim clipboard provider for system clipboard copying. See `:help clipboard`.

## Installation

### lazy.nvim

Add this plugin spec. If you already configure Snacks.nvim, enable Picker in your existing spec and use `"folke/snacks.nvim"` in the dependency list below.

```lua
return {
  "jo4086/snippet-picker.nvim",
  main = "snippet-picker",
  dependencies = {
    "L3MON4D3/LuaSnip",
    { "folke/snacks.nvim", opts = { picker = { enabled = true } } },
  },
  opts = {},
  keys = {
    {
      "<leader>sz",
      function()
        require("snippet-picker").open()
      end,
      desc = "Search Snippets",
    },
  },
}
```

For a local checkout, replace the repository string in the spec with `dir = vim.fn.expand("~/path/to/snippet-picker.nvim"),`.

### vim.pack

Add the three plugins in `init.lua`, then apply the [shared configuration](#shared-configuration).

```lua
vim.pack.add({
  "https://github.com/L3MON4D3/LuaSnip",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/jo4086/snippet-picker.nvim",
})
```

### Manual installation

Run `:echo stdpath('data')` in Neovim to find the data directory. Set `nvim_data_dir` to that path and run these commands in your shell.

```sh
nvim_data_dir="$HOME/.local/share/nvim"
packages="$nvim_data_dir/site/pack/snippet-picker/start"
mkdir -p "$packages"
git clone https://github.com/L3MON4D3/LuaSnip "$packages/LuaSnip"
git clone https://github.com/folke/snacks.nvim "$packages/snacks.nvim"
git clone https://github.com/jo4086/snippet-picker.nvim "$packages/snippet-picker.nvim"
```

Add the [shared configuration](#shared-configuration) and restart Neovim. Neovim loads packages from this directory on startup.

### Shared configuration

Add this to `init.lua` after installing with vim.pack or manually. If you already initialize Snacks, add `picker = { enabled = true }` to your existing `setup()` call.

```lua
require("snacks").setup({ picker = { enabled = true } })
require("snippet-picker").setup({})

vim.keymap.set("n", "<leader>sz", function()
  require("snippet-picker").open()
end, { desc = "Search Snippets" })
```

The picker shows snippets registered with LuaSnip. Configure snippet loaders in your LuaSnip setup. For example, to load Lua snippets from the `snippets/` subdirectory of your Neovim configuration, add the following.

```lua
require("luasnip.loaders.from_lua").lazy_load({
  paths = { vim.fn.stdpath("config") .. "/snippets" },
})
```

## Usage

- Open the picker with `<leader>sz` from the examples above or call `require("snippet-picker").open()` from Lua.
- Search by trigger, name, description, or filetype. Inspect the current match in the Preview and Details panels.
- Press `<CR>` to expand at the original editing position. Press `<C-y>` to copy LuaSnip's preview text, including any placeholders, to the system clipboard.

## Configuration

Call `require("snippet-picker").setup(opts)` from Lua or set `opts` in your lazy.nvim spec. The picker uses these defaults when opened without setup or when an option is omitted.

| Option | Default | Description |
| --- | --- | --- |
| `title` | `"Snippets"` | Picker and list panel title |
| `layout.width` | `0.9` | Fraction of the editor width |
| `layout.height` | `0.85` | Fraction of the editor height |
| `layout.preview_ratio` | `0.6` | Fraction of the right panel height used for the preview |
| `keys.copy` | `"<C-y>"` | Picker copy key. Set to `false` to disable it. |

Layout ratios must be greater than 0 and less than 1.

See `:help snippet-picker` for Neovim help and [CONTRIBUTING.md](CONTRIBUTING.md) for development and verification.

## License

[Apache License 2.0](LICENSE)
