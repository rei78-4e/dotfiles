-- Table-driven LSP auto-configuration, mirroring the Vim setup.
local catalog = {
  {
    name = "clangd",
    cmd = { "clangd", "--background-index" },
    filetypes = { "c", "cpp", "objc", "objcpp" },
    root = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
  },
  {
    name = "rust-analyzer",
    cmd = { "rust-analyzer" },
    filetypes = { "rust" },
    root = { "Cargo.toml", "rust-project.json", ".git" },
  },
  {
    name = "gopls",
    cmd = { "gopls" },
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    root = { "go.work", "go.mod", ".git" },
  },
  {
    name = "zls",
    cmd = { "zls" },
    filetypes = { "zig" },
    root = { "build.zig", "build.zig.zon", ".git" },
  },
  {
    name = "basedpyright",
    cmd = { "basedpyright-langserver", "--stdio" },
    filetypes = { "python" },
    root = { "pyproject.toml", "pyrightconfig.json", "setup.py", "requirements.txt", "setup.cfg", ".git" },
  },
  {
    name = "pyright",
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    root = { "pyproject.toml", "pyrightconfig.json", "setup.py", "requirements.txt", "setup.cfg", ".git" },
  },
  {
    name = "typescript-ls",
    cmd = { "typescript-language-server", "--stdio" },
    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
    root = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
  },
  {
    name = "biome",
    cmd = { "biome", "lsp-proxy" },
    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc" },
    root = { "biome.json", "biome.jsonc", "package.json", ".git" },
  },
  {
    name = "astro-ls",
    cmd = { "astro-ls", "--stdio" },
    filetypes = { "astro" },
    root = { "astro.config.mjs", "astro.config.ts", "package.json", ".git" },
  },
  {
    name = "html-ls",
    cmd = { "vscode-html-language-server", "--stdio" },
    filetypes = { "html" },
    root = { "package.json", ".git" },
  },
  {
    name = "css-ls",
    cmd = { "vscode-css-language-server", "--stdio" },
    filetypes = { "css", "scss", "less" },
    root = { "package.json", ".git" },
  },
  {
    name = "emmet-ls",
    cmd = { "emmet-ls" },
    filetypes = { "html", "css", "scss", "sass", "less", "javascriptreact", "typescriptreact", "astro" },
    root = { "package.json", ".git" },
  },
  {
    name = "lua-ls",
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root = { ".luarc.json", ".luarc.jsonc", ".stylua.toml", ".git" },
  },
  {
    name = "luau-lsp",
    cmd = { "luau-lsp", "lsp" },
    filetypes = { "luau" },
    root = { ".luaurc", "selene.toml", ".git" },
  },
  {
    name = "nil",
    cmd = { "nil" },
    filetypes = { "nix" },
    root = { "flake.nix", "default.nix", ".git" },
  },
  {
    name = "tinymist",
    cmd = { "tinymist" },
    filetypes = { "typst" },
    root = { "typst.toml", ".git" },
  },
  {
    name = "ocamllsp",
    cmd = { "ocamllsp" },
    filetypes = { "ocaml", "ocamlinterface", "ocamllex", "menhir", "dune" },
    root = { "dune-project", "opam", ".git" },
  },
  {
    name = "gleam",
    cmd = { "gleam", "lsp" },
    filetypes = { "gleam" },
    root = { "gleam.toml", ".git" },
  },
  {
    name = "tombi",
    cmd = { "tombi", "lsp" },
    filetypes = { "toml" },
    root = { "tombi.toml", "pyproject.toml", "Cargo.toml", ".git" },
  },
  {
    name = "taplo",
    cmd = { "taplo", "lsp", "stdio" },
    filetypes = { "toml" },
    root = { ".taplo.toml", "taplo.toml", ".git" },
  },
  {
    name = "moonbit-lsp",
    cmd = { "moonbit-lsp" },
    filetypes = { "moonbit" },
    root = { "moon.mod.json", "moon.pkg.json", ".git" },
  },
  {
    name = "brass-czpm",
    cmd = { "czpm", "lsp" },
    filetypes = { "brass" },
    root = { "package.toml", ".git" },
  },
  {
    name = "brass-czls",
    cmd = { "czls" },
    filetypes = { "brass" },
    root = { "package.toml", ".git" },
  },
  {
    name = "bash-ls",
    cmd = { "bash-language-server", "start" },
    filetypes = { "sh", "bash", "zsh" },
    root = { ".git" },
  },
  {
    name = "yaml-ls",
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = { "yaml" },
    root = { ".git" },
  },
  {
    name = "json-ls",
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },
    root = { "package.json", "tsconfig.json", ".git" },
  },
  {
    name = "vim-ls",
    cmd = { "vim-language-server", "--stdio" },
    filetypes = { "vim" },
    root = { ".git" },
  },
}

local function make_root_dir(markers)
  return function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, markers)
    if not root then
      local name = vim.api.nvim_buf_get_name(bufnr)
      root = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
    end
    on_dir(root)
  end
end

local available = {}
for _, spec in ipairs(catalog) do
  if vim.fn.executable(spec.cmd[1]) == 1 then
    vim.lsp.config(spec.name, {
      cmd = spec.cmd,
      filetypes = spec.filetypes,
      root_dir = make_root_dir(spec.root),
    })
    table.insert(available, spec.name)
  end
end
vim.lsp.enable(available)

vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = {
    overflow = "wrap",
  },
  update_in_insert = false,
  severity_sort = true,
  signs = true,
  underline = true,
  float = {
    border = "rounded",
    source = true,
  },
})

local group = vim.api.nvim_create_augroup("config_lsp", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(args)
    local opts = { buffer = args.buf, silent = true }
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, opts)
    vim.keymap.set("n", "[d", function()
      vim.diagnostic.jump({ count = -1, wrap = true })
    end, opts)
    vim.keymap.set("n", "]d", function()
      vim.diagnostic.jump({ count = 1, wrap = true })
    end, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>F", function()
      vim.lsp.buf.format({ async = true })
    end, opts)
  end,
})

return {}
