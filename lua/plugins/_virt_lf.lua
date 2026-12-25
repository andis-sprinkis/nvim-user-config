local M = {
  "_virt_lf",
  enabled = vim.g.sys_reqr.lf,
  virtual = true,
  config = function()
    -- Opening the lf file manager in a floating terminal window.
    -- Adapted from https://github.com/is0n/fm-nvim (license: GPL-3.0).

    local api = vim.api
    local uc = api.nvim_create_user_command
    local ac = api.nvim_create_autocmd
    local augroup = vim.api.nvim_create_augroup("_virt_lf", { clear = true })
    local fn = vim.fn
    local cmd = vim.cmd

    uc(
      "Lf",
      function(option)
        local buf = api.nvim_create_buf(false, true)

        local win = api.nvim_open_win(
          buf,
          true,
          {
            style = "minimal",
            relative = "editor",
            width = api.nvim_get_option_value("columns", {}),
            height = api.nvim_get_option_value("lines", {}) - 1,
            col = 0,
            row = 0
          }
        )

        ac(
          "VimResized",
          {
            buffer = buf,
            callback = function()
              api.nvim_win_resize(win, api.nvim_get_option_value("columns", {}),
                api.nvim_get_option_value("lines", {}) - 1)
            end,
            group = augroup,
            desc = "TODO DESC (user)"
          }
        )

        local cache_sel_path = fn.stdpath("cache") .. "/lf_sel_path"

        fn.jobstart(
          { "lf", "-selection-path", cache_sel_path, (option.fargs[1] or ".") },
          {
            term = true,
            on_exit = function()
              api.nvim_win_close(win, true)
              api.nvim_buf_delete(buf, { force = true })

              if io.open(cache_sel_path, "r") ~= nil then
                for line in io.lines(cache_sel_path) do
                  cmd("edit " .. fn.fnameescape(line))
                end

                io.close(io.open(cache_sel_path, "r"))
                os.remove(cache_sel_path)
              end

              cmd.checktime()
            end,
          }
        )

        cmd.startinsert()

        api.nvim_set_option_value('winhl', "Normal:Normal", { win = win })
      end,
      {
        nargs = "?",
        complete = "dir",
        desc = "Open lf file manager in a floating terminal window (user)"
      }
    )
    --
  end,
  cmd = { "Lf" }
}

return M
