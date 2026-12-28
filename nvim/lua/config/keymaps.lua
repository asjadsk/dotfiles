-- Core keymaps (no plugins needed). Plugin keymaps live next to each plugin.
-- These mirror the VS Code (VSCodeVim) keybindings so both editors feel the same.
local map = vim.keymap.set

-- ── Shift+Space replaces Esc and Ctrl+C ──────────────────
-- Shift+Space goes back to normal mode from any mode.
-- WezTerm sends Shift+Space as its own key code (CSI 32;2u) so Neovim can see it.
--
-- Safety net: Esc and Ctrl+C keep working until the FIRST Shift+Space arrives.
-- Only then are they switched off, so you can never get stuck in insert mode
-- if the terminal fails to deliver Shift+Space.
-- :EscOn turns Esc/Ctrl+C back on for this session.
local esc_locked = false
local function lock_esc()
  if esc_locked then return end
  esc_locked = true
  map({ "n", "i", "x", "s", "o", "c" }, "<Esc>", "<Nop>", { desc = "Disabled: use Shift+Space" })
  -- Ctrl+C stays free in normal mode, so it can still stop a stuck command.
  map({ "i", "x", "s", "o", "c" }, "<C-c>", "<Nop>", { desc = "Disabled: use Shift+Space" })
end
vim.api.nvim_create_user_command("EscOn", function()
  for _, m in ipairs({ "n", "i", "x", "s", "o", "c" }) do pcall(vim.keymap.del, m, "<Esc>") end
  for _, m in ipairs({ "i", "x", "s", "o", "c" }) do pcall(vim.keymap.del, m, "<C-c>") end
  esc_locked = true -- stay unlocked until restart
  vim.notify("Esc and Ctrl+C work again (until you restart Neovim)")
end, {})

local function shift_space(keys)
  return function()
    lock_esc()
    return keys
  end
end
map({ "i", "x", "s", "o" }, "<S-Space>", shift_space("<Esc>"), { expr = true, desc = "Back to normal mode" })
map("c", "<S-Space>", shift_space("<C-c>"), { expr = true, desc = "Cancel command line" }) -- cancel, don't run
map("t", "<S-Space>", shift_space("<C-\\><C-n>"), { expr = true, desc = "Leave terminal mode" })
map("n", "<S-Space>", function() lock_esc(); vim.cmd.nohlsearch() end, { desc = "Clear search highlight" })

-- ── Splits (same as VS Code: s h = side by side, s v = below) ──
map("n", "sh", "<cmd>vsplit<cr>", { desc = "Split to the side" })
map("n", "sv", "<cmd>split<cr>", { desc = "Split below" })
map("n", "sx", "<cmd>close<cr>", { desc = "Close split" })
map("n", "se", "<C-w>=", { desc = "Equalize splits" })
map("n", "so", "<cmd>only<cr>", { desc = "Only this split" })

-- Move between splits: Ctrl+h/j/k/l (VS Code) and Cmd+h/j/k/l.
-- WezTerm turns Cmd+h/j/k/l into Alt+h/j/k/l (<M-…>); <D-…> is Cmd in GUI clients.
for _, key in ipairs({ "h", "j", "k", "l" }) do
  local go = "<cmd>wincmd " .. key .. "<cr>"
  map("n", "<C-" .. key .. ">", go, { desc = "Go to split " .. key })
  for _, lhs in ipairs({ "<M-" .. key .. ">", "<D-" .. key .. ">" }) do
    map("n", lhs, go, { desc = "Go to split " .. key })
    map({ "i", "t" }, lhs, "<C-\\><C-n>" .. go, { desc = "Go to split " .. key })
  end
end

-- Resize splits with Ctrl+arrows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Taller" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Shorter" })
map("n", "<C-Left>", "<cmd>vertical resize -4<cr>", { desc = "Narrower" })
map("n", "<C-Right>", "<cmd>vertical resize +4<cr>", { desc = "Wider" })

-- ── Buffers (open files) ────────────────────────────────
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Close buffer" })
map("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end, { desc = "Close other buffers" })
map("n", "<leader><tab>", "<cmd>b#<cr>", { desc = "Last buffer" })

-- ── Everyday ────────────────────────────────────────────
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit split" })
map("n", "<leader>Q", "<cmd>qall<cr>", { desc = "Quit all" })

-- Keep the cursor centred when jumping
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Move selected lines up/down (Shift+J/K in visual mode, like VS Code)
map("x", "J", ":move '>+1<cr>gv=gv", { desc = "Move lines down", silent = true })
map("x", "K", ":move '<-2<cr>gv=gv", { desc = "Move lines up", silent = true })
map("x", "<", "<gv")
map("x", ">", ">gv")

-- Paste over a selection without losing what you copied
map("x", "p", '"_dP')

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- Cheat sheet
map("n", "<leader>?", function()
  vim.cmd("vsplit " .. vim.fn.stdpath("config") .. "/CHEATSHEET.md")
end, { desc = "Cheat sheet" })

-- ── Terminal at the bottom: Cmd+, toggles it (like VS Code) ──
-- It always starts in the project folder: the folder you ran `nvim` from,
-- remembered at startup, no matter which file or folder you open later.
local project_root = vim.fn.getcwd()
local term = { buf = nil, win = nil }
local function toggle_terminal()
  if term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win)
    term.win = nil
    return
  end
  vim.cmd("botright split")
  vim.api.nvim_win_set_height(0, math.floor(vim.o.lines * 0.3))
  term.win = vim.api.nvim_get_current_win()
  if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
    vim.api.nvim_win_set_buf(term.win, term.buf)
  else
    term.buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(term.win, term.buf)
    vim.fn.jobstart(vim.o.shell, {
      term = true,
      cwd = project_root,
      on_exit = function() term.buf = nil end, -- after `exit`, the next toggle starts a fresh shell
    })
  end
  vim.cmd.startinsert()
end
for _, lhs in ipairs({ "<M-,>", "<D-,>" }) do
  map({ "n", "i", "t" }, lhs, toggle_terminal, { desc = "Toggle terminal" })
end

-- Lazygit in a floating window (VS Code: space g g opens Source Control)
map("n", "<leader>gg", function()
  local buf = vim.api.nvim_create_buf(false, true)
  local w, h = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.85)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor", width = w, height = h,
    col = math.floor((vim.o.columns - w) / 2), row = math.floor((vim.o.lines - h) / 2),
    style = "minimal", border = "rounded",
  })
  vim.fn.jobstart("lazygit", {
    term = true,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
      if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
      vim.cmd("silent! checktime")
    end,
  })
  vim.cmd.startinsert()
end, { desc = "Lazygit" })
