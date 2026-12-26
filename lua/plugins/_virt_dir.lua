local M = {
  "_virt_dir",
  enabled = true,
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
        vim.opt_local.buflisted = false
        cmd([[silent keeppatterns sort i | silent keeppatterns sort ,^.*[^/]$, ri]])
        api.nvim_buf_set_lines(args.buf, 0, 0, true, { "../" })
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
          'n', '<2-LeftMouse>', '<Plug>(nvim-dir-open)',
          { desc = "Open file or directory at mouse click (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        km(
          'n', '=', '<Plug>(nvim-dir-open)',
          { desc = "Open file or directory at cursor (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        km(
          'n', '-', '<Plug>(nvim-dir-up)',
          { desc = "Go up a directory (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        local function yank_path(relative)
          local dir = fn.fnamemodify(api.nvim_buf_get_name(0), ':p')
          local entry = api.nvim_get_current_line()
          local path = fn.fnamemodify(dir .. entry, ':p')
          local is_dir = path:sub(-1) == "/"

          if relative then
            path = vim.fs.relpath(fn.getcwd(-1, -1), path) or path
            if is_dir and path:sub(-1) ~= "/" then
              path = path .. "/"
            end
          end

          fn.setreg('+', path)
          fn.setreg('"', path)
          vim.notify("Copied: " .. path)
        end

        km(
          'n', 'y',
          function() yank_path(false) end,
          { desc = "Copy absolute path at cursor (_virt_dir)", silent = true, nowait = true, buffer = true }
        )

        km(
          'n', 'Y',
          function() yank_path(true) end,
          { desc = "Copy path relative to :cd (_virt_dir)", silent = true, nowait = true, buffer = true }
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
