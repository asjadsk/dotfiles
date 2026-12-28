-- Git: see every change (yours or Claude's) as it happens.
--   Gutter signs show added/changed/removed lines live.
--   <leader>gv  side-by-side diff of everything changed
--   <leader>gg  lazygit in a floating window (see config/keymaps.lua)
return {
  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    opts = {
      signs = {
        add = { text = "▎" }, change = { text = "▎" }, delete = { text = "" },
        topdelete = { text = "" }, changedelete = { text = "▎" }, untracked = { text = "▎" },
      },
      current_line_blame = false,
      on_attach = function(buf)
        local gs = require("gitsigns")
        local map = function(l, r, desc) vim.keymap.set("n", l, r, { buffer = buf, desc = desc }) end
        map("]h", function() gs.nav_hunk("next") end, "Next change")
        map("[h", function() gs.nav_hunk("prev") end, "Previous change")
        map("<leader>gp", gs.preview_hunk_inline, "Preview change")
        map("<leader>gu", gs.reset_hunk, "Undo this change")
        map("<leader>gs", gs.stage_hunk, "Stage this change")
        map("<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
        map("<leader>gB", gs.toggle_current_line_blame, "Toggle inline blame")
      end,
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "View all changes (diff)" },
      { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "Close diff" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Project history" },
    },
    opts = {},
  },

}
