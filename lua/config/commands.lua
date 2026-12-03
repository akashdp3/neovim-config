local command = vim.api.nvim_create_user_command

-- ── Formatting ────────────────────────────────────────────────────────────────
-- vim.g.autoformat is the global switch; vim.b.autoformat (when set) overrides
-- it for one buffer. Used by the format-on-save hook in plugins/conform.lua.

local function notify_toggle(what, enabled)
	vim.notify(what .. (enabled and " enabled" or " disabled"), vim.log.levels.INFO)
end

command("Format", function()
	require("plugins.conform").format({ force = true })
end, { desc = "Format current buffer" })

command("FormatToggle", function()
	local enabled = require("plugins.conform").enabled()
	vim.b.autoformat = not enabled
	notify_toggle("Autoformat (buffer)", not enabled)
end, { desc = "Toggle autoformat for current buffer" })

command("FormatToggleGlobal", function()
	vim.g.autoformat = not vim.g.autoformat
	vim.b.autoformat = nil
	notify_toggle("Autoformat (global)", vim.g.autoformat)
end, { desc = "Toggle autoformat globally" })

-- ── Diagnostics / LSP ─────────────────────────────────────────────────────────

command("DiagnosticsToggleVirtualText", function()
	local enabled = vim.diagnostic.config().virtual_text ~= false
	vim.diagnostic.config({ virtual_text = not enabled and require("plugins.lsp").virtual_text or false })
	notify_toggle("Diagnostic virtual text", not enabled)
end, { desc = "Toggle diagnostic virtual text" })

command("InlayHintsToggle", function()
	local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
	vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
	notify_toggle("Inlay hints", not enabled)
end, { desc = "Toggle inlay hints for current buffer" })

command("LspRestartAll", function()
	vim.lsp.stop_client(vim.lsp.get_clients())
	vim.cmd("edit")
end, { desc = "Restart all LSP clients for current session" })

command("NotifyHistory", function()
	Snacks.picker.notifications()
end, { desc = "Show notification history" })

-- ── DAP ───────────────────────────────────────────────────────────────────────

command("DapClearBreakpoints", function()
	require("dap").clear_breakpoints()
	vim.notify("All breakpoints cleared", vim.log.levels.INFO)
end, { desc = "Clear all DAP breakpoints" })

command("DapUIToggle", function()
	require("dapui").toggle()
end, { desc = "Toggle DAP UI" })

-- ── Reports ───────────────────────────────────────────────────────────────────

local function scratch_report(title, lines)
	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false
	vim.bo[buf].filetype = "markdown"
	vim.api.nvim_buf_set_name(buf, title)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.cmd.vsplit()
	vim.api.nvim_win_set_buf(0, buf)
end

command("LspInfoAll", function()
	local lines = { "# LSP clients", "" }
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if #clients == 0 then
		lines[#lines + 1] = "No LSP clients attached to current buffer."
	end
	for _, client in ipairs(clients) do
		lines[#lines + 1] = "- `" .. client.name .. "` root: `" .. (client.root_dir or "") .. "`"
	end
	scratch_report("LspInfoAll", lines)
end, { desc = "Show all LSP clients for current buffer" })

command("FormatInfo", function()
	local lines = { "# Format", "" }
	for _, formatter in ipairs(require("conform").list_formatters(0)) do
		lines[#lines + 1] = "- `" .. formatter.name .. "`" .. (formatter.available and "" or " (missing)")
	end
	lines[#lines + 1] = ""
	lines[#lines + 1] = "- autoformat: `" .. (require("plugins.conform").enabled() and "enabled" or "disabled") .. "`"
	scratch_report("FormatInfo", lines)
end, { desc = "Show formatter information" })

command("ConfigHealth", function()
	scratch_report("ConfigHealth", {
		"# Config health",
		"",
		"- colorscheme: `" .. (vim.g.colors_name or "unknown") .. "`",
		"- autoformat: `" .. (require("plugins.conform").enabled() and "enabled" or "disabled") .. "`",
		"- lint: `" .. ((vim.g.disable_lint or vim.b.disable_lint) and "disabled" or "enabled") .. "`",
		"- cwd: `" .. vim.uv.cwd() .. "`",
		"- root: `" .. require("config.util").root() .. "`",
		"- filetype: `" .. vim.bo.filetype .. "`",
		"- LSP clients: `" .. #vim.lsp.get_clients({ bufnr = 0 }) .. "`",
	})
end, { desc = "Show config health summary" })

-- ── Sessions (mini.sessions; persistence.nvim also auto-saves, see <leader>q*) ─

command("SessionSave", function(opts)
	local name = opts.args ~= "" and opts.args or vim.fn.fnamemodify(vim.uv.cwd(), ":t")
	require("mini.sessions").write(name, { force = true })
	vim.notify("Session saved: " .. name, vim.log.levels.INFO)
end, { nargs = "?", desc = "Save a named session" })

command("SessionLoad", function(opts)
	require("mini.sessions").read(opts.args)
end, {
	nargs = 1,
	desc = "Load a named session",
	complete = function()
		return vim.tbl_keys(require("mini.sessions").detected)
	end,
})

-- ── Plugins ───────────────────────────────────────────────────────────────────

command("PackUpdate", function()
	vim.pack.update()
end, { desc = "Update plugins (vim.pack)" })

command("PackClean", function()
	local unused = vim.iter(vim.pack.get())
		:filter(function(p)
			return not p.active
		end)
		:map(function(p)
			return p.spec.name
		end)
		:totable()
	if #unused == 0 then
		return vim.notify("No unused plugins", vim.log.levels.INFO)
	end
	vim.pack.del(unused)
	vim.notify("Removed: " .. table.concat(unused, ", "), vim.log.levels.INFO)
end, { desc = "Delete installed plugins that are no longer in the config" })
