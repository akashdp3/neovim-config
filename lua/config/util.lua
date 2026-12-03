-- Small helpers shared by the config (stand-ins for the LazyVim.* utilities
-- the old LazyVim setup relied on).
local M = {}

M.icons = {
	diagnostics = { Error = "\u{f057} ", Warn = "\u{f071} ", Hint = "\u{f0eb} ", Info = "\u{f05a} " },
	git = { added = "\u{f0fe} ", modified = "\u{f14b} ", removed = "\u{f146} " },
	kinds = {
		Array = "\u{ea8a} ",
		Boolean = "\u{f0a19} ",
		Class = "\u{eb5b} ",
		Color = "\u{eb5c} ",
		Control = "\u{ea68} ",
		Collapsed = "\u{f460} ",
		Constant = "\u{f03ff} ",
		Constructor = "\u{f423} ",
		Enum = "\u{f15d} ",
		EnumMember = "\u{f15d} ",
		Event = "\u{ea86} ",
		Field = "\u{f02b} ",
		File = "\u{ea7b} ",
		Folder = "\u{e5ff} ",
		Function = "\u{f0295} ",
		Interface = "\u{f0e8} ",
		Key = "\u{ea93} ",
		Keyword = "\u{eb62} ",
		Method = "\u{f0295} ",
		Module = "\u{f487} ",
		Namespace = "\u{f09ae} ",
		Null = "\u{e299} ",
		Number = "\u{f03a0} ",
		Object = "\u{ea8b} ",
		Operator = "\u{eb64} ",
		Package = "\u{f487} ",
		Property = "\u{f02b} ",
		Reference = "\u{eb36} ",
		Snippet = "\u{f113d} ",
		String = "\u{eab1} ",
		Struct = "\u{f01bc} ",
		Text = "\u{ea93} ",
		TypeParameter = "\u{ea92} ",
		Unit = "\u{ea96} ",
		Value = "\u{ea93} ",
		Variable = "\u{f002b} ",
	},
}

--- Project root for a buffer: the workspace of an attached LSP client that
--- contains the file, else the nearest `.git`/`lua` ancestor, else the cwd.
---@param buf? integer
function M.root(buf)
	buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
	local path = vim.api.nvim_buf_get_name(buf)
	path = path ~= "" and vim.fs.normalize(path) or nil
	if path then
		for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
			local roots = {}
			for _, ws in ipairs(client.config.workspace_folders or {}) do
				roots[#roots + 1] = vim.uri_to_fname(ws.uri)
			end
			roots[#roots + 1] = client.root_dir
			for _, root in ipairs(roots) do
				root = vim.fs.normalize(root)
				if path:sub(1, #root + 1) == root .. "/" then
					return root
				end
			end
		end
	end
	return vim.fs.root(buf, { ".git", "lua" }) or vim.fs.normalize(vim.uv.cwd())
end

--- Git root of the current buffer (falls back to `M.root`).
function M.git_root()
	return vim.fs.root(0, ".git") or M.root()
end

--- Run a code action of the given kind on the current buffer, e.g.
--- "source.organizeImports".
function M.action(kind)
	return function()
		vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
	end
end

--- Execute an LSP command; with `open`, show the resulting locations in Trouble.
---@param opts { command: string, arguments?: any[], open?: boolean, title?: string, filter?: string }
function M.execute(opts)
	local params = { command = opts.command, arguments = opts.arguments }
	if opts.open then
		require("trouble").open({ mode = "lsp_command", params = params })
		return
	end
	local client = vim.lsp.get_clients({ bufnr = 0, name = opts.filter })[1]
	if client then
		client:exec_cmd({ title = opts.title or opts.command, command = opts.command, arguments = opts.arguments }, { bufnr = 0 })
	end
end

return M
