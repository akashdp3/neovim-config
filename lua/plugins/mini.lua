-- ── mini.ai: extra text objects ───────────────────────────────────────────────
local ai = require("mini.ai")

-- `g` text object: the whole buffer (`ig` skips leading/trailing blank lines)
local function ai_buffer(ai_type)
	local start_line, end_line = 1, vim.fn.line("$")
	if ai_type == "i" then
		local first, last = vim.fn.nextnonblank(start_line), vim.fn.prevnonblank(end_line)
		if first == 0 or last == 0 then
			return { from = { line = start_line, col = 1 } }
		end
		start_line, end_line = first, last
	end
	local to_col = math.max(vim.fn.getline(end_line):len(), 1)
	return { from = { line = start_line, col = 1 }, to = { line = end_line, col = to_col } }
end

ai.setup({
	n_lines = 500,
	custom_textobjects = {
		o = ai.gen_spec.treesitter({
			a = { "@block.outer", "@conditional.outer", "@loop.outer" },
			i = { "@block.inner", "@conditional.inner", "@loop.inner" },
		}),
		f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
		c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
		t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
		d = { "%f[%d]%d+" },
		e = {
			{ "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
			"^().*()$",
		},
		g = ai_buffer,
		u = ai.gen_spec.function_call(),
		U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
	},
})

-- ── mini.pairs: autopairs that skip when it would unbalance the line ──────────
local pairs_opts = {
	modes = { insert = true, command = true, terminal = false },
	skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
	skip_ts = { "string" },
	skip_unbalanced = true,
	markdown = true,
}
local mpairs = require("mini.pairs")
mpairs.setup(pairs_opts)
local open = mpairs.open
mpairs.open = function(pair, neigh_pattern)
	if vim.fn.getcmdline() ~= "" then
		return open(pair, neigh_pattern)
	end
	local o, c = pair:sub(1, 1), pair:sub(2, 2)
	local line = vim.api.nvim_get_current_line()
	local cursor = vim.api.nvim_win_get_cursor(0)
	local next = line:sub(cursor[2] + 1, cursor[2] + 1)
	local before = line:sub(1, cursor[2])
	if pairs_opts.markdown and o == "`" and vim.bo.filetype == "markdown" and before:match("^%s*``") then
		return "`\n```" .. vim.api.nvim_replace_termcodes("<up>", true, true, true)
	end
	if next ~= "" and next:match(pairs_opts.skip_next) then
		return o
	end
	local ok, captures = pcall(vim.treesitter.get_captures_at_pos, 0, cursor[1] - 1, math.max(cursor[2] - 1, 0))
	for _, capture in ipairs(ok and captures or {}) do
		if vim.tbl_contains(pairs_opts.skip_ts, capture.capture) then
			return o
		end
	end
	if pairs_opts.skip_unbalanced and next == c and c ~= o then
		local _, count_open = line:gsub(vim.pesc(o), "")
		local _, count_close = line:gsub(vim.pesc(c), "")
		if count_close > count_open then
			return o
		end
	end
	return open(pair, neigh_pattern)
end
Snacks.toggle({
	name = "Mini Pairs",
	get = function()
		return not vim.g.minipairs_disable
	end,
	set = function(state)
		vim.g.minipairs_disable = not state
	end,
}):map("<leader>up")

-- ── mini.surround (gs prefix, so `s` stays free for flash) ────────────────────
require("mini.surround").setup({
	mappings = {
		add = "gsa",
		delete = "gsd",
		find = "gsf",
		find_left = "gsF",
		highlight = "gsh",
		replace = "gsr",
		update_n_lines = "gsn",
	},
})

-- ── mini.hipatterns: color hex codes like #ff8800 ─────────────────────────────
local hipatterns = require("mini.hipatterns")
hipatterns.setup({ highlighters = { hex_color = hipatterns.gen_highlighter.hex_color() } })

-- ── mini.sessions: named sessions (:SessionSave / :SessionLoad) ───────────────
require("mini.sessions").setup({
	autoread = false,
	directory = vim.fn.stdpath("state") .. "/sessions",
	file = "Session.vim",
})
