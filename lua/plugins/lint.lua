local ok, lint = pcall(require, "lint")
if not ok then
	return
end

lint.linters_by_ft = {
	javascript = { "eslint_d" },
	javascriptreact = { "eslint_d" },
	typescript = { "eslint_d" },
	typescriptreact = { "eslint_d" },
	-- markdown = { "markdownlint" },
	-- mdx = { "markdownlint" },
	sh = { "shellcheck" },
	bash = { "shellcheck" },
	zsh = { "shellcheck" },
	go = { "golangcilint" },
}

local missing_linters = {}

local function linter_is_available(name)
	local linter = lint.linters[name]
	if not linter then
		return false
	end

	local cmd = linter.cmd
	if type(cmd) == "function" then
		return true
	end

	if type(cmd) == "string" and vim.fn.executable(cmd) == 1 then
		return true
	end

	if not missing_linters[name] then
		missing_linters[name] = true
		vim.notify(
			string.format("Skipping %s: executable not found", name),
			vim.log.levels.WARN,
			{ title = "nvim-lint" }
		)
	end
	return false
end

local function try_lint()
	if vim.b.disable_lint or vim.g.disable_lint then
		return
	end

	local linters = lint.linters_by_ft[vim.bo.filetype]
	if not linters then
		return
	end

	local available = vim.tbl_filter(linter_is_available, linters)
	if #available == 0 then
		return
	end

	lint.try_lint(available)
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
	callback = try_lint,
})

vim.api.nvim_create_user_command("Lint", function()
	lint.try_lint()
end, { desc = "Lint current buffer" })

vim.api.nvim_create_user_command("LintToggle", function()
	vim.b.disable_lint = not vim.b.disable_lint
	vim.notify(vim.b.disable_lint and "Lint disabled for buffer" or "Lint enabled for buffer", vim.log.levels.INFO)
end, { desc = "Toggle linting for current buffer" })

vim.api.nvim_create_user_command("LintToggleGlobal", function()
	vim.g.disable_lint = not vim.g.disable_lint
	vim.notify(vim.g.disable_lint and "Lint disabled globally" or "Lint enabled globally", vim.log.levels.INFO)
end, { desc = "Toggle linting globally" })
