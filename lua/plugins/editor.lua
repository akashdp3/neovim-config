local map = vim.keymap.set

-- ── flash.nvim: jump anywhere ─────────────────────────────────────────────────
local flash = require("flash")
flash.setup({})
map({ "n", "x", "o" }, "s", flash.jump, { desc = "Flash" })
map({ "n", "x", "o" }, "S", flash.treesitter, { desc = "Flash Treesitter" })
map("o", "r", flash.remote, { desc = "Remote Flash" })
map({ "o", "x" }, "R", flash.treesitter_search, { desc = "Treesitter Search" })
map("c", "<c-s>", flash.toggle, { desc = "Toggle Flash Search" })
map({ "n", "o", "x" }, "<c-space>", function()
	flash.treesitter({ actions = { ["<c-space>"] = "next", ["<BS>"] = "prev" } })
end, { desc = "Treesitter Incremental Selection" })

-- ── grug-far.nvim: search and replace ─────────────────────────────────────────
require("grug-far").setup({ headerMaxWidth = 80 })
map({ "n", "x" }, "<leader>sr", function()
	local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
	require("grug-far").open({
		transient = true,
		prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
	})
end, { desc = "Search and Replace" })

-- ── todo-comments.nvim ────────────────────────────────────────────────────────
require("todo-comments").setup({})
map("n", "]t", function()
	require("todo-comments").jump_next()
end, { desc = "Next Todo Comment" })
map("n", "[t", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous Todo Comment" })
map("n", "<leader>xt", "<cmd>Trouble todo toggle<cr>", { desc = "Todo (Trouble)" })
map("n", "<leader>xT", "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>", { desc = "Todo/Fix/Fixme (Trouble)" })

-- ── persistence.nvim: automatic per-directory sessions ────────────────────────
require("persistence").setup({})
map("n", "<leader>qs", function()
	require("persistence").load()
end, { desc = "Restore Session" })
map("n", "<leader>qS", function()
	require("persistence").select()
end, { desc = "Select Session" })
map("n", "<leader>ql", function()
	require("persistence").load({ last = true })
end, { desc = "Restore Last Session" })
map("n", "<leader>qd", function()
	require("persistence").stop()
end, { desc = "Don't Save Current Session" })

-- ── ts-comments.nvim: better commentstring per treesitter language ────────────
require("ts-comments").setup({})
