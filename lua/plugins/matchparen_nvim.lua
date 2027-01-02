local M = {
  'https://github.com/monkoose/matchparen.nvim',
  branch = 'main',
  commit = '87df7d1459c3376aaf5a67d116f0b293cc65ad13',
  config = function()
    require("matchparen").setup()

    local augroup = vim.api.nvim_create_augroup("matchparen_nvim_user", { clear = true })

    local function toggle_matchparen()
      if vim.b.largef then
        vim.cmd('MatchParenDisable')
      else
        vim.cmd('MatchParenEnable')
      end
    end

    vim.api.nvim_create_autocmd('BufEnter', {
      group = augroup,
      desc = 'Toggle matchparen on buffer enter (matchparen.nvim)',
      callback = toggle_matchparen,
    })

    vim.api.nvim_create_autocmd('User', {
      pattern = 'LargeFileUpdated',
      group = augroup,
      desc = 'Toggle matchparen when largef status updates (matchparen.nvim)',
      callback = function(args)
        if args.data and args.data.buf == vim.api.nvim_get_current_buf() then
          toggle_matchparen()
        end
      end,
    })
  end,
  event = 'VeryLazy'
}

return M
