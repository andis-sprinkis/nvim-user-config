local M = {
  "_virt_dir",
  enabled = true,
  virtual = true,
  lazy = false,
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

    local yank_relative = false

    _G._virt_dir_yank_op = function()
      local start_line = fn.line("'[")
      local end_line = fn.line("']")
      if start_line > end_line then
        start_line, end_line = end_line, start_line
      end

      local dir = fn.fnamemodify(api.nvim_buf_get_name(0), ':p')
      local entries = api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
      local paths = {}

      for _, entry in ipairs(entries) do
        if entry ~= "" then
          local path = fn.fnamemodify(dir .. entry, ':p')
          local is_dir = path:sub(-1) == "/"

          if yank_relative then
            path = vim.fs.relpath(fn.getcwd(-1, -1), path) or path
            if is_dir and path:sub(-1) ~= "/" then
              path = path .. "/"
            end
          end

          table.insert(paths, path)
        end
      end

      if #paths == 0 then
        return
      end

      local result = table.concat(paths, "\n")
      fn.setreg('+', result)
      fn.setreg('"', result)

      if #paths == 1 then
        vim.notify("Copied: " .. result)
      else
        local kind = yank_relative and "relative paths" or "absolute paths"
        vim.notify(#paths .. " lines yanked (" .. kind .. ")")
      end
    end

    local function start_yank_op(relative)
      yank_relative = relative
      vim.go.operatorfunc = "v:lua._virt_dir_yank_op"
      return "g@"
    end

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

        km(
          { 'n', 'x' }, 'y',
          function() return start_yank_op(false) end,
          { expr = true, desc = "Copy absolute path(s) (_virt_dir)", silent = true, buffer = true }
        )

        km(
          'n', 'yy',
          function() return start_yank_op(false) .. "_" end,
          { expr = true, desc = "Copy current line absolute path (_virt_dir)", silent = true, buffer = true }
        )

        km(
          { 'n', 'x' }, 'Y',
          function() return start_yank_op(true) end,
          { expr = true, desc = "Copy relative path(s) (_virt_dir)", silent = true, buffer = true }
        )

        km(
          'n', 'YY',
          function() return start_yank_op(true) .. "_" end,
          { expr = true, desc = "Copy current line relative path (_virt_dir)", silent = true, buffer = true }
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
