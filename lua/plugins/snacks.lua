local util = require("config.util")

-- In a Snacks terminal, <C-h/j/k/l> move between windows (floating terminals
-- pass the key through to the shell).
local function term_nav(dir)
	return function(self)
		return self:is_floating() and "<c-" .. dir .. ">" or vim.schedule(function()
			vim.cmd.wincmd(dir)
		end)
	end
end

-- noice.nvim takes over vim.notify; keep it from being replaced by snacks.
local notify = vim.notify
require("snacks").setup({
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	input = { enabled = true },
	notifier = { enabled = true },
	indent = { enabled = true },
	scope = { enabled = true },
	scroll = { enabled = true },
	words = { enabled = true },
	statuscolumn = { enabled = true },
	scratch = { enabled = true },
	lazygit = {
		enabled = true,
		-- Esc quits from lazygit's top level (it still backs out of popups first)
		config = { quitOnTopLevelReturn = true },
		-- Send every Esc to lazygit instead of double-Esc → Terminal-Normal
		win = { keys = { term_normal = false } },
	},
	gitbrowse = { enabled = true },
	explorer = { enabled = true, replace_netrw = true },
	dashboard = {
		enabled = true,
		-- No "startup" section: it reads lazy.nvim's stats.
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
		},
		preset = {
			keys = {
				{ icon = "\u{f002} ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
				{ icon = "\u{f15b} ", key = "n", desc = "New File", action = ":ene | startinsert" },
				{ icon = "\u{f503} ", key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
				{ icon = "\u{f022} ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
				{ icon = "\u{f0c5} ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
				{ icon = "\u{f423} ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
				{ icon = "\u{e348} ", key = "s", desc = "Restore Session", section = "session" },
				{ icon = "󰒲 ", key = "u", desc = "Update Plugins", action = ":PackUpdate" },
				{ icon = "\u{f426} ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
	},
	terminal = {
		win = {
			keys = {
				nav_h = { "<C-h>", term_nav("h"), desc = "Go to Left Window", expr = true, mode = "t" },
				nav_j = { "<C-j>", term_nav("j"), desc = "Go to Lower Window", expr = true, mode = "t" },
				nav_k = { "<C-k>", term_nav("k"), desc = "Go to Upper Window", expr = true, mode = "t" },
				nav_l = { "<C-l>", term_nav("l"), desc = "Go to Right Window", expr = true, mode = "t" },
				hide_slash = { "<C-/>", "hide", desc = "Hide Terminal", mode = "t" },
				hide_underscore = { "<c-_>", "hide", desc = "which_key_ignore", mode = "t" },
			},
		},
	},
	picker = {
		enabled = true,
		win = {
			input = {
				keys = {
					["<a-c>"] = { "toggle_cwd", mode = { "n", "i" } },
					["<a-t>"] = { "trouble_open", mode = { "n", "i" } },
					["<a-s>"] = { "flash", mode = { "n", "i" } },
					["s"] = { "flash" },
				},
			},
		},
		actions = {
			-- Switch the picker between the project root and the cwd
			toggle_cwd = function(p)
				local root = util.root(p.input.filter.current_buf)
				local cwd = vim.fs.normalize(vim.uv.cwd() or ".")
				p:set_cwd(p:cwd() == root and cwd or root)
				p:find()
			end,
			trouble_open = function(...)
				return require("trouble.sources.snacks").actions.trouble_open.action(...)
			end,
			flash = function(picker)
				require("flash").jump({
					pattern = "^",
					label = { after = { 0, 0 } },
					search = {
						mode = "search",
						exclude = {
							function(win)
								return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "snacks_picker_list"
							end,
						},
					},
					action = function(match)
						local idx = picker.list:row2idx(match.pos[1])
						picker.list:_move(idx, true, true)
					end,
				})
			end,
		},
	},
})
vim.notify = notify

local map = vim.keymap.set
local P = function(name, opts)
	return function()
		Snacks.picker[name](opts)
	end
end
local function root_opts(extra)
	return function()
		return vim.tbl_extend("force", { cwd = util.root() }, extra or {})
	end
end
local function pick_root(name, extra)
	return function()
		Snacks.picker[name](root_opts(extra)())
	end
end

-- Scratch / notifications
map("n", "<leader>.", function()
	Snacks.scratch()
end, { desc = "Toggle Scratch Buffer" })
map("n", "<leader>S", function()
	Snacks.scratch.select()
end, { desc = "Select Scratch Buffer" })
map("n", "<leader>n", P("notifications"), { desc = "Notification History" })

-- Explorer
map("n", "<leader>fe", function()
	Snacks.explorer({ cwd = util.root() })
end, { desc = "Explorer Snacks (root dir)" })
map("n", "<leader>fE", function()
	Snacks.explorer()
end, { desc = "Explorer Snacks (cwd)" })
map("n", "<leader>e", "<leader>fe", { desc = "Explorer Snacks (root dir)", remap = true })
map("n", "<leader>E", "<leader>fE", { desc = "Explorer Snacks (cwd)", remap = true })

-- Pickers (find/files: <leader>ff, fg, fb, fr, fR live in telescope.lua)
map("n", "<leader>,", P("buffers"), { desc = "Buffers" })
map("n", "<leader>/", pick_root("grep"), { desc = "Grep (Root Dir)" })
map("n", "<leader>:", P("command_history"), { desc = "Command History" })
map("n", "<leader><space>", pick_root("files"), { desc = "Find Files (Root Dir)" })
map("n", "<leader>fB", P("buffers", { hidden = true, nofile = true }), { desc = "Buffers (all)" })
map("n", "<leader>fc", P("files", { cwd = vim.fn.stdpath("config") }), { desc = "Find Config File" })
map("n", "<leader>fF", P("files"), { desc = "Find Files (cwd)" })
map("n", "<leader>fp", P("projects"), { desc = "Projects" })

-- Git pickers
map("n", "<leader>gd", P("git_diff"), { desc = "Git Diff (hunks)" })
map("n", "<leader>gD", P("git_diff", { base = "origin", group = true }), { desc = "Git Diff (origin)" })
map("n", "<leader>gs", P("git_status"), { desc = "Git Status" })
map("n", "<leader>gS", P("git_stash"), { desc = "Git Stash" })
map("n", "<leader>gi", P("gh_issue"), { desc = "GitHub Issues (open)" })
map("n", "<leader>gI", P("gh_issue", { state = "all" }), { desc = "GitHub Issues (all)" })
map("n", "<leader>gp", P("gh_pr"), { desc = "GitHub Pull Requests (open)" })
map("n", "<leader>gP", P("gh_pr", { state = "all" }), { desc = "GitHub Pull Requests (all)" })

-- Search
map("n", "<leader>sb", P("lines"), { desc = "Buffer Lines" })
map("n", "<leader>sB", P("grep_buffers"), { desc = "Grep Open Buffers" })
map("n", "<leader>sg", pick_root("grep"), { desc = "Grep (Root Dir)" })
map("n", "<leader>sG", P("grep"), { desc = "Grep (cwd)" })
map({ "n", "x" }, "<leader>sw", pick_root("grep_word"), { desc = "Visual selection or word (Root Dir)" })
map({ "n", "x" }, "<leader>sW", P("grep_word"), { desc = "Visual selection or word (cwd)" })
map("n", '<leader>s"', P("registers"), { desc = "Registers" })
map("n", "<leader>s/", P("search_history"), { desc = "Search History" })
map("n", "<leader>sa", P("autocmds"), { desc = "Autocmds" })
map("n", "<leader>sc", P("command_history"), { desc = "Command History" })
map("n", "<leader>sC", P("commands"), { desc = "Commands" })
map("n", "<leader>sd", P("diagnostics"), { desc = "Diagnostics" })
map("n", "<leader>sD", P("diagnostics_buffer"), { desc = "Buffer Diagnostics" })
map("n", "<leader>sh", P("help"), { desc = "Help Pages" })
map("n", "<leader>sH", P("highlights"), { desc = "Highlights" })
map("n", "<leader>si", P("icons"), { desc = "Icons" })
map("n", "<leader>sj", P("jumps"), { desc = "Jumps" })
map("n", "<leader>sk", P("keymaps"), { desc = "Keymaps" })
map("n", "<leader>sM", P("man"), { desc = "Man Pages" })
map("n", "<leader>sm", P("marks"), { desc = "Marks" })
map("n", "<leader>sR", P("resume"), { desc = "Resume" })
map("n", "<leader>sq", P("qflist"), { desc = "Quickfix List" })
map("n", "<leader>su", P("undo"), { desc = "Undotree" })
map("n", "<leader>st", P("todo_comments"), { desc = "Todo" })
map("n", "<leader>sT", P("todo_comments", { keywords = { "TODO", "FIX", "FIXME" } }), { desc = "Todo/Fix/Fixme" })
