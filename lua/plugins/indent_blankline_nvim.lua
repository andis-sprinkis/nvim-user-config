local M = {
  'https://github.com/lukas-reineke/indent-blankline.nvim',
  branch = 'master',
  commit = '241f445e6b6e71880a5c535d450e36d9e85c9f61',
  config = function()
    require "ibl".setup({
      indent = { char = '│' },
    })
    local hooks = require "ibl.hooks"
    hooks.register(hooks.type.ACTIVE, function(bufnr)
      return not vim.b[bufnr].largef
    end)
  end,
  dependencies = {
    'https://github.com/nvim-treesitter/nvim-treesitter',
  }
}

return M
