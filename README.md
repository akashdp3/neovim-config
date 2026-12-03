# neovim-config

Personal Neovim config for **Neovim 0.12+**, using the built-in `vim.pack` plugin manager.

## Install

```sh
git clone https://github.com/akashdp3/neovim-config ~/.config/nvim
nvim   # first start installs plugins, treesitter parsers and Mason tools
```

Needs: Neovim ≥ 0.12, git, a Nerd Font, `rg`, `fd`, `lazygit`, the `tree-sitter` CLI and a C compiler (for parsers), Node (for JS/TS tooling). Rust projects need a toolchain with `rustfmt` and `clippy`.

## What's included

- **Completion**: blink.cmp with LSP, snippets (friendly-snippets), paths, buffer words, lazydev (Lua), dadbod (SQL).
- **LSP**: Lua, TypeScript/JavaScript (vtsls), Vue, Tailwind, ESLint, JSON/YAML (SchemaStore), CSS, HTML, MDX, Astro, TOML, Markdown, Docker, Go, Python (pyright + ruff), C/C++ (clangd), Rust (rustaceanvim). Inlay hints are on by default.
- **Formatting on save**: conform.nvim (prettier, stylua, ruff, goimports/gofumpt, sqlfluff, …) with LSP fallback.
- **Linting**: nvim-lint (golangci-lint, hadolint, markdownlint, shellcheck, sqlfluff) + the ESLint server.
- **UI**: snacks.nvim (dashboard, picker, explorer, notifier, terminal, scratch, zen), noice, lualine, which-key, a winbar with the filename, render-markdown.
- **Editing**: flash, mini.ai / pairs / surround (`gs…`), treesitter textobject motions, grug-far search & replace, todo-comments, trouble.
- **Git**: gitsigns, diffview, lazygit (floating terminal).
- **Debugging**: nvim-dap + dap-ui (js, chrome, delve, codelldb via Mason).
- **Appearance sync**: `:Theme` / `:Font` switch (rose-pine, catppuccin, Monokai Pro, Night Owl) the colorscheme and font in Neovim, Ghostty, Kitty and tmux together.

## Keys

`<leader>` is Space, `<localleader>` is `\`. Press `<leader>` and wait for which-key, or `<leader>sk` to search all keymaps.

| Key | Action |
| --- | --- |
| `<leader>ff` / `<leader>fg` / `<leader><space>` | Find files / live grep (Telescope) / find files in project (Snacks) |
| `<leader>e` | File explorer |
| `<leader>sg`, `<leader>sw`, `<leader>sr` | Grep, grep word, search & replace |
| `gd` / `gr` / `gy` / `gI` / `K` | Definition / references / type definition / implementation / hover |
| `<leader>ca` / `<leader>cr` / `<leader>cf` | Code action / rename / format |
| `<leader>co` / `<leader>cM` | Organize imports / add missing imports (TS) |
| `<leader>rr` / `<leader>rt` | Rust runnables / tests |
| `<leader>xx` / `<leader>xd` / `]d` `[d` | Diagnostics list / float / next & previous |
| `<leader>gg` / `<leader>lg` | Lazygit (snacks / floating terminal) |
| `]h` `[h`, `<leader>gh…` / `<leader>h…` | Git hunks |
| `<leader>gv` / `<leader>gH` | Diffview / git history |
| `s` / `S` | Flash jump / treesitter select |
| `gsa` / `gsd` / `gsr` | Add / delete / replace surrounding |
| `<C-h/j/k/l>` | Move between splits and tmux panes |
| `<C-/>` | Toggle terminal |
| `<leader>uC` / `<leader>uF` / `<leader>ut` | Pick theme / font / show theme info |
| `<leader>uf` / `<leader>uh` | Toggle format-on-save (buffer) / inlay hints |
| `<leader>u` | Undotree |
| `<leader>qs` / `<leader>ss` / `<leader>sl` | Restore session / save / load named session |
| `<leader>d…` | Debugging |

## Maintenance

- `:PackUpdate` — update plugins (review the diff, `:write` to apply). The lockfile is `nvim-pack-lock.json`.
- `:PackClean` — remove plugins no longer listed in the config.
- `:Mason` — language servers and tools. `:checkhealth vim.lsp` for LSP issues.
