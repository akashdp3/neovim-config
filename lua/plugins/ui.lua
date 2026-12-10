local util = require("config.util")
local icons = util.icons

-- ── Icons ─────────────────────────────────────────────────────────────────────
require("mini.icons").setup({
	file = {
		[".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
		["devcontainer.json"] = { glyph = "\u{f4b7}", hl = "MiniIconsAzure" },
		[".eslintrc.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
		[".node-version"] = { glyph = "\u{e718}", hl = "MiniIconsGreen" },
		[".prettierrc"] = { glyph = "\u{e6b4}", hl = "MiniIconsPurple" },
		[".yarnrc.yml"] = { glyph = "\u{e6a7}", hl = "MiniIconsBlue" },
		["eslint.config.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
		["package.json"] = { glyph = "\u{e718}", hl = "MiniIconsGreen" },
		["tsconfig.json"] = { glyph = "\u{e628}", hl = "MiniIconsAzure" },
		["tsconfig.build.json"] = { glyph = "\u{e628}", hl = "MiniIconsAzure" },
		["yarn.lock"] = { glyph = "\u{e6a7}", hl = "MiniIconsBlue" },
		[".go-version"] = { glyph = "\u{e627}", hl = "MiniIconsBlue" },
	},
	filetype = {
		dotenv = { glyph = "\u{eb52}", hl = "MiniIconsYellow" },
		gotmpl = { glyph = "󰟓", hl = "MiniIconsGrey" },
	},
})
require("mini.icons").mock_nvim_web_devicons()

-- ── Noice (cmdline, messages, LSP hover/signature UI) ─────────────────────────
require("noice").setup({
	lsp = {
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
		},
	},
	routes = {
		{
			filter = {
				event = "msg_show",
				any = {
					{ find = "%d+L, %d+B" },
					{ find = "; after #%d+" },
					{ find = "; before #%d+" },
				},
			},
			view = "mini",
		},
	},
	presets = {
		bottom_search = true,
		command_palette = true,
		long_message_to_split = true,
	},
})

local map = vim.keymap.set
map("c", "<S-Enter>", function()
	require("noice").redirect(vim.fn.getcmdline())
end, { desc = "Redirect Cmdline" })
map("n", "<leader>snl", function()
	require("noice").cmd("last")
end, { desc = "Noice Last Message" })
map("n", "<leader>snh", function()
	require("noice").cmd("history")
end, { desc = "Noice History" })
map("n", "<leader>sna", function()
	require("noice").cmd("all")
end, { desc = "Noice All" })
map("n", "<leader>snd", function()
	require("noice").cmd("dismiss")
end, { desc = "Dismiss All" })
map("n", "<leader>snt", function()
	require("noice").cmd("pick")
end, { desc = "Noice Picker" })
map({ "i", "n", "s" }, "<c-f>", function()
	if not require("noice.lsp").scroll(4) then
		return "<c-f>"
	end
end, { silent = true, expr = true, desc = "Scroll Forward" })
map({ "i", "n", "s" }, "<c-b>", function()
	if not require("noice.lsp").scroll(-4) then
		return "<c-b>"
	end
end, { silent = true, expr = true, desc = "Scroll Backward" })

-- ── Statusline (lualine) ──────────────────────────────────────────────────────

local function color(group)
	return function()
		return { fg = Snacks.util.color(group) }
	end
end

-- Project folder name, shown when the root differs from the cwd.
local function root_dir()
	local root = util.root()
	if root == vim.fs.normalize(vim.uv.cwd()) then
		return ""
	end
	return "󱉭 " .. vim.fs.basename(root)
end

-- Path relative to the project root, shortened to the last 3 components.
local function pretty_path()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		return ""
	end
	path = vim.fs.normalize(path)
	local root = util.root()
	local cwd = vim.fs.normalize(vim.uv.cwd())
	if path:find(cwd, 1, true) == 1 then
		path = path:sub(#cwd + 2)
	elseif path:find(root, 1, true) == 1 then
		path = path:sub(#root + 2)
	end
	local parts = vim.split(path, "/")
	if #parts > 3 then
		parts = { parts[1], "…", parts[#parts - 1], parts[#parts] }
	end
	local name = table.remove(parts)
	local dir = #parts > 0 and table.concat(parts, "/") .. "/" or ""
	if vim.bo.modified then
		name = name .. " ●"
	elseif vim.bo.readonly then
		name = name .. " 󰌾 "
	end
	return dir .. "%#Bold#" .. name .. "%*"
end

local trouble_symbols = require("trouble").statusline({
	mode = "symbols",
	groups = {},
	title = false,
	filter = { range = true },
	format = "{kind_icon}{symbol.name:Normal}",
	hl_group = "lualine_c_normal",
})

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
		disabled_filetypes = { statusline = { "snacks_dashboard" } },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			{ root_dir, color = color("Special") },
			{
				"diagnostics",
				symbols = {
					error = icons.diagnostics.Error,
					warn = icons.diagnostics.Warn,
					info = icons.diagnostics.Info,
					hint = icons.diagnostics.Hint,
				},
			},
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{ pretty_path },
			{
				trouble_symbols.get,
				cond = function()
					return vim.b.trouble_lualine ~= false and trouble_symbols.has()
				end,
			},
		},
		lualine_x = {
			Snacks.profiler.status(),
			{
				function()
					return require("noice").api.status.command.get()
				end,
				cond = function()
					return require("noice").api.status.command.has()
				end,
				color = color("Statement"),
			},
			{
				function()
					return require("noice").api.status.mode.get()
				end,
				cond = function()
					return require("noice").api.status.mode.has()
				end,
				color = color("Constant"),
			},
			{
				function()
					return "\u{f188}  " .. require("dap").status()
				end,
				cond = function()
					return package.loaded["dap"] and require("dap").status() ~= ""
				end,
				color = color("Debug"),
			},
			{
				"diff",
				symbols = { added = icons.git.added, modified = icons.git.modified, removed = icons.git.removed },
				source = function()
					local gitsigns = vim.b.gitsigns_status_dict
					if gitsigns then
						return { added = gitsigns.added, modified = gitsigns.changed, removed = gitsigns.removed }
					end
				end,
			},
		},
		lualine_y = {
			{ "progress", separator = " ", padding = { left = 1, right = 0 } },
			{ "location", padding = { left = 0, right = 1 } },
		},
		lualine_z = {
			function()
				return "\u{f43a} " .. os.date("%R")
			end,
			function()
				return "\u{f073} " .. os.date("%Y-%m-%d")
			end,
		},
	},
	extensions = { "fzf" },
})
