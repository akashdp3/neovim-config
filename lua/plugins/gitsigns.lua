local gitsigns = require("gitsigns")

gitsigns.setup({
	signs = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "\u{f0da}" },
		topdelete = { text = "\u{f0da}" },
		changedelete = { text = "▎" },
		untracked = { text = "▎" },
	},
	signs_staged = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "\u{f0da}" },
		topdelete = { text = "\u{f0da}" },
		changedelete = { text = "▎" },
	},
	attach_to_untracked = true,
	current_line_blame_opts = { delay = 250, virt_text_pos = "eol" },
	current_line_blame_formatter = " <author>, <author_time:%R> · <summary>",
	on_attach = function(buf)
		local function map(mode, l, r, desc)
			vim.keymap.set(mode, l, r, { buffer = buf, desc = desc, silent = true })
		end

		-- Navigation
		map("n", "]h", function()
			if vim.wo.diff then
				vim.cmd.normal({ "]c", bang = true })
			else
				gitsigns.nav_hunk("next")
			end
		end, "Next Hunk")
		map("n", "[h", function()
			if vim.wo.diff then
				vim.cmd.normal({ "[c", bang = true })
			else
				gitsigns.nav_hunk("prev")
			end
		end, "Prev Hunk")
		map("n", "]H", function()
			gitsigns.nav_hunk("last")
		end, "Last Hunk")
		map("n", "[H", function()
			gitsigns.nav_hunk("first")
		end, "First Hunk")
		map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select Hunk")

		-- Hunk actions (both <leader>gh… and the shorter <leader>h… prefixes)
		for _, prefix in ipairs({ "<leader>gh", "<leader>h" }) do
			map({ "n", "x" }, prefix .. "s", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
			map({ "n", "x" }, prefix .. "r", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
			map("n", prefix .. "S", gitsigns.stage_buffer, "Stage Buffer")
			map("n", prefix .. "u", gitsigns.undo_stage_hunk, "Undo Stage Hunk")
			map("n", prefix .. "R", gitsigns.reset_buffer, "Reset Buffer")
			map("n", prefix .. "b", function()
				gitsigns.blame_line({ full = true })
			end, "Blame Line")
			map("n", prefix .. "d", gitsigns.diffthis, "Diff This")
			map("n", prefix .. "D", function()
				gitsigns.diffthis("~")
			end, "Diff This ~")
		end
		map("n", "<leader>ghp", gitsigns.preview_hunk_inline, "Preview Hunk Inline")
		map("n", "<leader>hp", gitsigns.preview_hunk, "Preview Hunk")
		map("n", "<leader>ghB", function()
			gitsigns.blame()
		end, "Blame Buffer")
		map("n", "<leader>tb", gitsigns.toggle_current_line_blame, "Toggle Line Blame")
	end,
})

Snacks.toggle({
	name = "Git Signs",
	get = function()
		return require("gitsigns.config").config.signcolumn
	end,
	set = function(state)
		gitsigns.toggle_signs(state)
	end,
}):map("<leader>uG")
