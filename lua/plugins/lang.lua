local map = vim.keymap.set
local mason = vim.fn.stdpath("data") .. "/mason"

-- ── Rust (rustaceanvim + crates.nvim) ─────────────────────────────────────────
local codelldb = mason .. "/bin/codelldb"
vim.g.rustaceanvim = {
	server = {
		-- rust-analyzer from Mason, so a fresh machine works without rustup components
		cmd = { mason .. "/bin/rust-analyzer" },
		on_attach = function(_, buf)
			local function bmap(lhs, rhs, desc)
				map("n", lhs, rhs, { buffer = buf, desc = desc })
			end
			bmap("<leader>cR", function()
				vim.cmd.RustLsp("codeAction")
			end, "Code Action")
			bmap("<leader>dr", function()
				vim.cmd.RustLsp("debuggables")
			end, "Rust Debuggables")
			bmap("<leader>rr", "<cmd>RustLsp runnables<cr>", "Rust runnables")
			bmap("<leader>rt", "<cmd>RustLsp testables<cr>", "Rust tests")
			bmap("<leader>re", "<cmd>RustLsp expandMacro<cr>", "Expand Rust macro")
			bmap("<leader>rh", "<cmd>RustLsp hover actions<cr>", "Rust hover actions")
		end,
		default_settings = {
			["rust-analyzer"] = {
				cargo = { allFeatures = true, loadOutDirsFromCheck = true, buildScripts = { enable = true } },
				checkOnSave = true,
				check = { command = "clippy" },
				diagnostics = { enable = true },
				procMacro = { enable = true },
				inlayHints = {
					typeHints = { enable = true },
					parameterHints = { enable = true },
				},
				files = {
					exclude = {
						".direnv", ".git", ".jj", ".github", ".gitlab", "bin", "node_modules", "target", "venv", ".venv",
					},
					watcher = "client",
				},
			},
		},
	},
}
if vim.fn.executable(codelldb) == 1 then
	vim.g.rustaceanvim.dap = {
		adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb, mason .. "/opt/lldb/lib/liblldb.dylib"),
	}
end

require("crates").setup({
	completion = { crates = { enabled = true } },
	lsp = { enabled = true, actions = true, completion = true, hover = true },
})

-- ── C / C++ ───────────────────────────────────────────────────────────────────
require("clangd_extensions").setup({
	inlay_hints = { inline = false },
	ast = {
		role_icons = {
			type = "\u{eb63}",
			declaration = "\u{ea8c}",
			expression = "\u{ea71}",
			specifier = "\u{eb86}",
			statement = "\u{ea86}",
			["template argument"] = "\u{ea92}",
		},
		kind_icons = {
			Compound = "\u{ea8b}",
			Recovery = "\u{ea87}",
			TranslationUnit = "\u{eae9}",
			PackExpansion = "\u{ea7c}",
			TemplateTypeParm = "\u{ea92}",
			TemplateTemplateParm = "\u{ea92}",
			TemplateParamObject = "\u{ea92}",
		},
	},
})

-- ── Python ────────────────────────────────────────────────────────────────────
require("venv-selector").setup({
	options = { notify_user_on_venv_activation = true, override_notify = false },
})
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_python_keys", { clear = true }),
	pattern = "python",
	callback = function(ev)
		map("n", "<leader>cv", "<cmd>VenvSelect<cr>", { buffer = ev.buf, desc = "Select VirtualEnv" })
	end,
})

-- ── SQL (vim-dadbod) ──────────────────────────────────────────────────────────
vim.g.omni_sql_default_compl_type = "syntax"
vim.g.loaded_sql_completion = true
local data = vim.fn.stdpath("data")
vim.g.db_ui_auto_execute_table_helpers = 1
vim.g.db_ui_save_location = data .. "/dadbod_ui"
vim.g.db_ui_show_database_icon = true
vim.g.db_ui_tmp_query_location = data .. "/dadbod_ui/tmp"
vim.g.db_ui_use_nerd_fonts = true
vim.g.db_ui_use_nvim_notify = true
vim.g.db_ui_execute_on_save = false
map("n", "<leader>D", "<cmd>DBUIToggle<CR>", { desc = "Toggle DBUI" })

-- ── Markdown preview in the browser ───────────────────────────────────────────
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_markdown_preview", { clear = true }),
	pattern = "markdown",
	callback = function(ev)
		map("n", "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", { buffer = ev.buf, desc = "Markdown Preview" })
	end,
})
