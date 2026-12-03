require("config") -- leader, options, autocmds, user commands
require("plugins") -- vim.pack plugin install + setup
require("config.mappings") -- personal keymaps last, so they win over plugin defaults
