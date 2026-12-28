local o = vim.opt

-- Look
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"          -- git/diagnostic signs never shift the text
o.termguicolors = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.showmode = false            -- lualine shows the mode
o.laststatus = 3              -- one statusline for all splits
o.pumheight = 12
o.fillchars = { eob = " " }   -- no ~ after the end of file
o.list = true
o.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
o.winborder = "rounded"       -- rounded borders on floating windows

-- Splits open where you expect
o.splitright = true
o.splitbelow = true

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.clipboard = "unnamedplus"   -- yank/paste use the macOS clipboard
o.mouse = "a"
o.undofile = true             -- undo survives closing the file
o.swapfile = false
o.confirm = true              -- ask instead of failing on :q with changes
o.inccommand = "split"        -- live preview of :s/// replacements

-- Speed
o.updatetime = 250
o.timeoutlen = 400

-- See changes made outside Neovim (e.g. by Claude) immediately
o.autoread = true
