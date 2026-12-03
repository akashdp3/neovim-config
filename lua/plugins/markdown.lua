local render_markdown = require("render-markdown")

render_markdown.setup({
	file_types = { "markdown", "mdx", "norg", "rmd", "org", "codecompanion" },
	code = { sign = false, width = "block", right_pad = 1 },
	heading = { sign = false, icons = {} },
	checkbox = { enabled = false },
})

Snacks.toggle({
	name = "Render Markdown",
	get = render_markdown.get,
	set = render_markdown.set,
}):map("<leader>um")
vim.keymap.set("n", "<leader>tm", "<cmd>RenderMarkdown toggle<CR>", { desc = "Toggle rendered markdown" })
