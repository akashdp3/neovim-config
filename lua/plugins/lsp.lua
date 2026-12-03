local util = require("config.util")
local icons = util.icons.diagnostics
local M = {}

-- ── Diagnostics ───────────────────────────────────────────────────────────────

M.virtual_text = { spacing = 4, source = "if_many", prefix = "●" }

local sev = vim.diagnostic.severity
local sign_text = {
	[sev.ERROR] = icons.Error,
	[sev.WARN] = icons.Warn,
	[sev.HINT] = icons.Hint,
	[sev.INFO] = icons.Info,
}

vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	virtual_text = M.virtual_text,
	severity_sort = true,
	signs = { text = sign_text },
	float = {
		focusable = true,
		style = "minimal",
		source = true,
		max_width = 100,
		max_height = 30,
		header = " Diagnostics",
		prefix = function(diagnostic)
			local name = ({ "Error", "Warn", "Info", "Hint" })[diagnostic.severity]
			return sign_text[diagnostic.severity] or "● ", "DiagnosticSign" .. name
		end,
		suffix = function(diagnostic)
			return diagnostic.code and string.format(" [%s]", diagnostic.code) or "", "Comment"
		end,
	},
})

-- ── Servers ───────────────────────────────────────────────────────────────────

local mason_path = vim.fn.stdpath("data") .. "/mason"

-- Workspace TypeScript for mdx/astro, falling back to a Mason-bundled copy.
local function typescript_sdk(root_dir)
	local candidates = {}
	local node_modules = vim.fs.find("node_modules", { path = root_dir or vim.uv.cwd(), upward = true })[1]
	if node_modules then
		candidates[#candidates + 1] = vim.fs.joinpath(node_modules, "typescript", "lib")
	end
	candidates[#candidates + 1] = mason_path .. "/packages/vtsls/node_modules/@vtsls/language-server/node_modules/typescript/lib"
	candidates[#candidates + 1] = mason_path .. "/packages/astro-language-server/node_modules/typescript/lib"
	for _, tsdk in ipairs(candidates) do
		if vim.uv.fs_stat(vim.fs.joinpath(tsdk, "typescript.js")) then
			return tsdk
		end
	end
end

local function add_typescript_sdk(_, config)
	config.init_options = config.init_options or {}
	config.init_options.typescript = config.init_options.typescript or {}
	if not config.init_options.typescript.tsdk or config.init_options.typescript.tsdk == "" then
		config.init_options.typescript.tsdk = typescript_sdk(config.root_dir)
	end
end

local vtsls_ts_settings = {
	updateImportsOnFileMove = { enabled = "always" },
	suggest = { completeFunctionCalls = true },
	inlayHints = {
		enumMemberValues = { enabled = true },
		functionLikeReturnTypes = { enabled = true },
		parameterNames = { enabled = "literals" },
		parameterTypes = { enabled = true },
		propertyDeclarationTypes = { enabled = true },
		variableTypes = { enabled = true },
	},
}

local servers = {
	lua_ls = {
		settings = {
			Lua = {
				workspace = { checkThirdParty = false },
				codeLens = { enable = true },
				completion = { callSnippet = "Replace" },
				doc = { privateName = { "^_" } },
				hint = {
					enable = true,
					setType = false,
					paramType = true,
					paramName = "Disable",
					semicolon = "Disable",
					arrayIndex = "Disable",
				},
			},
		},
	},
	vtsls = {
		filetypes = {
			"javascript",
			"javascriptreact",
			"javascript.jsx",
			"typescript",
			"typescriptreact",
			"typescript.tsx",
			"vue",
		},
		settings = {
			complete_function_calls = true,
			vtsls = {
				enableMoveToFileCodeAction = true,
				autoUseWorkspaceTsdk = true,
				experimental = {
					maxInlayHintLength = vim.NIL, -- no truncation
					completion = { enableServerSideFuzzyMatch = true },
				},
				tsserver = {
					globalPlugins = {
						{
							name = "@vue/typescript-plugin",
							location = mason_path .. "/packages/vue-language-server/node_modules/@vue/language-server",
							languages = { "vue" },
							configNamespace = "typescript",
							enableForWorkspaceTypeScriptVersions = true,
						},
					},
				},
			},
			typescript = vtsls_ts_settings,
			javascript = vim.deepcopy(vtsls_ts_settings),
		},
	},
	vue_ls = {},
	eslint = {
		settings = {
			workingDirectories = { mode = "auto" },
			format = true, -- used by format-on-save (fix all), see conform.lua
		},
	},
	tailwindcss = {
		filetypes = vim.tbl_filter(function(ft)
			return ft ~= "markdown"
		end, vim.lsp.config.tailwindcss and vim.lsp.config.tailwindcss.filetypes or {}),
		settings = {
			tailwindCSS = {
				includeLanguages = { elixir = "html-eex", eelixir = "html-eex", heex = "html-eex" },
			},
		},
	},
	jsonls = {
		before_init = function(_, config)
			config.settings.json.schemas = config.settings.json.schemas or {}
			vim.list_extend(config.settings.json.schemas, require("schemastore").json.schemas())
		end,
		settings = {
			json = { format = { enable = true }, validate = { enable = true } },
		},
	},
	yamlls = {
		capabilities = {
			textDocument = { foldingRange = { dynamicRegistration = false, lineFoldingOnly = true } },
		},
		before_init = function(_, config)
			config.settings.yaml.schemas =
				vim.tbl_deep_extend("force", config.settings.yaml.schemas or {}, require("schemastore").yaml.schemas())
		end,
		settings = {
			redhat = { telemetry = { enabled = false } },
			yaml = {
				keyOrdering = false,
				format = { enable = true },
				validate = true,
				schemaStore = { enable = false, url = "" },
			},
		},
	},
	cssls = {},
	html = {},
	mdx_analyzer = {
		capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = false } } },
		init_options = { typescript = {} },
		before_init = add_typescript_sdk,
	},
	astro = {
		init_options = { typescript = {} },
		before_init = add_typescript_sdk,
	},
	taplo = {},
	marksman = {},
	dockerls = {},
	docker_compose_language_service = {},
	gopls = {
		init_options = { semanticTokens = true },
		settings = {
			gopls = {
				gofumpt = true,
				codelenses = {
					gc_details = false,
					generate = true,
					regenerate_cgo = true,
					run_govulncheck = true,
					test = true,
					tidy = true,
					upgrade_dependency = true,
					vendor = true,
				},
				hints = {
					assignVariableTypes = true,
					compositeLiteralFields = true,
					compositeLiteralTypes = true,
					constantValues = true,
					functionTypeParameters = true,
					parameterNames = true,
					rangeVariableTypes = true,
				},
				analyses = { nilness = true, unusedparams = true, unusedwrite = true, useany = true },
				usePlaceholders = true,
				completeUnimported = true,
				staticcheck = true,
				directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
			},
		},
	},
	pyright = {},
	ruff = {
		cmd_env = { RUFF_TRACE = "messages" },
		init_options = { settings = { logLevel = "error" } },
	},
	clangd = {
		root_markers = {
			"compile_commands.json",
			"compile_flags.txt",
			"configure.ac",
			"Makefile",
			"configure.in",
			"config.h.in",
			"meson.build",
			"meson_options.txt",
			"build.ninja",
			".git",
		},
		capabilities = { offsetEncoding = { "utf-16" } },
		cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--header-insertion=iwyu",
			"--completion-style=detailed",
			"--function-arg-placeholders",
			"--fallback-style=llvm",
		},
		init_options = { usePlaceholders = true, completeUnimported = true, clangdFileStatus = true },
	},
	-- Rust is handled by rustaceanvim (plugins/lang.lua), not rust_analyzer here.
}

-- Extra tools Mason keeps installed (formatters, linters, debuggers)
local tools = {
	"stylua",
	"shfmt",
	"shellcheck",
	"prettier",
	"goimports",
	"gofumpt",
	"golangci-lint",
	"hadolint",
	"markdownlint-cli2",
	"markdown-toc",
	"sqlfluff",
	"codelldb",
	"rust-analyzer",
}

-- ── Mason ─────────────────────────────────────────────────────────────────────

require("mason").setup()
require("mason-lspconfig").setup({
	ensure_installed = vim.tbl_keys(servers),
	automatic_enable = false,
})

local registry = require("mason-registry")
registry:on("package:install:success", function()
	-- Start servers that just finished installing in already-open buffers
	vim.defer_fn(function()
		pcall(vim.api.nvim_exec_autocmds, "FileType", { group = "nvim.lsp.enable", buffer = vim.api.nvim_get_current_buf() })
	end, 100)
end)
registry.refresh(function()
	for _, name in ipairs(tools) do
		local ok, pkg = pcall(registry.get_package, name)
		if ok and not pkg:is_installed() then
			pkg:install()
		end
	end
end)
vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })

-- ── Configure + enable ────────────────────────────────────────────────────────

vim.lsp.config("*", {
	capabilities = {
		workspace = { fileOperations = { didRename = true, willRename = true } },
	},
})
for name, config in pairs(servers) do
	vim.lsp.config(name, config)
end
vim.lsp.enable(vim.tbl_keys(servers))

local on = Snacks.util.lsp.on

-- Inlay hints everywhere except vue
on({ method = "textDocument/inlayHint" }, function(buf)
	if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "vue" then
		vim.lsp.inlay_hint.enable(true, { bufnr = buf })
	end
end)

-- LSP folding where supported
on({ method = "textDocument/foldingRange" }, function(buf)
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		vim.wo[win].foldmethod = "expr"
		vim.wo[win].foldexpr = "v:lua.vim.lsp.foldexpr()"
	end
end)

-- ruff only lints and fixes; pyright owns hover / definition
on({ name = "ruff" }, function(_, client)
	client.server_capabilities.hoverProvider = false
	client.server_capabilities.definitionProvider = false
end)

-- gopls doesn't advertise semantic tokens even when enabled
on({ name = "gopls" }, function(_, client)
	if not client.server_capabilities.semanticTokensProvider then
		local semantic = client.config.capabilities.textDocument.semanticTokens
		client.server_capabilities.semanticTokensProvider = {
			full = true,
			legend = { tokenTypes = semantic.tokenTypes, tokenModifiers = semantic.tokenModifiers },
			range = true,
		}
	end
end)

-- vtsls "Move to file" refactoring: prompt for the destination
on({ name = "vtsls" }, function(_, client)
	client.commands["_typescript.moveToFileRefactoring"] = function(command)
		local action, uri, range = unpack(command.arguments)
		local function move(newf)
			client:request("workspace/executeCommand", {
				command = command.command,
				arguments = { action, uri, range, newf },
			})
		end
		local fname = vim.uri_to_fname(uri)
		client:request("workspace/executeCommand", {
			command = "typescript.tsserverRequest",
			arguments = {
				"getMoveToRefactoringFileSuggestions",
				{
					file = fname,
					startLine = range.start.line + 1,
					startOffset = range.start.character + 1,
					endLine = range["end"].line + 1,
					endOffset = range["end"].character + 1,
				},
			},
		}, function(_, result)
			local files = result.body.files
			table.insert(files, 1, "Enter new path...")
			vim.ui.select(files, {
				prompt = "Select move destination:",
				format_item = function(f)
					return vim.fn.fnamemodify(f, ":~:.")
				end,
			}, function(f)
				if f and f:find("^Enter new path") then
					vim.ui.input({
						prompt = "Enter move destination:",
						default = vim.fn.fnamemodify(fname, ":h") .. "/",
						completion = "file",
					}, function(newf)
						return newf and move(newf)
					end)
				elseif f then
					move(f)
				end
			end)
		end)
	end
end)

-- ── Keymaps (buffer-local, only when the server supports the method) ─────────

local function key(mode, lhs, rhs, desc, filter)
	Snacks.keymap.set(mode, lhs, rhs, { desc = desc, lsp = filter or {} })
end
local function has(method)
	return { method = method:find("/") and method or ("textDocument/" .. method) }
end
local P = function(name, opts)
	return function()
		Snacks.picker[name](opts)
	end
end

key("n", "<leader>cl", P("lsp_config"), "Lsp Info")
key("n", "gd", P("lsp_definitions"), "Goto Definition", has("definition"))
key("n", "gr", P("lsp_references"), "References")
key("n", "gI", P("lsp_implementations"), "Goto Implementation")
key("n", "gi", vim.lsp.buf.implementation, "Goto Implementation (quickfix)")
key("n", "gy", P("lsp_type_definitions"), "Goto T[y]pe Definition")
key("n", "go", vim.lsp.buf.type_definition, "Goto Type Definition (quickfix)")
key("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
key("n", "K", function()
	return vim.lsp.buf.hover()
end, "Hover")
key("n", "gK", function()
	return vim.lsp.buf.signature_help()
end, "Signature Help", has("signatureHelp"))
key("i", "<c-k>", function()
	return vim.lsp.buf.signature_help()
end, "Signature Help", has("signatureHelp"))
key({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action", has("codeAction"))
key({ "n", "x" }, "<F4>", vim.lsp.buf.code_action, "Code Action", has("codeAction"))
key({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens", has("codeLens"))
key("n", "<leader>cC", function()
	vim.lsp.codelens.enable(true, { bufnr = 0 })
end, "Refresh & Display Codelens", has("codeLens"))
key("n", "<leader>cL", function()
	vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, "Toggle Codelens", has("codeLens"))
key("n", "<leader>cR", function()
	Snacks.rename.rename_file()
end, "Rename File", has("workspace/willRenameFiles"))
key("n", "<leader>cr", vim.lsp.buf.rename, "Rename", has("rename"))
key("n", "<F2>", vim.lsp.buf.rename, "Rename", has("rename"))
key({ "n", "x" }, "<F3>", function()
	require("plugins.conform").format({ force = true })
end, "Format")
key("n", "<leader>cA", util.action("source"), "Source Action", has("codeAction"))
key("n", "<leader>co", util.action("source.organizeImports"), "Organize Imports", has("codeAction"))
key("n", "<leader>ih", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, "Toggle Inlay Hints", has("inlayHint"))
key("n", "]]", function()
	Snacks.words.jump(vim.v.count1)
end, "Next Reference", has("documentHighlight"))
key("n", "[[", function()
	Snacks.words.jump(-vim.v.count1)
end, "Prev Reference", has("documentHighlight"))
key("n", "<a-n>", function()
	Snacks.words.jump(vim.v.count1, true)
end, "Next Reference", has("documentHighlight"))
key("n", "<a-p>", function()
	Snacks.words.jump(-vim.v.count1, true)
end, "Prev Reference", has("documentHighlight"))
key("n", "<leader>ss", P("lsp_symbols"), "LSP Symbols", has("documentSymbol"))
key("n", "<leader>sS", P("lsp_workspace_symbols"), "LSP Workspace Symbols", has("workspace/symbol"))
key("n", "gai", P("lsp_incoming_calls"), "C[a]lls Incoming", has("callHierarchy/incomingCalls"))
key("n", "gao", P("lsp_outgoing_calls"), "C[a]lls Outgoing", has("callHierarchy/outgoingCalls"))

-- TypeScript (vtsls)
local vtsls = { name = "vtsls" }
key("n", "gD", function()
	local params = vim.lsp.util.make_position_params(0, "utf-16")
	util.execute({
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
		open = true,
	})
end, "Goto Source Definition", vtsls)
key("n", "gR", function()
	util.execute({ command = "typescript.findAllFileReferences", arguments = { vim.uri_from_bufnr(0) }, open = true })
end, "File References", vtsls)
key("n", "<leader>cM", util.action("source.addMissingImports.ts"), "Add missing imports", vtsls)
key("n", "<leader>cD", util.action("source.fixAll.ts"), "Fix all diagnostics", vtsls)
key("n", "<leader>cV", function()
	util.execute({ title = "Select TypeScript Version", filter = "vtsls", command = "typescript.selectTypeScriptVersion" })
end, "Select TS workspace version", vtsls)

-- C / C++
key("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch Source/Header (C/C++)", { name = "clangd" })

return M
