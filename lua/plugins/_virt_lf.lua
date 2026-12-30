local env = require("env")

local M = {
  "_virt_lf",
  enabled = env.sys_reqr.lf,
  virtual = true,
  cmd = { "Lf" },
  config = function()
    -- Opening the lf file manager in a floating terminal window.
    -- Adapted from https://github.com/is0n/fm-nvim (license: GPL-3.0).

    local api = vim.api
    local fn = vim.fn
    local cmd = vim.cmd
    local augroup = api.nvim_create_augroup("_virt_lf", { clear = true })

    local function get_win_opts()
      return {
        style = "minimal",
        relative = "editor",
        width = api.nvim_get_option_value("columns", {}),
        height = api.nvim_get_option_value("lines", {}) - 1,
        col = 0,
        row = 0,
      }
    end

    local function get_target_path(arg)
      if arg and arg ~= "" then
        return arg
      end

      local current_file = api.nvim_buf_get_name(0)
      if current_file ~= "" and vim.uv.fs_stat(current_file) then
        return current_file
      end

      return "."
    end

    api.nvim_create_user_command(
      "Lf",
      function(option)
        local target = get_target_path(option.fargs[1])
        local buf = api.nvim_create_buf(false, true)
        local win = api.nvim_open_win(buf, true, get_win_opts())

        api.nvim_set_option_value("winhl", "Normal:Normal", { win = win })

        api.nvim_create_autocmd("VimResized", {
          group = augroup,
          buffer = buf,
          desc = "Resize lf floating window on editor resize (user)",
          callback = function()
            if api.nvim_win_is_valid(win) then
              api.nvim_win_set_config(win, get_win_opts())
            end
          end,
        })

        local cache_sel_path = fn.stdpath("cache") .. "/lf_sel_path"

        fn.jobstart(
          { "lf", "-selection-path", cache_sel_path, target },
          {
            term = true,
            on_exit = function()
              if api.nvim_win_is_valid(win) then
                api.nvim_win_close(win, true)
              end
              if api.nvim_buf_is_valid(buf) then
                api.nvim_buf_delete(buf, { force = true })
              end

              local f = io.open(cache_sel_path, "r")
              if f then
                for line in f:lines() do
                  if line ~= "" then
                    cmd.edit(fn.fnameescape(line))
                  end
                end
                f:close()
                os.remove(cache_sel_path)
              end

              cmd.checktime()
            end,
          }
        )

        cmd.startinsert()
      end,
      {
        nargs = "?",
        complete = "file",
        desc = "Open lf file manager in a floating terminal window (user)",
      }
    )
  end,
}

return M
