-- Moving between files and folders, four ways:
--   <leader>e      file tree on the left (Neo-tree)
--   -              edit the current folder like a text file (Oil)
--   <leader>ff …   fuzzy find files / text / buffers (Telescope)
--   <leader>1..4   jump straight to pinned files (Harpoon)
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim", "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "File tree" },
      { "<leader>ge", "<cmd>Neotree float git_status<cr>", desc = "Changed files" },
    },
    opts = {
      close_if_last_window = true,
      window = {
        width = 32,
        -- Same keys as the VS Code explorer
        mappings = {
          ["a"] = { "add", config = { show_path = "relative" } }, -- new file (end with / for a folder)
          ["r"] = "rename",
          ["d"] = "delete",
          ["c"] = "copy_to_clipboard",
          ["x"] = "cut_to_clipboard",
          ["p"] = "paste_from_clipboard",
          ["s"] = "open_vsplit",  -- open to the side
          ["S"] = "open_split",   -- open below
          ["<cr>"] = "open",      -- file: open · folder: expand/collapse
        },
      },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true, -- new files (e.g. created by Claude) appear instantly
        filtered_items = { visible = true, hide_dotfiles = false, hide_gitignored = false,
                           never_show = { ".DS_Store" } },
      },
    },
  },

  {
    "stevearc/oil.nvim",
    lazy = false, -- so `nvim .` opens Oil
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = { { "-", "<cmd>Oil<cr>", desc = "Open parent folder" } },
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
      keymaps = { ["q"] = "actions.close" },
    },
  },

  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<leader><space>", "<cmd>Telescope find_files<cr>", desc = "Find file" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Text in project" },
      { "<leader>sg", "<cmd>Telescope live_grep<cr>", desc = "Search in files" },
      { "<leader>,", "<cmd>Telescope buffers sort_mru=true<cr>", desc = "All open files" },
      { "<leader>cs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Go to symbol" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Word under cursor" },
      { "<leader>fb", "<cmd>Telescope buffers sort_mru=true<cr>", desc = "Open buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles cwd_only=true<cr>", desc = "Recent files" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Symbols in file" },
      { "<leader>fd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help" },
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
      { "<leader>f.", "<cmd>Telescope resume<cr>", desc = "Resume last search" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          prompt_prefix = "   ",
          selection_caret = " ",
          sorting_strategy = "ascending",
          layout_config = { prompt_position = "top", width = 0.9, height = 0.85 },
          file_ignore_patterns = { "%.git/", "node_modules/" },
          mappings = {
            i = { ["<C-j>"] = "move_selection_next", ["<C-k>"] = "move_selection_previous",
                  ["<S-Space>"] = "close" },
            n = { ["<S-Space>"] = "close" },
          },
        },
        pickers = {
          find_files = { hidden = true, find_command = { "fd", "--type", "f", "--hidden", "--exclude", ".git" } },
        },
      })
      pcall(telescope.load_extension, "fzf")
    end,
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = function()
      local h = function() return require("harpoon") end
      local keys = {
        { "<leader>ha", function() h():list():add() end, desc = "Pin this file" },
        { "<leader>hh", function() h().ui:toggle_quick_menu(h():list()) end, desc = "Pinned files" },
      }
      for i = 1, 4 do
        table.insert(keys, { "<leader>" .. i, function() h():list():select(i) end, desc = "Pinned file " .. i })
      end
      return keys
    end,
    config = function() require("harpoon"):setup() end,
  },
}
