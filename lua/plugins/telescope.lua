local ok, telescope = pcall(require, "telescope")

if not ok then
	return
end

telescope.setup({
	defaults = {
		border = true,
		borderchars = {
			prompt = { "─", "│", "─", "│", "╭", "╮", "┤", "├" },
			results = { "─", "│", "─", "│", "├", "┤", "╯", "╰" },
			preview = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
		},
		dynamic_preview_title = true,
		path_display = { "filename_first" },
		sorting_strategy = "ascending",
		layout_config = {
			horizontal = {
				prompt_position = "top",
				width = 0.72,
				height = 0.64,
				preview_width = 0.52,
			},
			vertical = {
				prompt_position = "top",
				width = 0.72,
				height = 0.7,
			},
		},
		results_title = false,
		prompt_title = false,
		preview_title = false,
		selection_caret = "  ",
		entry_prefix = "  ",
		multi_icon = "󰄬 ",
	},
	extensions = {
		file_browser = {
			hijack_netrw = false,
			grouped = true,
			previewer = true,
			initial_mode = "normal",
		},
	},
})

pcall(telescope.load_extension, "file_browser")

local builtin = require("telescope.builtin")
local extensions = telescope.extensions

local function open_file_browser()
	local path = vim.fn.expand("%:p:h")

	if path == "" then
		path = vim.uv.cwd()
	end

	extensions.file_browser.file_browser({
		path = path,
		select_buffer = true,
		respect_gitignore = false,
		hidden = true,
		grouped = true,
		previewer = true,
		initial_mode = "normal",
	})
end

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fd", open_file_browser, { desc = "File browser" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = "Recent files" })
vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = "Find word under cursor" })
vim.keymap.set("n", "<leader>fR", builtin.resume, { desc = "Resume picker" })
vim.keymap.set("n", "<leader>fr", builtin.lsp_references, { desc = "References" })
vim.keymap.set("n", "<leader>fO", builtin.lsp_document_symbols, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>fS", builtin.lsp_workspace_symbols, { desc = "Workspace symbols" })
vim.keymap.set("n", "<leader>fx", builtin.diagnostics, { desc = "Diagnostics" })
