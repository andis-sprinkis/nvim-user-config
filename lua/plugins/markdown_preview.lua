local env = require("env")

local M = {
  'https://github.com/iamcco/markdown-preview.nvim',
  branch = 'master',
  commit = 'a923f5fc5ba36a3b17e289dc35dc17f66d0548ee',
  enabled = env.sys_reqr.markdown_preview,
  config = function ()
    vim.g.mkdp_page_title = '${name} (Markdown preview)'
  end,
  build = function() vim.fn["mkdp#util#install"]() end,
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  ft = { 'markdown' },
}

return M
