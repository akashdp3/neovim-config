local lint = require("lint")

-- JS/TS linting comes from the eslint language server (plugins/lsp.lua).
local sql = { "sqlfluff" }
lint.linters_by_ft = {
	fish = { "fish" },
	sh = { "shellcheck" },
	bash = { "shellcheck" },
	zsh = { "shellcheck" },
	go = { "golangcilint" },
	dockerfile = { "hadolint" },
	markdown = { "markdownlint-cli2" },
	sql = sql,
	mysql = sql,
	plsql = sql,
}

local warned = {}
local function available(name)
	local linter = lint.linters[name]
	if type(linter) == "function" then
		linter = linter()
	end
	if not linter then
		return false
	end
	local cmd = linter.cmd
	if type(cmd) == "function" or (type(cmd) == "string" and vim.fn.executable(cmd) == 1) then
		return true
	end
	if not warned[name] then
		warned[name] = true
		vim.notify(("Skipping %s: executable not found"):format(name), vim.log.levels.WARN, { title = "nvim-lint" })
	end
	return false
end

local function try_lint()
	if vim.b.disable_lint or vim.g.disable_lint then
		return
	end
	local names = vim.tbl_filter(available, lint._resolve_linter_by_ft(vim.bo.filetype))
	if #names > 0 then
		lint.try_lint(names)
	end
end

local timer = assert(vim.uv.new_timer())
vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
	callback = function()
		-- debounce
		timer:start(100, 0, vim.schedule_wrap(try_lint))
	end,
})

vim.api.nvim_create_user_command("Lint", try_lint, { desc = "Lint current buffer" })

vim.api.nvim_create_user_command("LintToggle", function()
	vim.b.disable_lint = not vim.b.disable_lint
	vim.notify(vim.b.disable_lint and "Lint disabled for buffer" or "Lint enabled for buffer", vim.log.levels.INFO)
end, { desc = "Toggle linting for current buffer" })

vim.api.nvim_create_user_command("LintToggleGlobal", function()
	vim.g.disable_lint = not vim.g.disable_lint
	vim.notify(vim.g.disable_lint and "Lint disabled globally" or "Lint enabled globally", vim.log.levels.INFO)
end, { desc = "Toggle linting globally" })
