local M = {
  enabled = false,
  'https://github.com/justinmk/vim-dirvish',
  branch = 'master',
  commit = '4cbf39ce024c57f700c4d5502cc172ea91d69360',
  config = function()
    local km = vim.keymap.set
    local ac = vim.api.nvim_create_autocmd
    local augroup = vim.api.nvim_create_augroup("vim_dirvish_user", { clear = true })

    function _G.dirvish_mode()
      vim.cmd [[sort i | sort ,^.*[^/]$, ri]]
      vim.fn.appendbufline(vim.fn.bufnr("%"), 0, vim.fn.expand("%:p") .. "../")
      vim.cmd [[2]]
    end

    vim.g.dirvish_mode = ':lua _G.dirvish_mode()'

    vim.keymap.del('n', '-')

    km('n', '<leader>-', '<Plug>(dirvish_up)', { desc = "Show file directory (vim-dirvish)" })
    km('n', '<leader>c', function() vim.cmd.Dirvish(vim.fn.getcwd()) end,
      { desc = "Go to current working directory (vim-dirvish)", silent = true, nowait = true })

    ac(
      'FileType',
      {
        pattern = 'dirvish',
        callback = function()
          -- Workaround for https://github.com/justinmk/vim-dirvish/issues/257
          local listchars = vim.opt.listchars:get()
          listchars.precedes = nil
          vim.opt_local.listchars = listchars

          km('n', '=', ':call dirvish#open("edit", 0)<CR>',
            { desc = "Open file at cursor (vim-dirvish)", silent = true, nowait = true, buffer = true })

          km('n', '-', '<Plug>(dirvish_up)',
            { desc = "Go up a directory (vim-dirvish)", silent = true, nowait = true, buffer = true })

          km('n', '/', '/\\c\\ze[^/]*[/]\\=$<Home><Right><Right>',
            { desc = "Search forward (vim-dirvish)", buffer = true })

          km('n', '?', '?\\c\\ze[^/]*[/]\\=$<Home><Right><Right>',
            { desc = "Search backward (vim-dirvish)", buffer = true })
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    local has_stdin = false

    ac(
      'StdinReadPre',
      {
        callback = function()
          has_stdin = true
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      'UIEnter',
      {
        callback = function()
          if
              has_stdin
              or vim.fn.argc() > 0
              or vim.tbl_contains(
                vim.v.argv,
                function(v) return v:sub(1, 1) == "+" end,
                { predicate = true }
              )
          then
            return
          end

          vim.cmd.Dirvish()
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )
  end,
  lazy = false,
  priority = 900
}

return M
