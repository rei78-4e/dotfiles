return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,
    config = function()
      require("catppuccin").setup({
        flavour = "macchiato",
        transparent_background = false,
      })

      local function apply_scheme()
        local name = vim.o.background == "dark" and "catppuccin-macchiato" or "catppuccin-latte"
        vim.cmd.colorscheme(name)
        require("config.statusline").apply_highlights()
      end

      local group = vim.api.nvim_create_augroup("config_colorscheme", { clear = true })
      vim.api.nvim_create_autocmd("OptionSet", {
        group = group,
        pattern = "background",
        callback = apply_scheme,
      })

      apply_scheme()
    end,
  },
}
