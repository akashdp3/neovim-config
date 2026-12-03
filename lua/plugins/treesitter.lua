local ts = require("nvim-treesitter")

local parsers = {
	-- general
	"bash", "c", "diff", "html", "javascript", "jsdoc", "json", "json5", "lua", "luadoc", "luap",
	"markdown", "markdown_inline", "printf", "python", "query", "regex", "toml", "tsx",
	"typescript", "vim", "vimdoc", "xml", "yaml",
	-- languages
	"rust", "ron", "go", "gomod", "gowork", "gosum", "ninja", "rst", "vue", "css", "cpp",
	"dockerfile", "sql", "astro",
}

ts.setup({})
vim.treesitter.language.register("markdown", "mdx")

-- Install whatever is missing (async; needs the tree-sitter CLI)
local installed = ts.get_installed("parsers")
local missing = vim.tbl_filter(function(lang)
	return not vim.tbl_contains(installed, lang)
end, parsers)
if #missing > 0 then
	ts.install(missing, { summary = true })
end

local function has_query(lang, query)
	return lang and pcall(vim.treesitter.query.get, lang, query) and vim.treesitter.query.get(lang, query) ~= nil
end

-- Highlighting, indentation and folds for any buffer with a parser
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(ev.match)
		if not (lang and pcall(vim.treesitter.start, ev.buf, lang)) then
			return
		end
		if has_query(lang, "indents") then
			vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
		if has_query(lang, "folds") and vim.wo.foldmethod == "indent" then
			vim.wo.foldmethod = "expr"
			vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end,
})

-- ── Textobject motions: ]f [f ]c [c ]a [a (and uppercase for the end) ───────
require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })

local moves = {
	goto_next_start = { ["]f"] = "@function.outer", ["]c"] = "@class.outer", ["]a"] = "@parameter.inner" },
	goto_next_end = { ["]F"] = "@function.outer", ["]C"] = "@class.outer", ["]A"] = "@parameter.inner" },
	goto_previous_start = { ["[f"] = "@function.outer", ["[c"] = "@class.outer", ["[a"] = "@parameter.inner" },
	goto_previous_end = { ["[F"] = "@function.outer", ["[C"] = "@class.outer", ["[A"] = "@parameter.inner" },
}

local function attach_textobjects(buf)
	local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
	if not has_query(lang, "textobjects") then
		return
	end
	for method, keymaps in pairs(moves) do
		for key, query in pairs(keymaps) do
			local part = query:gsub("@", ""):gsub("%..*", "")
			local desc = (key:sub(1, 1) == "[" and "Prev " or "Next ")
				.. part:sub(1, 1):upper()
				.. part:sub(2)
				.. (key:sub(2, 2) == key:sub(2, 2):upper() and " End" or " Start")
			vim.keymap.set({ "n", "x", "o" }, key, function()
				-- ]c / [c keep their diff meaning in diff mode
				if vim.wo.diff and key:find("[cC]") then
					return vim.cmd("normal! " .. key)
				end
				require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
			end, { buffer = buf, desc = desc, silent = true })
		end
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_treesitter_textobjects", { clear = true }),
	callback = function(ev)
		attach_textobjects(ev.buf)
	end,
})

-- Auto close / rename HTML & JSX tags
require("nvim-ts-autotag").setup({})
