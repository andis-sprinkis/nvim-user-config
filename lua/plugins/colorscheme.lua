local M = {
  'https://github.com/Mofiqul/vscode.nvim',
  branch = 'main',
  commit = 'a2aee499c7276228956eee6313b60639ea37a741',
  config = function()
    local colorscheme_vscode = require('vscode')

    local c = require('vscode.colors').get_colors()

    colorscheme_vscode.setup({
      italic_comments = true,
      group_overrides = {
        -- TODO: dynamic override per light & dark theme
        Pmenu = { bg = c.d_black_40 },
        NormalFloat = { bg = c.d_black_40 }
      }
    })
    colorscheme_vscode.load()
  end,
  lazy = false,
  priority = 1000
}

return M
