-- Filename (with its mini.icons icon) in the top-right corner of each window.
-- Special buffers (dashboards, pickers, help, etc.) get no winbar.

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

function _G.__winbar_filename()
	local name = vim.fn.expand("%:t")
	if name == "" then
		return "[No Name]"
	end
	local icon, hl = require("mini.icons").get("file", name)
	local modified = vim.bo.modified and " ●" or ""
	return "%#" .. hl .. "#" .. icon .. " %#WinbarFilename#" .. name .. modified
end

local function set_winbar()
	-- Floating windows (pickers, popups) never get a winbar
	if vim.api.nvim_win_get_config(0).relative ~= "" then
		return
	end
	if vim.tbl_contains(excluded_buftypes, vim.bo.buftype) or vim.tbl_contains(excluded_filetypes, vim.bo.filetype) then
		vim.wo.winbar = ""
		return
	end
	vim.wo.winbar = "%=%{%v:lua.__winbar_filename()%}  "
end

local function set_highlight()
	local ok, comment = pcall(vim.api.nvim_get_hl, 0, { name = "Comment", link = false })
	vim.api.nvim_set_hl(0, "WinbarFilename", { fg = ok and comment.fg or nil, bg = "NONE" })
end

local group = vim.api.nvim_create_augroup("user_winbar", { clear = true })
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "FileType", "BufModifiedSet" }, {
	group = group,
	callback = set_winbar,
})
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlight })
set_highlight()
