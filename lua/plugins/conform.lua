local M = {}

-- Prettier runs for these filetypes, or for any file it has a parser for.
local prettier_fts = {
	"css", "graphql", "handlebars", "html", "javascript", "javascriptreact", "json", "jsonc", "less",
	"markdown", "mdx", "scss", "typescript", "typescriptreact", "vue", "yaml",
}

local parser_cache = {}
local function prettier_has_parser(ctx)
	if vim.tbl_contains(prettier_fts, vim.bo[ctx.buf].filetype) then
		return true
	end
	if parser_cache[ctx.filename] == nil then
		local ret = vim.fn.system({ "prettier", "--file-info", ctx.filename })
		local ok, parser = pcall(function()
			return vim.json.decode(ret).inferredParser
		end)
		parser_cache[ctx.filename] = ok and parser ~= nil and parser ~= vim.NIL
	end
	return parser_cache[ctx.filename]
end

local formatters_by_ft = {
	lua = { "stylua" },
	fish = { "fish_indent" },
	sh = { "shfmt" },
	go = { "goimports", "gofumpt" },
	python = { "ruff_organize_imports", "ruff_format" },
	markdown = { "prettier", "markdownlint-cli2", "markdown-toc" },
	mdx = { "prettier", "markdownlint-cli2", "markdown-toc" },
	astro = { "prettier" },
	sql = { "sqlfluff" },
	mysql = { "sqlfluff" },
	plsql = { "sqlfluff" },
	-- Rust formats through rust-analyzer (rustfmt) via the LSP fallback.
}
for _, ft in ipairs(prettier_fts) do
	formatters_by_ft[ft] = formatters_by_ft[ft] or { "prettier" }
end

require("conform").setup({
	default_format_opts = {
		timeout_ms = 3000,
		async = false,
		quiet = false,
		lsp_format = "fallback",
	},
	formatters_by_ft = formatters_by_ft,
	formatters = {
		injected = { options = { ignore_errors = true } },
		prettier = {
			condition = function(_, ctx)
				return prettier_has_parser(ctx)
			end,
			-- 4-space indent for TS/TSX/HTML unless the project's prettier config says otherwise
			prepend_args = function(_, ctx)
				local ft = vim.bo[ctx.buf].filetype
				if ft == "typescript" or ft == "typescriptreact" or ft == "html" then
					return { "--tab-width", "4", "--config-precedence", "prefer-file" }
				end
				return {}
			end,
		},
		sqlfluff = { args = { "format", "--dialect=ansi", "-" } },
		["markdown-toc"] = {
			condition = function(_, ctx)
				for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
					if line:find("<!%-%- toc %-%->") then
						return true
					end
				end
			end,
		},
		["markdownlint-cli2"] = {
			condition = function(_, ctx)
				local diag = vim.tbl_filter(function(d)
					return d.source == "markdownlint"
				end, vim.diagnostic.get(ctx.buf))
				return #diag > 0
			end,
		},
	},
})

--- Whether format-on-save is on for `buf` (buffer setting wins over global).
function M.enabled(buf)
	buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
	if vim.b[buf].autoformat ~= nil then
		return vim.b[buf].autoformat
	end
	return vim.g.autoformat
end

--- ESLint "fix all" (if attached), then conform with an LSP fallback.
---@param opts? { buf?: integer, force?: boolean }
function M.format(opts)
	opts = opts or {}
	local buf = opts.buf or vim.api.nvim_get_current_buf()
	if not (opts.force or M.enabled(buf)) then
		return
	end
	if #vim.lsp.get_clients({ bufnr = buf, name = "eslint" }) > 0 then
		vim.lsp.buf.format({ bufnr = buf, name = "eslint", timeout_ms = 3000 })
	end
	require("conform").format({ bufnr = buf })
end

vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("user_format", { clear = true }),
	callback = function(ev)
		M.format({ buf = ev.buf })
	end,
})

vim.keymap.set({ "n", "x" }, "<leader>cF", function()
	require("conform").format({ formatters = { "injected" }, timeout_ms = 3000 })
end, { desc = "Format Injected Langs" })

return M
