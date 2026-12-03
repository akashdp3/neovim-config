local telescope = require("telescope")

telescope.setup({
	defaults = {
		layout_strategy = "horizontal",
		borderchars = {
			prompt = { "─", "│", "─", "│", "╭", "╮", "┤", "├" },
			results = { "─", "│", "─", "│", "├", "┤", "╯", "╰" },
			preview = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
		},
		dynamic_preview_title = true,
		path_display = { "filename_first" },
		sorting_strategy = "ascending",
		winblend = 0,
		layout_config = {
			prompt_position = "top",
			horizontal = { width = 0.72, height = 0.64, preview_width = 0.52 },
			vertical = { width = 0.72, height = 0.7 },
		},
		results_title = false,
		prompt_title = false,
		preview_title = false,
		selection_caret = "  ",
		entry_prefix = "  ",
		multi_icon = "󰄬 ",
	},
	extensions = {
		file_browser = { hijack_netrw = false, grouped = true, previewer = true, initial_mode = "normal" },
	},
})
telescope.load_extension("file_browser")

local builtin = require("telescope.builtin")

local function open_file_browser()
	local path = vim.fn.expand("%:p:h")
	if vim.fn.isdirectory(path) == 0 then
		path = vim.uv.cwd()
	end
	telescope.extensions.file_browser.file_browser({
		path = path,
		select_buffer = true,
		respect_gitignore = true,
		hidden = true,
		grouped = true,
		initial_mode = "normal",
	})
end

local map = vim.keymap.set
map("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
map("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
map("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
map("n", "<leader>fd", open_file_browser, { desc = "File browser" })
map("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
map("n", "<leader>fo", builtin.oldfiles, { desc = "Recent files" })
map("n", "<leader>fw", builtin.grep_string, { desc = "Find word under cursor" })
map("n", "<leader>fR", builtin.resume, { desc = "Resume picker" })
map("n", "<leader>fr", builtin.lsp_references, { desc = "References" })
map("n", "<leader>fO", builtin.lsp_document_symbols, { desc = "Document symbols" })
map("n", "<leader>fS", builtin.lsp_workspace_symbols, { desc = "Workspace symbols" })
map("n", "<leader>fx", builtin.diagnostics, { desc = "Diagnostics" })
