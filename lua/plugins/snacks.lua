local ok, snacks = pcall(require, "snacks")
if not ok then
	return
end

snacks.setup({
	-- Complements mini.nvim without replacing mini.notify/statusline/indentscope.
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	input = { enabled = true },
	dashboard = {
		enabled = true,
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
		},
	},
	terminal = {
		enabled = true,
		win = {
			border = "rounded",
		},
	},
	scratch = { enabled = true },
	lazygit = { enabled = true },
	gitbrowse = { enabled = true },
	picker = { enabled = true }, -- needed by Snacks explorer
	explorer = {
		enabled = true,
		replace_netrw = true,
	},

	-- Keep existing tools in charge of these areas.
	notifier = { enabled = false }, -- mini.notify
	indent = { enabled = false }, -- mini.indentscope
	statuscolumn = { enabled = false },
	words = { enabled = false },
})

local snack_api = _G.Snacks or snacks

local map = vim.keymap.set
local opts = { noremap = true, silent = true }
local function o(desc)
	return vim.tbl_extend("force", opts, { desc = desc })
end

local function explorer(opts)
	opts = opts or {}
	if snack_api.explorer then
		return snack_api.explorer(opts)
	end
	if snack_api.picker and snack_api.picker.explorer then
		return snack_api.picker.explorer(opts)
	end
	vim.notify("Snacks explorer is not available", vim.log.levels.ERROR)
end

map("n", "<leader>lg", function()
	snack_api.lazygit()
end, o("Lazygit"))

map("n", "<leader>gb", function()
	snack_api.gitbrowse()
end, o("Git browse"))

map("n", "-", function()
	local cwd = vim.fn.expand("%:p:h")
	explorer({ cwd = cwd ~= "" and cwd or vim.uv.cwd() })
end, o("Open parent directory"))

map("n", "<leader>e", function()
	explorer()
end, o("File explorer"))

map("n", "<leader>E", function()
	explorer({ cwd = vim.uv.cwd() })
end, o("File explorer (cwd)"))

map("n", "<leader>.", function()
	snack_api.scratch()
end, o("Toggle scratch buffer"))

map("n", "<leader>S", function()
	snack_api.scratch.select()
end, o("Select scratch buffer"))

map({ "n", "t" }, "<C-/>", function()
	snack_api.terminal()
end, o("Toggle terminal"))
