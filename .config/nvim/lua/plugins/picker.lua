return {
  {
    "folke/snacks.nvim",
    lazy = true,
    priority = 1000,
    opts = {
      picker = {
        enabled = true,
        ui_select = true,
        hidden = true,
        ignored = false,
        layout = {
          layout = {
            height = 0.95,
            width = 0.7,
            min_width = 140,
          },
        },
        sources = {
          files = {
            cmd = "fd",
            args = {
              "--type",
              "f",
              "--hidden",
              "--exclude",
              ".git",
              "--exclude",
              "node_modules",
              "--exclude",
              "target",
              "--exclude",
              ".mooncakes",
              "--exclude",
              "build",
              "--exclude",
              ".obsidian",
            },
            win = {
              input = {
                keys = {
                  ["<CR>"] = { "edit_tab", mode = { "n", "i" } },
                },
              },
            },
          },
          grep = {
            hidden = true,
            cmd = "rg",
            regex = true,
            win = {
              input = {
                keys = {
                  ["<CR>"] = { "edit_tab", mode = { "n", "i" } },
                },
              },
            },
          },
        },
      },
    },
    keys = {
      {
        "<Leader>f",
        function() require("snacks").picker.files() end,
        desc = "Find files",
      },
      {
        "<Leader>/",
        function() require("snacks").picker.grep() end,
        desc = "Grep",
      },
      {
        "<Leader>b",
        function() require("snacks").picker.buffers() end,
        desc = "Buffers",
      },
    },
  },
}
