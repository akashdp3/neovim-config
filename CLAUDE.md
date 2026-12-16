# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Neovim configuration for **Neovim 0.12+** using the native **`vim.pack`** plugin manager (no lazy.nvim, no LazyVim). All plugins are declared in `lua/plugins/init.lua` and loaded eagerly on startup. It reproduces what a previous LazyVim setup provided (snacks, noice, lualine, blink.cmp, language extras, etc.) as plain modules.

## Architecture

```
init.lua                   # config → plugins → config.mappings (personal keymaps last, so they win)
lua/
  config/
    init.lua               # mapleader (space) / maplocalleader (\), requires the rest
    options.lua            # vim.opt settings
    autocmds.lua           # general autocmds, per-mode cursor colors, TS/HTML 4-space indent
    commands.lua           # :Format*, :Lint*, :Session*, :PackUpdate, :PackClean, reports
    mappings.lua           # general keymaps (ex-LazyVim defaults) + personal keymaps
    appearance.lua         # :Theme / :Font — syncs colorscheme + font to Ghostty, Kitty, tmux
    tmux.lua               # <C-h/j/k/l> across Neovim splits and tmux panes
    util.lua               # icons, project root detection, LSP action helpers
  plugins/
    init.lua               # vim.pack.add() list, PackChanged build hooks, require order
    snacks.lua             # snacks.nvim (dashboard, picker, explorer, notifier, terminal…) + picker keymaps
    colorscheme.lua        # theme plugin setup; loads the saved :Theme
    ui.lua                 # mini.icons, noice, lualine
    which-key.lua          # key hints + groups
    mini.lua               # mini.ai, mini.pairs, mini.surround (gs…), mini.hipatterns, mini.sessions
    editor.lua             # flash, grug-far, todo-comments, persistence, ts-comments
    telescope.lua          # telescope + file browser (<leader>f…)
    trouble.lua            # trouble.nvim
    gitsigns.lua, diffview.lua
    treesitter.lua         # nvim-treesitter (main), textobject motions, autotag
    lsp.lua                # diagnostics config, servers, Mason, LSP keymaps
    blink.lua              # completion (blink.cmp) + lazydev
    conform.lua            # formatters + format-on-save (returns M.format / M.enabled)
    lint.lua               # nvim-lint
    lang.lua               # rustaceanvim, crates, clangd_extensions, venv-selector, dadbod, markdown-preview
    markdown.lua           # render-markdown
    obsidian.lua           # obsidian.nvim (only if ~/Code/notes exists)
    dap.lua                # nvim-dap + dap-ui + virtual text
    winbar.lua             # filename in the top-right of each window
```

## Key conventions

- **Adding a plugin**: add `{ src = gh("owner/repo") }` to the `vim.pack.add` list in `lua/plugins/init.lua`, create/extend a module in `lua/plugins/`, and `require` it at the bottom of `init.lua`. Build steps go in the `PackChanged` autocmd at the top of that file. `nvim-pack-lock.json` is the lockfile — commit it.
- **Updating / cleaning plugins**: `:PackUpdate` (review, then `:write` to confirm), `:PackClean` removes installed plugins no longer listed.
- **Keymaps**: personal keymaps live in `lua/config/mappings.lua`, which loads after every plugin so it overrides plugin defaults. LSP keymaps are buffer-local, set with `Snacks.keymap.set(..., { lsp = { method = … } })` in `lua/plugins/lsp.lua`, so they only exist when the server supports the method.
- **LSP**: servers are the `servers` table in `lua/plugins/lsp.lua` (configured with `vim.lsp.config`, enabled with `vim.lsp.enable`). Mason installs them plus the `tools` list. Rust is handled by rustaceanvim (`lang.lua`), not `rust_analyzer`.
- **Formatting**: conform.nvim on save when `vim.g.autoformat` is true; `vim.b.autoformat` overrides per buffer. Toggles: `<leader>uf` / `<leader>tf` / `:FormatToggle` (buffer), `:FormatToggleGlobal`. ESLint "fix all" runs first when the eslint server is attached.
- **Folding**: indent by default; treesitter folds per filetype; LSP `foldexpr` once a server with `foldingRange` attaches.
- **Icons**: write Nerd Font glyphs as Lua escapes (`"\u{f057}"`), not literal characters — private-use glyphs are easily lost by editors/tools.

## Reloading / testing changes

- `<leader><leader>x` — source the current file (`:luafile %`)
- `<leader>x` — execute current line as Lua
- `<leader><leader>r` — restart Neovim (`:restart`)
- `:LspRestartAll`, `:LspInfoAll`, `:FormatInfo`, `:ConfigHealth`
- Headless smoke test: `nvim --headless +qa` must print nothing.

## Language servers (Mason)

`lua_ls`, `vtsls` (+ Vue plugin), `vue_ls`, `eslint`, `tailwindcss`, `jsonls`, `yamlls` (SchemaStore), `cssls`, `html`, `mdx_analyzer`, `astro`, `taplo`, `marksman`, `dockerls`, `docker_compose_language_service`, `gopls`, `pyright`, `ruff`, `clangd`; rust-analyzer via rustaceanvim.

Python: `pyright` for types/navigation, `ruff` for lint + fixes (its hover/definition are disabled).

## Formatters (conform.nvim)

- Lua → `stylua`; sh → `shfmt`; fish → `fish_indent`
- JS/TS/JSON/CSS/HTML/YAML/Vue/Markdown/MDX/Astro → `prettier` (TS/TSX/HTML default to 4-space unless the project config says otherwise)
- Markdown/MDX also → `markdownlint-cli2` (only when it reports issues), `markdown-toc` (only with a `<!-- toc -->` marker)
- Python → `ruff_organize_imports`, `ruff_format`
- Go → `goimports`, `gofumpt`
- SQL → `sqlfluff`
- Rust, C/C++ and anything else → LSP formatting fallback
