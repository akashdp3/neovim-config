require("trouble").setup({
	modes = {
		lsp = { win = { position = "right" } },
	},
})

local map = vim.keymap.set
map("n", "<leader>cs", "<cmd>Trouble symbols toggle<cr>", { desc = "Symbols (Trouble)" })
map("n", "<leader>cS", "<cmd>Trouble lsp toggle<cr>", { desc = "LSP references/definitions/... (Trouble)" })
map("n", "<leader>xr", "<cmd>Trouble lsp_references toggle<cr>", { desc = "References (Trouble)" })
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble, no focus)" })
