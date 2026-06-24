local theme = require("config.theme")

local ok, kanagawa = pcall(require, "kanagawa")
if not ok then
	return
end

kanagawa.setup({
	compile = false,
	undercurl = true,
	commentStyle = { italic = true },
	functionStyle = {},
	keywordStyle = { italic = true },
	statementStyle = { bold = true },
	typeStyle = {},
	transparent = false,
	dimInactive = false,
	terminalColors = true,
	theme = theme.variant,
	background = {
		dark = "wave",
		light = "lotus",
	},
})

vim.cmd.colorscheme(theme.colorscheme)

local function apply_cursor_highlights()
	local ok_colors, colors = pcall(require("kanagawa.colors").setup, { theme = theme.variant })
	if not ok_colors then
		return
	end
	local p = colors.palette

	local fg = p.sumiInk3
	local mode_colors = {
		CursorNormal = p.crystalBlue, -- navigate / read
		CursorInsert = p.springGreen, -- write / add text
		CursorVisual = p.oniViolet, -- select text
		CursorReplace = p.waveRed, -- overwrite / destructive edit
		CursorCommand = p.carpYellow, -- command / execute
		CursorOperator = p.surimiOrange, -- pending action, e.g. d/y/c
		CursorSelect = p.springViolet2, -- select-mode editing
		CursorTerminal = p.waveAqua2, -- terminal / shell interaction
		lCursor = p.springGreen, -- language-mapped insert cursor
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
