local M = {
  'https://github.com/monkoose/matchparen.nvim',
  branch = 'main',
  commit = '87df7d1459c3376aaf5a67d116f0b293cc65ad13',
  config = function()
    require("matchparen").setup()

    local augroup = vim.api.nvim_create_augroup("matchparen_nvim_user", { clear = true })

    vim.api.nvim_create_autocmd(
      'BufRead',
      {
        callback = function()
          if vim.b.largef then
            vim.cmd("MatchParenDisable")
          else
            vim.cmd("MatchParenEnable")
          end
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )
  end,
  event = 'VeryLazy'
}

return M
