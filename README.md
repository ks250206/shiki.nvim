# shiki.nvim

Neovim plugin for the [Shiki](https://github.com/ks250206/shiki-lang) programming language.

Checked against [Shiki v0.15.2](https://github.com/ks250206/shiki-lang/releases/tag/v0.15.2). After updating, reinstall the parser with `:TSUpdate shiki`.

## Features

- Filetype detection (`*.shiki` → `shiki`) and indentation/comment `ftplugin`
- Built-in LSP configuration for `shiki lsp --stdio` (native Neovim 0.11+ `vim.lsp.config` + Neovim 0.10 fallback)
- Automatic [`tree-sitter-shiki`](https://github.com/ks250206/tree-sitter-shiki) parser registration for `nvim-treesitter`
- Fallback Vim regex syntax highlighting (`syntax/shiki.vim`) when Tree-sitter is not installed
- Convenience commands: `:ShikiFmt`, `:ShikiCheck`, `:ShikiTest`, `:ShikiRun`, `:ShikiRestart`

## Installation

### `lazy.nvim`

```lua
{
  "ks250206/shiki.nvim",
  ft = "shiki",
  opts = {
    -- format_on_save = true,
  },
}
```

### Tree-sitter highlighting

With `shiki.nvim` installed alongside `nvim-treesitter`, install the grammar from [`ks250206/tree-sitter-shiki`](https://github.com/ks250206/tree-sitter-shiki):

```vim
:TSInstall shiki
```

### Configuration (defaults)

```lua
require("shiki").setup({
  cmd = { "shiki", "lsp", "--stdio" },
  root_markers = { "shiki.toml", ".git" },
  lsp = {
    enabled = true,
    on_attach = nil,
    capabilities = nil,
    settings = nil,
  },
  treesitter = {
    register = true,
    url = "https://github.com/ks250206/tree-sitter-shiki",
    queries = "queries",
  },
  format_on_save = false,
})
```

## Requirements

- Neovim `>= 0.10` (`0.11+` recommended for native `vim.lsp.config`)
- `shiki` CLI on `PATH` (for LSP and `:Shiki*` commands)

## Testing

```bash
nvim --headless -u NONE -S tests/smoke.lua
```

## License

MIT
