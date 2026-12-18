local M = {}

local mode_names = {
  n = "NORMAL",
  i = "INSERT",
  R = "REPLACE",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  c = "COMMAND",
  t = "TERMINAL",
  s = "S-LINE",
  S = "S-BLOCK",
}

local mode_pairs = {
  n = { light = "#8839ef", dark = "#c6a0f6" },
  i = { light = "#40a02b", dark = "#a6da95" },
  R = { light = "#d20f39", dark = "#ed8796" },
  v = { light = "#df8e1d", dark = "#eed49f" },
  V = { light = "#df8e1d", dark = "#eed49f" },
}

local function update_branch()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then
    dir = vim.fn.getcwd()
  end
  local out = vim.fn.system({ "git", "-C", dir, "branch", "--show-current" })
  if vim.v.shell_error == 0 then
    vim.b.git_branch = vim.trim(out)
  else
    vim.b.git_branch = ""
  end
end

local function apply_mode_highlight()
  local bg = vim.o.background == "dark" and "dark" or "light"
  local mode = vim.api.nvim_get_mode().mode
  local pair = mode_pairs[mode:sub(1, 1)] or { light = "#7287fd", dark = "#b7bdf8" }
  vim.api.nvim_set_hl(0, "StlMode", { fg = "#24273a", bg = pair[bg], bold = true })
end

function M.apply_highlights()
  local hl = vim.api.nvim_set_hl
  if vim.o.background == "dark" then
    hl(0, "StatusLine", { fg = "#a5adcb", bg = "NONE" })
    hl(0, "StlBar", { fg = "#a5adcb", bg = "NONE" })
    hl(0, "StlFile", { fg = "#cad3f5", bg = "#363a4f", bold = true })
    hl(0, "StlDir", { fg = "#a5adcb", bg = "#1e2030" })
    hl(0, "SignColumn", { bg = "NONE" })
    hl(0, "LineNr", { fg = "#6e738d", bg = "NONE" })
    hl(0, "CursorLineNr", { fg = "#cad3f5", bg = "NONE", bold = true })
    hl(0, "GitSignsAddNr", { fg = "#a6da95", bg = "NONE" })
    hl(0, "GitSignsChangeNr", { fg = "#eed49f", bg = "NONE" })
    hl(0, "GitSignsDeleteNr", { fg = "#ed8796", bg = "NONE" })
  else
    hl(0, "StatusLine", { fg = "#8c8fa1", bg = "NONE" })
    hl(0, "StlBar", { fg = "#8c8fa1", bg = "NONE" })
    hl(0, "StlFile", { fg = "#4c4f69", bg = "#ccd0da", bold = true })
    hl(0, "StlDir", { fg = "#6c6f85", bg = "#e6e9ef" })
    hl(0, "SignColumn", { bg = "NONE" })
    hl(0, "LineNr", { fg = "#9ca0b0", bg = "NONE" })
    hl(0, "CursorLineNr", { fg = "#4c4f69", bg = "NONE", bold = true })
    hl(0, "GitSignsAddNr", { fg = "#40a02b", bg = "NONE" })
    hl(0, "GitSignsChangeNr", { fg = "#df8e1d", bg = "NONE" })
    hl(0, "GitSignsDeleteNr", { fg = "#d20f39", bg = "NONE" })
  end
  apply_mode_highlight()
end

function _G.StlMode()
  local mode = vim.api.nvim_get_mode().mode
  return mode_names[mode] or mode
end

function _G.StlBranch()
  local branch = vim.b.git_branch or ""
  return branch == "" and "" or " " .. branch
end

function _G.StlFile()
  local name = vim.fn.expand("%:t")
  return name == "" and "[No Name]" or name
end

function _G.StlDir()
  local dir = vim.fn.expand("%:p:h:t")
  return dir == "" and "" or dir
end

function _G.StlFiletype()
  return vim.bo.filetype
end

function M.setup()
  vim.o.statusline = table.concat({
    "%#StlMode# %{v:lua.StlMode()}",
    "%#StlBar# %p%% %l:%c%=",
    "%{v:lua.StlBranch()}",
    "%#StlFile# %{v:lua.StlFile()}%m%r",
    "%#StlDir# %{v:lua.StlDir()}",
    "%#StlBar# %{v:lua.StlFiletype()} ",
  }, " ")

  local group = vim.api.nvim_create_augroup("config_statusline", { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "FocusGained" }, {
    group = group,
    pattern = "*",
    callback = update_branch,
  })
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = group,
    pattern = "*",
    callback = apply_mode_highlight,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    pattern = "*",
    callback = M.apply_highlights,
  })
end

return M
