-- Look and feel: theme matches WezTerm (Catppuccin Mocha) and keeps its glass background.
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true, -- let WezTerm's blur show through
      integrations = {
        blink_cmp = true, gitsigns = true, neotree = true, telescope = { enabled = true },
        which_key = true, harpoon = true, mason = true, fidget = true, diffview = true,
        native_lsp = { enabled = true },
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "catppuccin",
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { { "filename", path = 1 }, "diagnostics" },
        lualine_x = { "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- Press <leader> and wait: a menu shows every mapping
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>s", group = "search" },
        { "<leader>d", group = "debug" },
        { "s", group = "split" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "harpoon" },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
      },
    },
  },

  -- LSP progress in the corner
  { "j-hui/fidget.nvim", event = "LspAttach", opts = {} },

  -- Indent guides
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = "BufReadPost",
    opts = { indent = { char = "│" }, scope = { enabled = true, show_start = false, show_end = false } },
  },
}
