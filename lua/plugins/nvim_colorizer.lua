local M = {
  'https://github.com/catgoose/nvim-colorizer.lua',
  branch = 'master',
  commit = '72a05f62c52241bc7441c820eb53946f92b2e6a4',
  event = "VeryLazy",
  config = function()
    require("colorizer").setup {
      lazy_load = true,
      names_opts = {
        uppercase = true
      },
      user_default_options = {
        css = true,
        css_fn = true,
        mode = "virtualtext"
      }
    }

    local augroup = vim.api.nvim_create_augroup("nvim_colorizer_user", { clear = true })

    local ac = vim.api.nvim_create_autocmd

    ac('User', {
      pattern = 'LargeFileUpdated',
      group = augroup,
      desc = 'Detach nvim-colorizer from large buffer (nvim-colorizer)',
      callback = function(args)
        local buf = args.data.buf
        if vim.b[buf].largef then
          require('colorizer').detach_from_buffer(buf)
        end
      end,
    })
  end
}

return M
