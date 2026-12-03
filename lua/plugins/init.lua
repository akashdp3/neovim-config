local function gh(repo)
	return "https://github.com/" .. repo
end

-- Build steps, run after a plugin is installed or updated.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("user_pack_build", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end
		if name == "nvim-treesitter" then
			vim.schedule(function()
				pcall(vim.cmd, "TSUpdate")
			end)
		elseif name == "markdown-preview.nvim" then
			vim.schedule(function()
				vim.cmd.packadd("markdown-preview.nvim")
				vim.fn["mkdp#util#install"]()
			end)
		end
	end,
})

vim.pack.add({
	-- Colorschemes (switch with :Theme)
	{ src = gh("rose-pine/neovim"), name = "rose-pine" },
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	{ src = gh("folke/tokyonight.nvim") },
	{ src = gh("ellisonleao/gruvbox.nvim") },
	{ src = gh("rebelot/kanagawa.nvim") },
	{ src = gh("EdenEast/nightfox.nvim") },
	{ src = gh("neanias/everforest-nvim") },
	{ src = gh("Mofiqul/dracula.nvim") },
	{ src = gh("navarasu/onedark.nvim") },
	{ src = gh("gbprod/nord.nvim") },
	{ src = gh("projekt0n/github-nvim-theme"), name = "github-theme" },

	-- Libraries
	{ src = gh("nvim-lua/plenary.nvim") },
	{ src = gh("MunifTanjim/nui.nvim") },
	{ src = gh("nvim-neotest/nvim-nio") },

	-- UI
	{ src = gh("folke/snacks.nvim") },
	{ src = gh("nvim-mini/mini.nvim") },
	{ src = gh("folke/which-key.nvim") },
	{ src = gh("nvim-lualine/lualine.nvim") },
	{ src = gh("folke/noice.nvim") },

	-- Editor
	{ src = gh("folke/flash.nvim") },
	{ src = gh("MagicDuck/grug-far.nvim") },
	{ src = gh("folke/trouble.nvim") },
	{ src = gh("folke/todo-comments.nvim") },
	{ src = gh("folke/persistence.nvim") },
	{ src = gh("folke/ts-comments.nvim") },
	{ src = gh("nvim-telescope/telescope.nvim") },
	{ src = gh("nvim-telescope/telescope-file-browser.nvim") },

	-- Git
	{ src = gh("lewis6991/gitsigns.nvim") },
	{ src = gh("sindrets/diffview.nvim") },

	-- Treesitter
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	{ src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
	{ src = gh("windwp/nvim-ts-autotag") },

	-- LSP / completion / formatting / linting
	{ src = gh("mason-org/mason.nvim") },
	{ src = gh("mason-org/mason-lspconfig.nvim") },
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("b0o/SchemaStore.nvim") },
	{ src = gh("folke/lazydev.nvim") },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	{ src = gh("rafamadriz/friendly-snippets") },
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("mfussenegger/nvim-lint") },

	-- Languages
	{ src = gh("mrcjkb/rustaceanvim") },
	{ src = gh("Saecki/crates.nvim") },
	{ src = gh("p00f/clangd_extensions.nvim") },
	{ src = gh("linux-cultist/venv-selector.nvim") },
	{ src = gh("tpope/vim-dadbod") },
	{ src = gh("kristijanhusak/vim-dadbod-completion") },
	{ src = gh("kristijanhusak/vim-dadbod-ui") },
	{ src = gh("iamcco/markdown-preview.nvim") },
	{ src = gh("MeanderingProgrammer/render-markdown.nvim") },
	{ src = gh("epwalsh/obsidian.nvim") },

	-- Debugging
	{ src = gh("mfussenegger/nvim-dap") },
	{ src = gh("rcarriga/nvim-dap-ui") },
	{ src = gh("theHamsta/nvim-dap-virtual-text") },
	{ src = gh("jay-babu/mason-nvim-dap.nvim") },
}, { confirm = false })

-- Order matters: snacks first (notifier, toggles, picker used by others), then
-- the colorscheme, then everything else.
require("plugins.snacks")
require("plugins.colorscheme")
require("plugins.ui")
require("plugins.which-key")
require("plugins.mini")
require("plugins.editor")
require("plugins.telescope")
require("plugins.trouble")
require("plugins.gitsigns")
require("plugins.diffview")
require("plugins.treesitter")
require("plugins.lsp")
require("plugins.blink")
require("plugins.conform")
require("plugins.lint")
require("plugins.lang")
require("plugins.markdown")
require("plugins.obsidian")
require("plugins.dap")
require("plugins.winbar")
