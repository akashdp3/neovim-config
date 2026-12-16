-- Every theme listed in lua/config/appearance.lua is installed; the startup
-- colorscheme comes from the saved appearance state (:Theme to change it).

require("rose-pine").setup({
	dark_variant = "main",
	dim_inactive_windows = false,
	extend_background_behind_borders = true,
	enable = { terminal = true, legacy_highlights = true, migrations = true },
	styles = { bold = true, italic = true, transparency = false },
})
require("catppuccin").setup({ integrations = { blink_cmp = true } })
-- Variants are picked by colorscheme name (monokai-pro-octagon, …)
require("monokai-pro").setup({})
require("night-owl").setup({})
require("tokyonight").setup({ style = "night" })

local appearance = require("config.appearance")
appearance.setup() -- :Theme / :Font / :ThemeInfo
if not pcall(appearance.load_colorscheme) then
	vim.cmd.colorscheme("habamax")
end
