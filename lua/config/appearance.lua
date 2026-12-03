-- Shared theme + font for Neovim, Ghostty, Kitty and tmux.
--
-- State lives in stdpath("state")/appearance.json. Applying a change sets the
-- Neovim colorscheme/guifont, rewrites ~/.config/ghostty/appearance.conf
-- (included by the main Ghostty config) and sends SIGUSR2 so every running
-- Ghostty reloads its config live. It also writes ~/.config/tmux/theme.conf
-- (sourced by ~/.tmux.conf) from the colorscheme's highlights and sources it
-- into the running tmux server.
-- Kitty receives the font and colorscheme highlights in appearance.conf,
-- then reloads via SIGUSR1.
local M = {}

-- Themes with a matching Ghostty theme. Other installed colorschemes are
-- appended by M.list() and leave Ghostty on its last synced theme.
M.themes = {
  { name = "rose-pine", nvim = "rose-pine-main", ghostty = "Rose Pine" },
  { name = "rose-pine-moon", nvim = "rose-pine-moon", ghostty = "Rose Pine Moon" },
  { name = "rose-pine-dawn", nvim = "rose-pine-dawn", ghostty = "Rose Pine Dawn" },
  { name = "catppuccin-mocha", nvim = "catppuccin-mocha", ghostty = "Catppuccin Mocha" },
  { name = "catppuccin-macchiato", nvim = "catppuccin-macchiato", ghostty = "Catppuccin Macchiato" },
  { name = "catppuccin-frappe", nvim = "catppuccin-frappe", ghostty = "Catppuccin Frappe" },
  { name = "catppuccin-latte", nvim = "catppuccin-latte", ghostty = "Catppuccin Latte" },
  { name = "tokyonight-night", nvim = "tokyonight-night", ghostty = "TokyoNight Night" },
  { name = "tokyonight-storm", nvim = "tokyonight-storm", ghostty = "TokyoNight Storm" },
  { name = "tokyonight-moon", nvim = "tokyonight-moon", ghostty = "TokyoNight Moon" },
  { name = "tokyonight-day", nvim = "tokyonight-day", ghostty = "TokyoNight Day" },
  { name = "gruvbox-dark", nvim = "gruvbox", background = "dark", ghostty = "Gruvbox Dark" },
  { name = "gruvbox-light", nvim = "gruvbox", background = "light", ghostty = "Gruvbox Light" },
  { name = "kanagawa-wave", nvim = "kanagawa-wave", ghostty = "Kanagawa Wave" },
  { name = "kanagawa-dragon", nvim = "kanagawa-dragon", ghostty = "Kanagawa Dragon" },
  { name = "kanagawa-lotus", nvim = "kanagawa-lotus", ghostty = "Kanagawa Lotus" },
  { name = "nightfox", nvim = "nightfox", ghostty = "Nightfox" },
  { name = "carbonfox", nvim = "carbonfox", ghostty = "Carbonfox" },
  { name = "duskfox", nvim = "duskfox", ghostty = "Duskfox" },
  { name = "nordfox", nvim = "nordfox", ghostty = "Nordfox" },
  { name = "terafox", nvim = "terafox", ghostty = "Terafox" },
  { name = "dawnfox", nvim = "dawnfox", ghostty = "Dawnfox" },
  { name = "dayfox", nvim = "dayfox", ghostty = "Dayfox" },
  { name = "everforest-dark", nvim = "everforest", background = "dark", ghostty = "Everforest Dark Med" },
  { name = "everforest-light", nvim = "everforest", background = "light", ghostty = "Everforest Light Med" },
  { name = "dracula", nvim = "dracula", ghostty = "Dracula" },
  { name = "onedark", nvim = "onedark", ghostty = "Atom One Dark" },
  { name = "nord", nvim = "nord", ghostty = "Nord" },
  { name = "github-dark", nvim = "github_dark_default", ghostty = "GitHub Dark Default" },
  { name = "github-dark-dimmed", nvim = "github_dark_dimmed", ghostty = "GitHub Dark Dimmed" },
  { name = "github-light", nvim = "github_light_default", ghostty = "GitHub Light Default" },
}

-- Light variants; every other entry above is dark. Setting `background`
-- explicitly keeps a light theme from leaking into the next dark one.
local light = {
  ["rose-pine-dawn"] = true,
  ["catppuccin-latte"] = true,
  ["tokyonight-day"] = true,
  ["kanagawa-lotus"] = true,
  dawnfox = true,
  dayfox = true,
  ["github-light"] = true,
}
for _, t in ipairs(M.themes) do
  t.background = t.background or (light[t.name] and "light" or "dark")
end

-- Colorscheme names that just alias an entry above.
local aliases = {
  ["rose-pine"] = true,
  catppuccin = true,
  ["catppuccin-nvim"] = true,
  tokyonight = true,
  kanagawa = true,
  github_dark = true,
  github_light = true,
}

local fallback_fonts = {
  "JetBrainsMono Nerd Font Mono",
  "JetBrainsMonoNL Nerd Font Mono",
  "GeistMono Nerd Font Mono",
  "FiraCode Nerd Font Mono",
  "MesloLGS NF",
}

local defaults = { theme = "rose-pine", font = "JetBrainsMono Nerd Font Mono", size = 16 }

local state_file = vim.fn.stdpath("state") .. "/appearance.json"
local config_home = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
local ghostty_file = config_home .. "/ghostty/appearance.conf"
local kitty_file = config_home .. "/kitty/appearance.conf"
local tmux_file = config_home .. "/tmux/theme.conf"

local state

--- M.themes plus every other installed colorscheme (built-ins included).
function M.list()
  local list = vim.list_extend({}, M.themes)
  local known = {}
  for _, t in ipairs(M.themes) do
    known[t.nvim] = true
  end
  for _, name in ipairs(vim.fn.getcompletion("", "color")) do
    if not known[name] and not aliases[name] then
      known[name] = true
      table.insert(list, { name = name, nvim = name })
    end
  end
  return list
end

local function find_theme(name)
  for _, t in ipairs(M.list()) do
    if t.name == name then
      return t
    end
  end
end

function M.get()
  if state then
    return state
  end
  state = vim.deepcopy(defaults)
  local f = io.open(state_file, "r")
  if f then
    local ok, decoded = pcall(vim.json.decode, f:read("*a"))
    f:close()
    if ok and type(decoded) == "table" then
      state = vim.tbl_extend("force", state, decoded)
    end
  end
  if not find_theme(state.theme) then
    state.theme = defaults.theme
  end
  return state
end

function M.current_theme()
  return find_theme(M.get().theme)
end

--- Set `background` (for themes whose light/dark variants share one
--- colorscheme name) and load the theme's colorscheme.
function M.use(theme)
  if theme.background then
    vim.o.background = theme.background
  end
  vim.cmd.colorscheme(theme.nvim)
end

--- Loads the saved theme at startup (plugins/colorscheme.lua).
function M.load_colorscheme()
  M.use(M.current_theme())
end

function M.current_colorscheme()
  return M.current_theme().nvim
end

--- Nerd Font Mono families Ghostty can see, falling back to a static list.
function M.fonts()
  if M._fonts then
    return M._fonts
  end
  local fonts = {}
  if vim.fn.executable("ghostty") == 1 then
    local res = vim.system({ "ghostty", "+list-fonts" }, { text = true }):wait()
    for line in (res.stdout or ""):gmatch("[^\n]+") do
      if not line:match("^%s") and (line:match("Nerd Font Mono$") or line:match(" NF$")) then
        table.insert(fonts, line)
      end
    end
  end
  M._fonts = #fonts > 0 and fonts or fallback_fonts
  return M._fonts
end

local function write_file(path, content)
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  local f = assert(io.open(path, "w"))
  f:write(content)
  f:close()
end

local function sync_ghostty(s)
  write_file(
    ghostty_file,
    table.concat({
      "# Generated by Neovim (lua/config/appearance.lua). Use :Theme / :Font instead of editing.",
      "theme = " .. s.ghostty,
      string.format('font-family = "%s"', s.font),
      "font-size = " .. s.size,
      "",
    }, "\n")
  )
  -- Ghostty reloads its config on SIGUSR2; exit code 1 just means none is running.
  vim.system({ "pkill", "-USR2", "-x", "ghostty" }, {}, function(res)
    if res.code > 1 then
      vim.schedule(function()
        vim.notify("Couldn't signal Ghostty; press ⌘⇧, to reload it", vim.log.levels.WARN)
      end)
    end
  end)
end

--- First `attr` ("fg"/"bg") found among highlight `groups`, as "#rrggbb".
local function hl_color(attr, groups, fallback)
  for _, name in ipairs(groups) do
    local c = vim.api.nvim_get_hl(0, { name = name, link = false })[attr]
    if c then
      return string.format("#%06x", c)
    end
  end
  return fallback
end

local function sync_kitty(s)
  -- Only sync Kitty when its configuration directory already exists.
  if vim.fn.isdirectory(config_home .. "/kitty") == 0 then
    return
  end
  local bg = hl_color("bg", { "Normal" }, "#191724")
  local fg = hl_color("fg", { "Normal" }, "#e0def4")
  local accent = hl_color("fg", { "Function" }, fg)
  local lines = {
    "# Generated by Neovim. Use :Theme / :Font instead of editing.",
    "font_family " .. s.font,
    "font_size " .. s.size,
    "foreground " .. fg,
    "background " .. bg,
    "cursor " .. accent,
    "cursor_text_color " .. bg,
    "selection_background " .. hl_color("bg", { "Visual" }, accent),
    "selection_foreground " .. fg,
    "url_color " .. accent,
    "active_tab_background " .. accent,
    "active_tab_foreground " .. bg,
    "inactive_tab_background " .. bg,
    "inactive_tab_foreground " .. hl_color("fg", { "Comment" }, fg),
  }
  for i = 0, 15 do
    -- Colorschemes normally publish their terminal palette as these globals.
    local color = vim.g["terminal_color_" .. i]
    if type(color) == "string" and color:match("^#%x%x%x%x%x%x$") then
      table.insert(lines, "color" .. i .. " " .. color)
    end
  end
  table.insert(lines, "")
  write_file(kitty_file, table.concat(lines, "\n"))
  vim.system({ "pkill", "-USR1", "-x", "kitty" }, {}, function(res)
    if res.code > 1 then
      vim.schedule(function()
        vim.notify("Couldn't signal Kitty; press Ctrl+Cmd+, to reload it", vim.log.levels.WARN)
      end)
    end
  end)
end

local function sync_tmux()
  local bg = hl_color("bg", { "Normal" }, "default")
  local fg = hl_color("fg", { "Normal" }, "default")
  local muted = hl_color("fg", { "Comment" }, fg)
  local accent = hl_color("fg", { "Function", "Directory" }, fg)
  local accent2 = hl_color("fg", { "Statement", "Keyword" }, accent)
  local surface = hl_color("bg", { "CursorLine", "StatusLine" }, bg)
  local selection = hl_color("bg", { "Visual" }, surface)

  write_file(
    tmux_file,
    table.concat({
      "# Generated by Neovim (lua/config/appearance.lua). Use :Theme instead of editing.",
      "# Colorscheme: " .. (vim.g.colors_name or "?"),
      string.format('set -g status-style "bg=%s,fg=%s"', bg, fg),
      string.format('set -g status-left "#[fg=%s,bg=%s,bold]  #S #[fg=%s,bg=%s,nobold] "', bg, accent, accent, bg),
      string.format('set -g status-right "#[fg=%s] %%H:%%M #[bg=%s,fg=%s,bold] %%Y-%%m-%%d "', muted, accent2, bg),
      string.format('set -g pane-border-style "fg=%s"', surface),
      string.format('set -g pane-active-border-style "fg=%s"', accent),
      string.format('set -g message-style "bg=%s,fg=%s,bold"', accent, bg),
      string.format('set -g message-command-style "bg=%s,fg=%s,bold"', accent, bg),
      string.format('set -g mode-style "bg=%s,fg=%s"', selection, fg),
      string.format('set -g clock-mode-colour "%s"', accent),
      string.format('set -g window-status-format "#[fg=%s]#I:#W"', muted),
      string.format('set -g window-status-current-format "#[fg=%s,bold]➜ #I:#W"', accent),
      "",
    }, "\n")
  )
  if vim.fn.executable("tmux") == 1 then
    -- Non-zero exit just means no tmux server is running.
    vim.system({ "tmux", "source-file", tmux_file }, {})
  end
end

local function set_guifont(s)
  vim.o.guifont = string.format("%s:h%d", s.font, s.size)
end

--- Merge `changes` into the saved state, then apply it everywhere.
function M.apply(changes)
  local s = vim.tbl_extend("force", M.get(), changes)
  local theme = find_theme(s.theme)
  if not theme then
    return vim.notify("Unknown theme: " .. tostring(s.theme), vim.log.levels.ERROR)
  end
  s.ghostty = theme.ghostty or s.ghostty or find_theme(defaults.theme).ghostty
  state = s
  M.use(theme)
  set_guifont(s)
  write_file(state_file, vim.json.encode(s))
  sync_ghostty(s)
  sync_kitty(s)
  sync_tmux()
end

local function prompt_size(font)
  vim.ui.input({ prompt = "Font size: ", default = tostring(M.get().size) }, function(input)
    local size = tonumber(input)
    if size then
      M.apply({ font = font, size = size })
    end
  end)
end

function M.pick_theme()
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local before = M.current_theme()
  local chosen = false

  local function preview()
    local entry = action_state.get_selected_entry()
    if entry then
      pcall(M.use, entry.value)
    end
  end

  pickers
    .new({}, {
      prompt_title = "Theme (Neovim + Ghostty + Kitty + tmux)",
      finder = finders.new_table({
        results = M.list(),
        entry_maker = function(t)
          local mark = t.name == M.get().theme and "● " or "  "
          return { value = t, display = mark .. t.name, ordinal = t.name }
        end,
      }),
      sorter = conf.generic_sorter({}),
      attach_mappings = function(bufnr)
        actions.move_selection_next:enhance({ post = preview })
        actions.move_selection_previous:enhance({ post = preview })
        actions.close:enhance({
          post = function()
            if not chosen and before then
              pcall(M.use, before)
            end
          end,
        })
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          chosen = true
          actions.close(bufnr)
          if entry then
            M.apply({ theme = entry.value.name })
          end
        end)
        return true
      end,
    })
    :find()
end

function M.pick_font()
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  pickers
    .new({}, {
      prompt_title = "Font (Ghostty + Kitty + GUI Neovim)",
      finder = finders.new_table({
        results = M.fonts(),
        entry_maker = function(font)
          local mark = font == M.get().font and "● " or "  "
          return { value = font, display = mark .. font, ordinal = font }
        end,
      }),
      sorter = conf.generic_sorter({}),
      attach_mappings = function(bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(bufnr)
          if entry then
            vim.schedule(function()
              prompt_size(entry.value)
            end)
          end
        end)
        return true
      end,
    })
    :find()
end

function M.info()
  local s = M.get()
  vim.notify(
    string.format("Theme: %s (nvim: %s)\nFont:  %s %dpt", s.theme, vim.g.colors_name or "?", s.font, s.size),
    vim.log.levels.INFO,
    { title = "Appearance" }
  )
end

function M.setup()
  set_guifont(M.get())

  vim.api.nvim_create_user_command("Theme", function(args)
    if args.args == "" then
      M.pick_theme()
    else
      M.apply({ theme = args.args })
    end
  end, {
    nargs = "?",
    desc = "Pick/set theme for Neovim + Ghostty + Kitty + tmux",
    complete = function()
      return vim.tbl_map(function(t)
        return t.name
      end, M.list())
    end,
  })

  vim.api.nvim_create_user_command("Font", function(args)
    if args.args == "" then
      M.pick_font()
    else
      prompt_size(args.args)
    end
  end, {
    nargs = "?",
    desc = "Pick/set font for Ghostty + Kitty + GUI Neovim",
    complete = function(lead)
      return vim.tbl_filter(function(f)
        return f:lower():find(lead:lower(), 1, true) ~= nil
      end, M.fonts())
    end,
  })

  vim.api.nvim_create_user_command("ThemeInfo", M.info, { desc = "Show current theme and font" })
end

return M
