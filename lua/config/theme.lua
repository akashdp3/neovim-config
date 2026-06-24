local M = {}

M.name = "kanagawa"
M.variant = "wave"
M.colorscheme = "kanagawa-" .. M.variant

-- Kanagawa Wave colors for Ghostty sync.
M.ghostty = {
	background = "#1F1F28", -- sumiInk3
	foreground = "#DCD7BA", -- fujiWhite
	selection_background = "#2D4F67", -- waveBlue2
	selection_foreground = "#C8C093", -- oldWhite
	cursor_color = "#C8C093", -- oldWhite
	cursor_text = "#1F1F28", -- sumiInk3
}

return M
