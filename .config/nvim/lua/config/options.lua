local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.hidden = true
opt.updatetime = 300
opt.clipboard = "unnamedplus"
opt.wildmenu = true
opt.wildoptions = { "fuzzy", "pum" }
opt.wildmode = "noselect:lastused,full"
opt.path:append("**")
opt.completeopt = { "menu", "menuone", "noselect", "popup", "preview" }
opt.shortmess:append("c")
opt.showbreak = "↳\\"
opt.scrolloff = 4
opt.incsearch = true
opt.hlsearch = true

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.signcolumn = "yes"
opt.laststatus = 2
opt.showmode = false
opt.termguicolors = true
opt.winborder = "rounded"
opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50"

-- Mirror the current Vim setup on terminals that expose their background hint.
if vim.env.TERM_BACKGROUND == "light" or vim.env.TERM_BACKGROUND == "dark" then
  vim.o.background = vim.env.TERM_BACKGROUND
end

vim.filetype.add({
  extension = {
    mbt = "moonbit",
    cz = "brass",
  },
})
