local fn = vim.fn

local binaries = {
  cargo = "cargo",
  fzf = "fzf",
  lf = "lf",
  node = "node",
  npm = "npm",
  previewer = "previewer",
  rg = "rg",
  rustc = "rustc",
  tmux = "tmux",
  tree_sitter_cli = "tree-sitter",
}

local exec = {}
for key, bin in pairs(binaries) do
  exec[key] = fn.executable(bin) == 1
end

local has_rust = exec.rustc and exec.cargo

local sys_reqr = {
  cmp_rg = exec.rg,
  cmp_tmux = exec.tmux,
  fzf_lua = exec.fzf and exec.previewer,
  lsp_asm = has_rust,
  lsp_neocmake = has_rust,
  lsp_plugins = exec.node and exec.npm,
  nvim_treesitter = exec.tree_sitter_cli,
  previewer = exec.previewer,
  vim_doge = exec.node,
}

return {
  exec = exec,
  sys_reqr = sys_reqr,
}
