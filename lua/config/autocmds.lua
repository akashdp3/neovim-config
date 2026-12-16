local function augroup(name)
	return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("checktime"),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

-- Highlight on yank
autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Equalize splits when the terminal is resized
autocmd("VimResized", {
	group = augroup("resize_splits"),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Go to the last cursor position when opening a buffer
autocmd("BufReadPost", {
	group = augroup("last_loc"),
	callback = function(event)
		local buf = event.buf
		if vim.bo[buf].filetype == "gitcommit" or vim.b[buf].user_last_loc then
			return
		end
		vim.b[buf].user_last_loc = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Close helper/list windows with q
autocmd("FileType", {
	group = augroup("close_with_q"),
	pattern = {
		"PlenaryTestPopup",
		"checkhealth",
		"dap-float",
		"dbout",
		"gitsigns-blame",
		"grug-far",
		"help",
		"lspinfo",
		"notify",
		"qf",
		"startuptime",
	},
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.schedule(function()
			vim.keymap.set("n", "q", function()
				vim.cmd("close")
				pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
			end, { buffer = event.buf, silent = true, desc = "Quit buffer" })
		end)
	end,
})

autocmd("FileType", {
	group = augroup("man_unlisted"),
	pattern = "man",
	callback = function(event)
		vim.bo[event.buf].buflisted = false
	end,
})

-- Wrap and spell-check prose
autocmd("FileType", {
	group = augroup("wrap_spell"),
	pattern = { "text", "plaintex", "typst", "gitcommit", "markdown", "mdx" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Don't conceal quotes in JSON
autocmd("FileType", {
	group = augroup("json_conceal"),
	pattern = { "json", "jsonc", "json5" },
	callback = function()
		vim.opt_local.conceallevel = 0
	end,
})

-- Create missing parent directories on save
autocmd("BufWritePre", {
	group = augroup("auto_create_dir"),
	callback = function(event)
		if event.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- 4-space indentation for TypeScript / TSX / HTML (everything else defaults to 2)
autocmd("FileType", {
	group = augroup("ts_indent"),
	pattern = { "typescript", "typescriptreact", "html" },
	callback = function()
		vim.opt_local.shiftwidth = 4
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.expandtab = true
	end,
})

-- Per-mode cursor colors derived from the active colorscheme's own highlight
-- groups, so they stay correct across :Theme switches. Shapes: options.lua.
local function set_cursor_highlights()
	local function fg(group, fallback)
		local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
		if ok and hl.fg then
			return string.format("#%06x", hl.fg)
		end
		return fallback
	end
	local ok, normal_hl = pcall(vim.api.nvim_get_hl, 0, { name = "Normal", link = false })
	local normal_bg = (ok and normal_hl.bg) and string.format("#%06x", normal_hl.bg) or "#000000"

	vim.api.nvim_set_hl(0, "CursorNormal", { bg = fg("Function", "#82aaff"), fg = normal_bg })
	vim.api.nvim_set_hl(0, "CursorInsert", { link = "CursorNormal" })
	vim.api.nvim_set_hl(0, "CursorVisual", { bg = fg("Identifier", "#c099ff"), fg = normal_bg })
	vim.api.nvim_set_hl(0, "CursorReplace", { bg = fg("ErrorMsg", "#c53b53"), fg = normal_bg })
	vim.api.nvim_set_hl(0, "CursorCommand", { bg = fg("WarningMsg", "#ffc777"), fg = normal_bg })
	vim.api.nvim_set_hl(0, "CursorTerm", { bg = fg("Constant", "#ff966c"), fg = normal_bg })
end

autocmd("ColorScheme", { group = augroup("cursor_highlights"), callback = set_cursor_highlights })
set_cursor_highlights()
