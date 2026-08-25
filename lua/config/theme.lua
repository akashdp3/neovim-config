local M = {}

M.name = "rose-pine"
M.variant = "main"
M.colorscheme = "rose-pine-" .. M.variant

-- Rose Pine Main colors for Ghostty sync.
M.ghostty = {
	background = "#191724", -- base
	foreground = "#E0DEF4", -- text
	selection_background = "#403D52", -- highlight_med
	selection_foreground = "#E0DEF4", -- text
	cursor_color = "#E0DEF4", -- text
	cursor_text = "#191724", -- base
}

return M
