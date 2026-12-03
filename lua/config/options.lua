local opt = vim.opt

-- Format on save (conform.nvim + LSP). Toggle: <leader>uf / :FormatToggle (buffer),
-- :FormatToggleGlobal (everywhere).
vim.g.autoformat = true
vim.g.snacks_animate = true
vim.g.markdown_recommended_style = 0

opt.autowrite = true
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.completeopt = "menu,menuone,noselect"
opt.conceallevel = 2
opt.confirm = true
opt.cursorline = true
opt.expandtab = true
opt.fillchars = {
	foldopen = "\u{f47c}",
	foldclose = "\u{f460}",
	fold = " ",
	foldsep = " ",
	diff = "╱",
	eob = " ",
}
opt.foldlevel = 99
opt.foldmethod = "indent"
opt.foldtext = ""
opt.formatexpr = "v:lua.require'conform'.formatexpr()"
opt.formatoptions = "jcroqlnt"
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"
opt.ignorecase = true
opt.inccommand = "nosplit"
opt.jumpoptions = "view"
opt.laststatus = 3
opt.linebreak = true
opt.list = true
opt.mouse = "a"
opt.number = true
opt.pumblend = 10
opt.pumheight = 10
opt.relativenumber = true
opt.ruler = false
opt.scrolloff = 4
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
opt.shiftround = true
opt.shiftwidth = 2
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.showmode = false
opt.showtabline = 0 -- never show the tabline
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smartcase = true
opt.smartindent = true
opt.smoothscroll = true
opt.spelllang = { "en" }
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.tabstop = 2
opt.termguicolors = true
opt.timeoutlen = 300
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.virtualedit = "block"
opt.wildmode = "longest:full,full"
opt.winminwidth = 5
opt.wrap = false

-- Rounded border for every floating window (hover, diagnostics, etc.)
opt.winborder = "rounded"
-- Better gf on paths like @scope/pkg
opt.isfname:append("@-@")
-- Inline char-level diff highlighting
opt.diffopt:append("inline:char")
-- Allow trusted project-local .nvim.lua / .nvimrc
opt.exrc = true

-- Cursor shapes per mode (highlight groups set in autocmds.lua)
opt.guicursor = table.concat({
	"n-sm:block-CursorNormal",
	"v-ve-o:block-CursorVisual",
	"i-ci:ver70-CursorInsert",
	"r-cr:hor20-CursorReplace",
	"c:block-CursorCommand",
	"t:block-blinkon500-blinkoff500-CursorTerm",
}, ",")

if vim.g.neovide then
	vim.g.neovide_scale_factor = 1.25
	vim.g.neovide_transparency = 0.9
end

vim.filetype.add({ extension = { mdx = "mdx" } })

-- Disable unused built-in plugins
for _, name in ipairs({ "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" }) do
	vim.g["loaded_" .. name] = 1
end
