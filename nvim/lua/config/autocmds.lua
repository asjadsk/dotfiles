local group = vim.api.nvim_create_augroup("user", { clear = true })
local au = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

-- ── Live reload: show edits made outside Neovim (e.g. by Claude) ──
-- Check on focus/enter and also every second, so changes appear without touching anything.
au({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  callback = function()
    if vim.fn.mode() ~= "c" then vim.cmd("silent! checktime") end
  end,
})
local timer = vim.uv.new_timer()
timer:start(1000, 1000, vim.schedule_wrap(function()
  if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
    vim.cmd("silent! checktime")
  end
end))
au("FileChangedShellPost", {
  callback = function(args)
    vim.notify("Reloaded " .. vim.fn.fnamemodify(args.file, ":~:."), vim.log.levels.INFO)
  end,
})

-- Flash the text you just yanked
au("TextYankPost", { callback = function() vim.hl.on_yank({ timeout = 150 }) end })

-- Reopen files where you left off
au("BufReadPost", {
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines then pcall(vim.api.nvim_win_set_cursor, 0, mark) end
  end,
})

-- Keep splits equal when the terminal is resized
au("VimResized", { command = "tabdo wincmd =" })

-- Go uses real tabs, shown 4 wide
au("FileType", {
  pattern = { "go", "gomod" },
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

-- Close helper windows with q
au("FileType", {
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify" },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, silent = true })
  end,
})
