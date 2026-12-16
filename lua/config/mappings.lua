-- Loaded after all plugins (see init.lua). The first half holds the general
-- defaults carried over from LazyVim; the second half holds personal keymaps,
-- which override the defaults where they overlap.
local map = vim.keymap.set
local util = require("config.util")
local tmux = require("config.tmux")
local s = { noremap = true, silent = true }
local function o(desc, extra)
	return vim.tbl_extend("force", s, { desc = desc }, extra or {})
end

-- ════════════════════════════════════════════════════════════════════════════
-- Defaults (formerly LazyVim)
-- ════════════════════════════════════════════════════════════════════════════

-- Better up/down on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Move lines in insert / visual mode
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bi", function()
	Snacks.bufdelete.invisible()
end, { desc = "Delete Invisible Buffers" })

-- Clear search and stop snippet on escape
map({ "i", "n", "s" }, "<esc>", function()
	vim.cmd("noh")
	if vim.snippet then
		vim.snippet.stop()
	end
	return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })
map("n", "<leader>ur", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", { desc = "Redraw / Clear hlsearch / Diff Update" })

-- Consistent n/N direction in visual / operator-pending mode
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- Undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })

-- Stay in visual mode while indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>xq", function()
	local ok, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
	if not ok and err then
		vim.notify(err, vim.log.levels.ERROR)
	end
end, { desc = "Quickfix List (toggle)" })

map({ "n", "x" }, "<leader>cf", function()
	require("plugins.conform").format({ force = true })
end, { desc = "Format" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

-- Toggles
Snacks.toggle({
	name = "Auto Format (Buffer)",
	get = function()
		return require("plugins.conform").enabled()
	end,
	set = function(state)
		vim.b.autoformat = state
	end,
}):map("<leader>uf")
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle
	.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" })
	:map("<leader>uc")
Snacks.toggle.option("showtabline", { off = 0, on = 2, name = "Tabline" }):map("<leader>uA")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
Snacks.toggle.dim():map("<leader>uD")
Snacks.toggle.animate():map("<leader>ua")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.scroll():map("<leader>uS")
Snacks.toggle.profiler():map("<leader>uPp")
Snacks.toggle.profiler_highlights():map("<leader>uPh")
map("n", "<leader>uPs", function()
	Snacks.profiler.scratch()
end, { desc = "Profiler Scratch Buffer" })
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.zoom():map("<leader>uZ")
Snacks.toggle.zen():map("<leader>uz")

-- Git
map("n", "<leader>gg", function()
	Snacks.lazygit({ cwd = util.git_root() })
end, { desc = "Lazygit (Root Dir)" })
map("n", "<leader>gG", function()
	Snacks.lazygit()
end, { desc = "Lazygit (cwd)" })
map("n", "<leader>gL", function()
	Snacks.picker.git_log()
end, { desc = "Git Log (cwd)" })
map("n", "<leader>gb", function()
	Snacks.picker.git_log_line()
end, { desc = "Git Blame Line" })
map("n", "<leader>gf", function()
	Snacks.picker.git_log_file()
end, { desc = "Git Current File History" })
map("n", "<leader>gl", function()
	Snacks.picker.git_log({ cwd = util.git_root() })
end, { desc = "Git Log" })
map({ "n", "x" }, "<leader>gB", function()
	Snacks.gitbrowse()
end, { desc = "Git Browse (open)" })
map({ "n", "x" }, "<leader>gY", function()
	Snacks.gitbrowse({
		open = function(url)
			vim.fn.setreg("+", url)
		end,
		notify = false,
	})
end, { desc = "Git Browse (copy)" })

map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })

-- Highlights under cursor
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>uI", function()
	vim.treesitter.inspect_tree()
	vim.api.nvim_input("I")
end, { desc = "Inspect Tree" })

-- Terminal
map("n", "<leader>fT", function()
	Snacks.terminal()
end, { desc = "Terminal (cwd)" })
map("n", "<leader>ft", function()
	Snacks.terminal(nil, { cwd = util.root() })
end, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<c-/>", function()
	Snacks.terminal.focus(nil, { cwd = util.root() })
end, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<c-_>", function()
	Snacks.terminal.focus(nil, { cwd = util.root() })
end, { desc = "which_key_ignore" })

-- Windows
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })

-- Tabs
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First Tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })

-- Run Lua (file or selection)
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_lua_run", { clear = true }),
	pattern = "lua",
	callback = function(ev)
		map({ "n", "x" }, "<localleader>r", function()
			Snacks.debug.run()
		end, { buffer = ev.buf, desc = "Run Lua" })
	end,
})

-- ════════════════════════════════════════════════════════════════════════════
-- Personal keymaps
-- ════════════════════════════════════════════════════════════════════════════

--- LG_CONFIG_FILE for the float: the user's lazygit config plus our lazygit.yml (Esc quits).
local function lazygit_config_files()
	local files = vim.env.LG_CONFIG_FILE
	if not files or files == "" then
		local dir = vim.trim(vim.fn.system({ "lazygit", "--print-config-dir" }))
		local default = dir .. "/config.yml"
		files = vim.fn.filereadable(default) == 1 and default or nil
	end
	local extra = vim.fn.stdpath("config") .. "/lazygit.yml"
	return files and (files .. "," .. extra) or extra
end

--- Floating :term lazygit (no plugin). Esc at lazygit's top level quits it;
--- q / Esc also close from Terminal-Normal (<C-\\><C-n>).
local function open_lazygit_float()
	local buf = vim.api.nvim_create_buf(false, true)
	local vw = vim.o.columns
	local vv = vim.o.lines - vim.o.cmdheight - (vim.o.laststatus ~= 0 and 1 or 0)
	local width = math.max(40, math.min(math.floor(vw * 0.92), vw - 2))
	local height = math.max(15, math.min(math.floor(vv * 0.92), vv - 2))
	local row = math.max(0, math.floor((vv - height) / 2))
	local col = math.max(0, math.floor((vw - width) / 2))

	local closed = false
	local win

	local function shutdown()
		if closed then
			return
		end
		closed = true
		if win and vim.api.nvim_win_is_valid(win) then
			pcall(vim.api.nvim_win_close, win, true)
		end
		if buf and vim.api.nvim_buf_is_valid(buf) then
			pcall(vim.api.nvim_buf_delete, buf, { force = true })
		end
	end

	win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
		title = " lazygit ",
		title_pos = "center",
		zindex = 50,
	})

	-- Terminal-Normal uses Normal-mode maps; buffer-local so only this float.
	vim.keymap.set("n", "q", shutdown, { buffer = buf, silent = true })
	vim.keymap.set("n", "<Esc>", shutdown, { buffer = buf, silent = true })

	vim.api.nvim_set_current_buf(buf)
	vim.fn.jobstart("lazygit", {
		term = true,
		cwd = vim.fn.getcwd(0),
		env = { LG_CONFIG_FILE = lazygit_config_files() },
		on_exit = function()
			vim.schedule(shutdown)
		end,
	})
	vim.cmd.startinsert()
end

-- ── General ───────────────────────────────────────────────────────────────────
map("n", "<C-c>", "<Esc>", o("Escape"))
map("n", "<C-a>", "gg<S-v>G", o("Select all"))
map("n", "<C-m>", "<C-i>", o("Jumplist forward"))
map("n", "+", "<C-a>", o("Increment number"))
map("n", "-", "<C-x>", o("Decrement number"))
map("n", "dw", "vbd", o("Delete word backwards"))
map("n", "J", "mzJ`z", o("Join lines (keep cursor)"))
map("n", "<leader><leader>x", "<cmd>luafile %<CR>", o("Source current file"))
map("n", "<leader><leader>r", "<cmd>restart<CR>", o("Restart Neovim"))
map("n", "<leader>x", ":.lua<CR>", o("Execute line as Lua"))
map("n", "<leader>un", "<cmd>NotifyHistory<CR>", o("Notification history"))
map("n", "<leader>ut", "<cmd>ThemeInfo<CR>", o("Theme info"))
map("n", "<leader>uC", "<cmd>Theme<CR>", o("Pick theme (Neovim + Ghostty + tmux)"))
map("n", "<leader>uF", "<cmd>Font<CR>", o("Pick font (Ghostty)"))

-- ── Scrolling ─────────────────────────────────────────────────────────────────
map("n", "<C-d>", "<C-d>zz", o("Scroll down (centered)"))
map("n", "<C-u>", "<C-u>zz", o("Scroll up (centered)"))
map("n", "n", "nzzzv", o("Next search result (centered)"))
map("n", "N", "Nzzzv", o("Prev search result (centered)"))

-- ── Quickfix / Location list ──────────────────────────────────────────────────
map("n", "]q", "<cmd>cnext<CR>zz", o("Quickfix next"))
map("n", "[q", "<cmd>cprev<CR>zz", o("Quickfix prev"))
map("n", "<leader>j", "<cmd>lnext<CR>zz", o("Loclist next"))
map("n", "<leader>k", "<cmd>lprev<CR>zz", o("Loclist prev"))

-- ── Window splits ─────────────────────────────────────────────────────────────
map("n", "ss", ":split<Return>", o("Horizontal split"))
map("n", "sv", ":vsplit<Return>", o("Vertical split"))

-- ── Window navigation ─────────────────────────────────────────────────────────
for _, dir in ipairs({ "h", "j", "k", "l" }) do
	local name = ({ h = "left", j = "down", k = "up", l = "right" })[dir]
	map("n", "<C-" .. dir .. ">", function()
		tmux.navigate(dir)
	end, o("Move " .. name .. " (Neovim/tmux)"))
	map(
		"t",
		"<C-" .. dir .. ">",
		[[<C-\><C-n><cmd>lua require("config.tmux").navigate("]] .. dir .. [[")<CR>]],
		o("Move " .. name .. " (Neovim/tmux)")
	)
	map("n", "s" .. dir, "<C-w>" .. dir, o("Move to " .. name .. " window"))
end

-- ── Window resize ─────────────────────────────────────────────────────────────
map("n", "<C-Up>", "<cmd>resize +2<CR>", o("Increase window height"))
map("n", "<C-Down>", "<cmd>resize -2<CR>", o("Decrease window height"))
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", o("Decrease window width"))
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", o("Increase window width"))
map("n", "<leader>wm", "<cmd>only<CR>", o("Maximize window"))
map("n", "<leader>we", "<C-w>=", o("Equalize window sizes"))

-- ── Line operations ───────────────────────────────────────────────────────────
map("n", "<A-j>", "<cmd>m .+1<CR>==", o("Move line down"))
map("n", "<A-k>", "<cmd>m .-2<CR>==", o("Move line up"))
map("n", "<leader>o", "o<Esc>", o("Blank line below"))
map("n", "<leader>O", "O<Esc>", o("Blank line above"))

-- ── File / Save / Quit / Buffers ──────────────────────────────────────────────
map("n", "<leader>fs", "<cmd>w ++p<CR>", o("Save file (auto-create dirs)"))
map("n", "<leader>q", "<cmd>q<CR>", o("Quit"))
map("n", "<leader>Q", "<cmd>qa!<CR>", o("Force quit all"))
map("n", "<S-l>", "<cmd>bnext<CR>", o("Next buffer"))
map("n", "<S-h>", "<cmd>bprevious<CR>", o("Previous buffer"))
map("n", "]b", "<cmd>bnext<CR>", o("Next buffer"))
map("n", "[b", "<cmd>bprevious<CR>", o("Previous buffer"))
map("n", "<leader>bb", "<cmd>Telescope buffers<CR>", o("Pick buffer"))
map("n", "<leader>bd", "<cmd>bdelete<CR>", o("Delete buffer"))
map("n", "<leader>bD", "<cmd>bdelete!<CR>", o("Force delete buffer"))
map("n", "<leader>bo", function()
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted then
			vim.api.nvim_buf_delete(buf, {})
		end
	end
end, o("Delete other buffers"))
map("n", "<leader>ss", "<cmd>SessionSave<CR>", o("Save session"))
map("n", "<leader>sl", ":SessionLoad ", o("Load session"))

-- ── Undotree (native 0.12) ────────────────────────────────────────────────────
vim.cmd("packadd nvim.undotree")
map("n", "<leader>u", require("undotree").open, o("Toggle Undotree"))

-- ── Diagnostics ───────────────────────────────────────────────────────────────
map("n", "<leader>xd", vim.diagnostic.open_float, o("Show diagnostic float"))
local function jump(count, severity)
	return function()
		vim.diagnostic.jump({ count = count * vim.v.count1, float = true, severity = severity })
	end
end
local sev = vim.diagnostic.severity
map("n", "[d", jump(-1), o("Previous diagnostic"))
map("n", "]d", jump(1), o("Next diagnostic"))
map("n", "[e", jump(-1, sev.ERROR), o("Previous error"))
map("n", "]e", jump(1, sev.ERROR), o("Next error"))
map("n", "[w", jump(-1, sev.WARN), o("Previous warning"))
map("n", "]w", jump(1, sev.WARN), o("Next warning"))

map("n", "<leader>xx", function()
	require("telescope.builtin").diagnostics()
end, o("Diagnostics (Telescope)"))
map("n", "<leader>xX", function()
	require("telescope.builtin").diagnostics({ bufnr = 0 })
end, o("Buffer diagnostics (Telescope)"))
map("n", "<leader>xL", "<cmd>lopen<CR>", o("Location list"))
map("n", "<leader>xQ", "<cmd>copen<CR>", o("Quickfix list"))
map("n", "<leader>xl", "<cmd>Lint<CR>", o("Lint buffer"))
map("n", "<leader>tl", "<cmd>LintToggle<CR>", o("Toggle linting"))
map("n", "<leader>tf", "<cmd>FormatToggle<CR>", o("Toggle autoformat (buffer)"))

-- ── Visual ────────────────────────────────────────────────────────────────────
map("v", "<leader>x", ":lua<CR>", o("Execute selection as Lua"))
map("v", "J", ":m '>+1<CR>gv=gv", o("Move selection down"))
map("v", "K", ":m '<-2<CR>gv=gv", o("Move selection up"))

-- ── Terminal ──────────────────────────────────────────────────────────────────
map("n", "<leader>lg", open_lazygit_float, o("Lazygit"))
map("t", "<leader>tn", "<C-\\><C-n>", o("Terminal normal mode"))

-- ── Select ────────────────────────────────────────────────────────────────────
map("x", "p", '"_dP', o("Paste without yanking"))
