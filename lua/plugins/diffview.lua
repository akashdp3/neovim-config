require("diffview").setup({
	enhanced_diff_hl = true,
	view = {
		default = { layout = "diff2_horizontal" },
		merge_tool = { layout = "diff3_horizontal" },
		file_history = { layout = "diff2_horizontal" },
	},
	file_panel = {
		listing_style = "tree",
		win_config = { position = "left", width = 35 },
	},
})

local map = vim.keymap.set
map("n", "<leader>gv", "<cmd>DiffviewOpen<CR>", { desc = "Diffview open" })
map("n", "<leader>gV", "<cmd>DiffviewFileHistory %<CR>", { desc = "Diffview current file history" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<CR>", { desc = "Diffview git history" })
map("n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "Diffview close" })
