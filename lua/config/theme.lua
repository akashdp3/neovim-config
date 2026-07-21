local M = {}

M.name = "tokyonight"
M.variant = "night"
M.colorscheme = "tokyonight-" .. M.variant

-- Tokyonight Night colors for Ghostty sync.
M.ghostty = {
	background = "#1A1B26", -- bg
	foreground = "#C0CAF5", -- fg
	selection_background = "#283457", -- bg_visual
	selection_foreground = "#C0CAF5", -- fg
	cursor_color = "#C0CAF5", -- fg
	cursor_text = "#1A1B26", -- bg
}

return M
