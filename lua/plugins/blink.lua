require("lazydev").setup({
	library = {
		{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		{ path = "snacks.nvim", words = { "Snacks" } },
		{ path = "nvim-lspconfig", words = { "lspconfig.settings" } },
	},
})

require("blink.cmp").setup({
	keymap = {
		preset = "enter",
		["<C-y>"] = { "select_and_accept" },
		["<Tab>"] = { "snippet_forward", "fallback" },
	},
	appearance = {
		nerd_font_variant = "mono",
		kind_icons = require("config.util").icons.kinds,
	},
	completion = {
		accept = { auto_brackets = { enabled = true } },
		menu = { draw = { treesitter = { "lsp" } } },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
		ghost_text = { enabled = true },
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
		per_filetype = {
			lua = { inherit_defaults = true, "lazydev" },
			sql = { inherit_defaults = true, "dadbod" },
			mysql = { inherit_defaults = true, "dadbod" },
			plsql = { inherit_defaults = true, "dadbod" },
		},
		providers = {
			lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
			dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
		},
	},
	cmdline = {
		enabled = true,
		keymap = { preset = "cmdline", ["<Right>"] = false, ["<Left>"] = false },
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = true },
		},
	},
})
