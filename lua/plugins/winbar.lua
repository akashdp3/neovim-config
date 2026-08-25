-- Filename in the top-right corner of each window, using mini.icons for
-- the filetype icon. Special buffers (dashboards, pickers, help, etc.) are
-- left without a winbar.

local excluded_filetypes = {
	"help",
	"TelescopePrompt",
	"telescope",
	"lazy",
	"mason",
	"trouble",
	"diffview",
	"DiffviewFiles",
	"qf",
	"netrw",
	"snacks_dashboard",
	"snacks_terminal",
	"notify",
}

local excluded_buftypes = {
	"nofile",
	"terminal",
	"quickfix",
	"prompt",
	"help",
}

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
	if vim.tbl_contains(excluded_buftypes, vim.bo.buftype) or vim.tbl_contains(excluded_filetypes, vim.bo.filetype) then
		vim.wo.winbar = ""
		return
	end
	vim.wo.winbar = "%=%{%v:lua.__winbar_filename()%}  "
end

local group = vim.api.nvim_create_augroup("Winbar", { clear = true })
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "FileType", "BufModifiedSet" }, {
	group = group,
	callback = set_winbar,
})
