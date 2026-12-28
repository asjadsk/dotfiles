-- Debugging, with the same keys as VS Code:
--   space d a  start (pick a config)     space d b  toggle breakpoint
--   space d c  continue                  space d o  step over
--   space d e  evaluate under cursor     space d t  stop
-- Extra: space d i step into · space d O step out · space d u debug panels
-- Go debugging uses Delve (installed by Mason).
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "leoluz/nvim-dap-go",
    },
    keys = {
      { "<leader>da", function() require("dap").continue() end, desc = "Start / pick config" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Stop" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Evaluate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug panels" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      require("dap-go").setup()
      -- Open the panels when debugging starts, close them when it ends
      dap.listeners.after.event_initialized.dapui = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui = function() dapui.close() end
      dap.listeners.before.event_exited.dapui = function() dapui.close() end

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "Visual" })
    end,
  },
}
