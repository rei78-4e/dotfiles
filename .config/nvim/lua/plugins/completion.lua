return {
  {
    "saghen/blink.cmp",
    lazy = false,
    version = "*",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
      },
      appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = "mono",
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          snippets = {
            opts = {
              filter_snippets = function(_, file)
                return not (file:match("friendly.snippets") and file:match("global%.json$"))
              end,
            },
          },
        },
      },
      completion = {
        list = {
          selection = {
            preselect = function(_)
              return vim.bo.filetype ~= "astro"
            end,
            auto_insert = function(_)
              return vim.bo.filetype ~= "astro"
            end,
          },
        },
      },
    },
    config = function(_, opts)
      require("blink.cmp").setup(opts)
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })
    end,
  },
}
