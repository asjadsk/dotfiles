-- ~/.config/nvim/init.lua
-- Leader must be set before plugins load so their mappings use it.
-- Leader is Space. Shift+Space works too: the terminal sends a plain space for it.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy") -- plugins (lua/plugins/*.lua)
