-- Cursor configuration: blinking block cursor with different colors per mode
local cursor_blink = "blinkwait700-blinkoff400-blinkon250"
vim.opt.guicursor = {
	"n:block-CursorNormal/lCursor-" .. cursor_blink,
	"v:block-CursorVisual/lCursor-" .. cursor_blink,
	"c:block-CursorCommand/lCursor-" .. cursor_blink,
	"i-ci-ve:block-CursorInsert/lCursor-" .. cursor_blink,
	"r-cr:block-CursorReplace/lCursor-" .. cursor_blink,
	"o:block-CursorOperator/lCursor-" .. cursor_blink,
	"sm:block-CursorSelect/lCursor-" .. cursor_blink,
	"t:block-CursorTerminal/lCursor-" .. cursor_blink,
}

pcall(function()
	require("vim._core.ui2").enable()
end)

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

vim.opt.swapfile = false
vim.opt.backup = false

vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"

vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.scrolloff = 16
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"

-- 250ms is snappy without hammering CursorHold/gitsigns each frame.
vim.opt.updatetime = 250
-- Short timeoutlen keeps mapped sequences responsive after collision cleanup.
vim.opt.timeoutlen = 300

-- Cursorline for better visibility
vim.opt.cursorline = true

-- Keep the command line quiet until it has something useful to show.
vim.opt.cmdheight = 0
vim.opt.showmode = false
vim.opt.laststatus = 3
vim.opt.showtabline = 0

-- Better split behavior
vim.opt.splitbelow = true
vim.opt.splitright = true

-- System clipboard
vim.opt.clipboard = "unnamedplus"

-- Better gf on paths like @scope/pkg and ~/foo
vim.opt.isfname:append("@-@")

-- Better completion experience
vim.opt.completeopt = "menuone,popup"
vim.opt.pumborder = "rounded"
vim.opt.pummaxwidth = 80
vim.opt.pumheight = 15

-- Global floating window border (applies to all floats: hover, diagnostics, etc.)
vim.opt.winborder = "rounded"

-- Folding — LSP expr is set on LspAttach; fall back to indent
vim.opt.foldmethod = "indent"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99

-- Inline char-level diff highlighting
vim.opt.diffopt:append("inline:char")

-- Confirm before closing unsaved buffers
vim.opt.confirm = true

-- Allow trusted project-local .nvim.lua/.nvimrc config.
vim.opt.exrc = true

vim.opt.list = true
vim.opt.listchars = {
	tab = "  ",
	trail = "·",
	extends = "›",
	precedes = "‹",
	nbsp = "␣",
}

vim.opt.fillchars = {
	fold = " ",
	foldopen = "",
	foldclose = "",
	foldsep = " ",
	diff = "╱",
	eob = " ",
}

-- Font configuration (GUI clients: neovide, nvim-qt, etc.). Sized for 4K.
vim.o.guifont = "JetBrainsMono Nerd Font Mono:h16"
if vim.g.neovide then
	vim.g.neovide_scale_factor = 1.25
	vim.g.neovide_transparency = 0.9
end

vim.filetype.add({
	extension = {
		mdx = "mdx",
	},
})
