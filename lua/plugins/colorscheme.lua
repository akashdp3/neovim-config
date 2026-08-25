local theme = require("config.theme")

local ok, rose_pine = pcall(require, "rose-pine")
if not ok then
	return
end

rose_pine.setup({
	variant = theme.variant,
	dark_variant = "main",
	dim_inactive_windows = false,
	extend_background_behind_borders = true,
	enable = {
		terminal = true,
		legacy_highlights = true,
		migrations = true,
	},
	styles = {
		bold = true,
		italic = true,
		transparency = false,
	},
})

vim.cmd.colorscheme(theme.colorscheme)

local function apply_cursor_highlights()
	local ok_colors, colors = pcall(require, "rose-pine.palette")
	if not ok_colors then
		return
	end

	local fg = colors.base
	local mode_colors = {
		CursorNormal = colors.pine, -- navigate / read
		CursorInsert = colors.leaf, -- write / add text
		CursorVisual = colors.iris, -- select text
		CursorReplace = colors.love, -- overwrite / destructive edit
		CursorCommand = colors.gold, -- command / execute
		CursorOperator = colors.rose, -- pending action, e.g. d/y/c
		CursorSelect = colors.subtle, -- select-mode editing
		CursorTerminal = colors.foam, -- terminal / shell interaction
		lCursor = colors.leaf, -- language-mapped insert cursor
	}

	for group, bg in pairs(mode_colors) do
		vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg })
	end
end

local function apply_winbar_highlights()
	local ok_colors, colors = pcall(require, "rose-pine.palette")
	if not ok_colors then
		return
	end

	vim.api.nvim_set_hl(0, "WinbarFilename", { fg = colors.subtle, bg = "NONE" })
end

apply_cursor_highlights()
apply_winbar_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("UserCursorModeColors", { clear = true }),
	callback = function()
		apply_cursor_highlights()
		apply_winbar_highlights()
	end,
})
