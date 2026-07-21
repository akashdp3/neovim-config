local theme = require("config.theme")

local ok, tokyonight = pcall(require, "tokyonight")
if not ok then
	return
end

tokyonight.setup({
	style = theme.variant,
	light_style = "day",
	transparent = false,
	terminal_colors = true,
	styles = {
		comments = { italic = true },
		keywords = { italic = true },
		functions = {},
		variables = {},
	},
	dim_inactive = false,
})

vim.cmd.colorscheme(theme.colorscheme)

local function apply_cursor_highlights()
	local ok_colors, colors = pcall(require("tokyonight.colors").setup, { style = theme.variant })
	if not ok_colors then
		return
	end

	local fg = colors.bg
	local mode_colors = {
		CursorNormal = colors.blue, -- navigate / read
		CursorInsert = colors.green, -- write / add text
		CursorVisual = colors.magenta, -- select text
		CursorReplace = colors.red, -- overwrite / destructive edit
		CursorCommand = colors.yellow, -- command / execute
		CursorOperator = colors.orange, -- pending action, e.g. d/y/c
		CursorSelect = colors.purple, -- select-mode editing
		CursorTerminal = colors.cyan, -- terminal / shell interaction
		lCursor = colors.green, -- language-mapped insert cursor
	}

	for group, bg in pairs(mode_colors) do
		vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg })
	end
end

apply_cursor_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("UserCursorModeColors", { clear = true }),
	callback = apply_cursor_highlights,
})
