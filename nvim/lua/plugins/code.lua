-- Coding: syntax (Treesitter), language servers (LSP), completion, formatting.
return {
  -- Syntax highlighting and smart indent
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "go", "gomod", "gosum", "gotmpl", "lua", "rust", "html", "css", "javascript", "typescript",
        "sql", "json", "yaml", "toml", "bash", "markdown", "markdown_inline", "vim", "vimdoc",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Language servers: Mason installs them, Neovim's built-in LSP runs them
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", cmd = "Mason", opts = { ui = { border = "rounded" } } },
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.lsp.config("gopls", {
        settings = { gopls = { usePlaceholders = true, staticcheck = true, gofumpt = false,
                               analyses = { unusedparams = true } } },
      })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } } },
      })
      require("mason-lspconfig").setup({
        ensure_installed = { "gopls", "lua_ls", "rust_analyzer", "html", "cssls", "ts_ls" },
        automatic_enable = true,
      })

      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        severity_sort = true,
        float = { border = "rounded", source = true },
        signs = { text = {
          [vim.diagnostic.severity.ERROR] = " ", [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.INFO] = " ", [vim.diagnostic.severity.HINT] = "󰌵 ",
        } },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(l, r, desc) vim.keymap.set("n", l, r, { buffer = args.buf, desc = desc }) end
          map("gd", "<cmd>Telescope lsp_definitions<cr>", "Go to definition")
          map("<leader>gd", "<cmd>Telescope lsp_definitions<cr>", "Go to definition")
          map("<leader>gr", "<cmd>Telescope lsp_references<cr>", "References")
          map("<leader>gi", "<cmd>Telescope lsp_implementations<cr>", "Implementations")
          map("K", function() vim.lsp.buf.hover() end, "Hover docs")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
          map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
        end,
      })
    end,
  },

  -- Completion
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    opts = {
      keymap = {
        preset = "enter", -- Enter accepts
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        list = { selection = { preselect = true, auto_insert = false } },
      },
      signature = { enabled = true },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },

  -- Format on save (gofmt for Go)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    keys = { { "<leader>cf", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format" } },
    opts = {
      formatters_by_ft = { go = { "gofmt" } },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },

  -- Multi-cursor: Ctrl+n selects the word, Ctrl+n again adds the next match (like VS Code)
  {
    "mg979/vim-visual-multi",
    branch = "master",
    keys = { { "<C-n>", mode = { "n", "x" }, desc = "Add next match" } },
  },

  -- Small editing helpers: auto pairs, surround (sa/sd/sr), better text objects
  {
    "echasnovski/mini.nvim",
    event = "VeryLazy",
    config = function()
      require("mini.pairs").setup()
      -- Surround on gs… (gsa add, gsd delete, gsr replace), so s h / s v can be splits
      require("mini.surround").setup({
        mappings = { add = "gsa", delete = "gsd", replace = "gsr", find = "gsf",
                     find_left = "gsF", highlight = "gsh", update_n_lines = "gsn" },
      })
      require("mini.ai").setup()
    end,
  },
}
