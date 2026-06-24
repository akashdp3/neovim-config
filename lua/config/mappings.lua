local map = vim.keymap.set
local tmux = require("config.tmux")
local s = { noremap = true, silent = true }
local function o(desc, extra)
	return vim.tbl_extend("force", s, { desc = desc }, extra or {})
end

-- ── General ───────────────────────────────────────────────────────────────────
map("n", "<C-c>", "<Esc>", o("Escape"))
map("n", "<C-a>", "gg<S-v>G", o("Select all"))
map("n", "<C-m>", "<C-i>", o("Jumplist forward"))
map("n", "+", "<C-a>", o("Increment number"))
map("n", "-", "<C-x>", o("Decrement number"))
map("n", "J", "mzJ`z", o("Join lines (keep cursor)"))
map("n", "<leader><leader>x", "<cmd>luafile %<CR>", o("Source current file"))
map("n", "<leader><leader>r", "<cmd>restart<CR>", o("Restart Neovim"))
map("n", "<leader>xe", ":.lua<CR>", o("Execute line as Lua"))
map("n", "<leader>un", "<cmd>NotifyHistory<CR>", o("Notification history"))
map("n", "<leader>uh", "<cmd>ConfigHealth<CR>", o("Config health"))
map("n", "<leader>ut", "<cmd>ThemeInfo<CR>", o("Theme info"))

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
map("n", "<leader>w-", "<cmd>split<CR>", o("Horizontal split"))
map("n", "<leader>w\\", "<cmd>vsplit<CR>", o("Vertical split"))

-- ── Window navigation ─────────────────────────────────────────────────────────
-- Vanilla `s` is left untouched so it works as substitute again; window
-- navigation is handled exclusively by the tmux-aware <C-h/j/k/l> bindings.
map("n", "<C-h>", function()
	tmux.navigate("h")
end, o("Move left (Neovim/tmux)"))
map("n", "<C-j>", function()
	tmux.navigate("j")
end, o("Move down (Neovim/tmux)"))
map("n", "<C-k>", function()
	tmux.navigate("k")
end, o("Move up (Neovim/tmux)"))
map("n", "<C-l>", function()
	tmux.navigate("l")
end, o("Move right (Neovim/tmux)"))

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
map("n", "]<Space>", "o<Esc>", o("Blank line below"))
map("n", "[<Space>", "O<Esc>", o("Blank line above"))

-- ── File / Save / Quit ────────────────────────────────────────────────────────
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
map("n", "<leader>uu", require("undotree").open, o("Toggle Undotree"))

-- ── Diagnostics ───────────────────────────────────────────────────────────────
map("n", "<leader>xd", vim.diagnostic.open_float, o("Show diagnostic float"))
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, o("Previous diagnostic"))
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, o("Next diagnostic"))
map("n", "[e", function()
	vim.diagnostic.jump({ count = -1, float = true, severity = vim.diagnostic.severity.ERROR })
end, o("Previous error"))
map("n", "]e", function()
	vim.diagnostic.jump({ count = 1, float = true, severity = vim.diagnostic.severity.ERROR })
end, o("Next error"))
map("n", "[w", function()
	vim.diagnostic.jump({ count = -1, float = true, severity = vim.diagnostic.severity.WARN })
end, o("Previous warning"))
map("n", "]w", function()
	vim.diagnostic.jump({ count = 1, float = true, severity = vim.diagnostic.severity.WARN })
end, o("Next warning"))

map("n", "<leader>xx", function()
	vim.diagnostic.setqflist()
	vim.cmd("copen")
end, o("Diagnostics (qflist)"))
map("n", "<leader>xX", function()
	vim.diagnostic.setloclist()
end, o("Buffer diagnostics (loclist)"))
map("n", "<leader>xL", "<cmd>lopen<CR>", o("Location list"))
map("n", "<leader>xQ", "<cmd>copen<CR>", o("Quickfix list"))
map("n", "<leader>xl", "<cmd>Lint<CR>", o("Lint buffer"))
map("n", "<leader>tl", "<cmd>LintToggle<CR>", o("Toggle linting"))

-- ── Visual ────────────────────────────────────────────────────────────────────
map("v", "<leader>xe", ":lua<CR>", o("Execute selection as Lua"))
map("v", "J", ":m '>+1<CR>gv=gv", o("Move selection down"))
map("v", "K", ":m '<-2<CR>gv=gv", o("Move selection up"))

-- ── Terminal ──────────────────────────────────────────────────────────────────
map("t", "<leader>tn", "<C-\\><C-n>", o("Terminal normal mode"))
map("t", "<C-h>", [[<C-\><C-n><cmd>lua require("config.tmux").navigate("h")<CR>]], o("Move left (Neovim/tmux)"))
map("t", "<C-j>", [[<C-\><C-n><cmd>lua require("config.tmux").navigate("j")<CR>]], o("Move down (Neovim/tmux)"))
map("t", "<C-k>", [[<C-\><C-n><cmd>lua require("config.tmux").navigate("k")<CR>]], o("Move up (Neovim/tmux)"))
map("t", "<C-l>", [[<C-\><C-n><cmd>lua require("config.tmux").navigate("l")<CR>]], o("Move right (Neovim/tmux)"))

-- ── Select ────────────────────────────────────────────────────────────────────
map("x", "p", '"_dP', o("Paste without yanking"))
