local M = {
  "_virt_dir",
  enabled = false,
  virtual = true,
  lazy = false,
  priority = 900,
  config = function()
    local api = vim.api
    local ac = api.nvim_create_autocmd
    local augroup = api.nvim_create_augroup("_virt_dir", { clear = true })
    local cmd = vim.cmd
    local fn = vim.fn
    local km = vim.keymap.set

    -- 1. Global keymaps
    km(
      'n', '<leader>-', '<Plug>(nvim-dir-up)',
      { desc = "Show file directory (_virt_dir)", silent = true, nowait = true }
    )

    -- 2. Custom listing format (case-insensitive sort, directories first, prepend `../`)
    ac('User', {
      group = augroup,
      pattern = 'DirReadPost',
      callback = function(args)
        cmd([[silent keeppatterns sort i | silent keeppatterns sort ,^.*[^/]$, ri]])
        api.nvim_buf_set_lines(args.buf, 0, 0, true, { "../" })

        vim.defer_fn(
          function()
            if
              api.nvim_buf_is_valid(args.buf)
                and api.nvim_get_current_buf() == args.buf
                and api.nvim_buf_line_count(args.buf) >= 2
            then
              api.nvim_win_set_cursor(0, { 2, 0 })
            end
          end,
          10
        )
      end,
      desc = "Sort entries, prepend ../, and set initial cursor (_virt_dir)",
    })

    -- 3. Buffer-local options and mappings for `filetype=directory`
    ac('FileType', {
      group = augroup,
      pattern = 'directory',
      callback = function()
        km(
          'n', '<CR>', '<Plug>(nvim-dir-open)',
          { desc = "Open file or directory at cursor (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        km(
          'n', '=', '<Plug>(nvim-dir-open)',
          { desc = "Open file or directory at cursor (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        km(
          'n', '-', '<Plug>(nvim-dir-up)',
          { desc = "Go up a directory (_virt_dir)", silent = true, nowait = true, buffer = true }
        )
      end,
      desc = "Configure buffer-local mappings (_virt_dir)",
    })

    -- 4. Open current working directory on empty startup
    local has_stdin = false

    ac('StdinReadPre', {
      group = augroup,
      callback = function() has_stdin = true end,
      desc = "Track stdin input before UIEnter (_virt_dir)",
    })

    ac('UIEnter', {
      group = augroup,
      callback = function()
        if
          has_stdin
            or fn.argc() > 0
            or vim.tbl_contains(vim.v.argv, function(v) return v:sub(1, 1) == "+" end,
          { predicate = true }
        )
        then
          return
        end

        cmd.edit(fn.fnameescape(fn.getcwd()))
      end,
      desc = "Open CWD when starting Neovim with no arguments (_virt_dir)",
    })
  end,
}

return M
