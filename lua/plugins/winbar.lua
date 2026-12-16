-- Filename (with its mini.icons icon) in a small float at the top-right corner
-- of each window (incline.nvim). Special buffers (dashboards, pickers, help,
-- etc.) get no float.

local excluded_filetypes = {
	"help",
	"TelescopePrompt",
	"telescope",
	"mason",
	"trouble",
	"diffview",
	"DiffviewFiles",
	"qf",
	"netrw",
	"snacks_dashboard",
	"snacks_terminal",
	"snacks_picker_list",
	"snacks_picker_input",
	"snacks_layout_box",
	"notify",
	"noice",
	"dbui",
	"grug-far",
}
local excluded_buftypes = { "nofile", "terminal", "quickfix", "prompt", "help" }

local function set_highlight()
	local function get(name)
		local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
		return ok and hl or {}
	end
	local float, comment, normal = get("NormalFloat"), get("Comment"), get("Normal")
	local bg = float.bg or get("CursorLine").bg or normal.bg
	vim.api.nvim_set_hl(0, "InclineNormal", { fg = normal.fg, bg = bg, bold = true })
	vim.api.nvim_set_hl(0, "InclineNormalNC", { fg = comment.fg, bg = bg })
end

require("incline").setup({
	window = {
		placement = { horizontal = "right", vertical = "top" },
		margin = { horizontal = 1, vertical = 1 },
		padding = 1,
		zindex = 30,
	},
	hide = { cursorline = "focused_win", only_win = false },
	ignore = {
		buftypes = excluded_buftypes,
		filetypes = excluded_filetypes,
		floating_wins = true,
		unlisted_buffers = false,
		wintypes = "special",
	},
	render = function(props)
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if name == "" then
			name = "[No Name]"
		end
		local icon, hl = require("mini.icons").get("file", name)
		local modified = vim.bo[props.buf].modified and { " \u{25cf}", group = "DiagnosticWarn" } or ""
		return { { icon .. " ", group = hl }, name, modified }
	end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("user_incline", { clear = true }),
	callback = set_highlight,
})
set_highlight()
