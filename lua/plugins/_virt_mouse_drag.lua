return {
  "_virt_mouse_drag",
  virtual = true,
  event = "VeryLazy",
  config = function()
    local api = vim.api
    local km = vim.keymap.set
    local o = vim.o

    local v_speed = 1.0 -- Vertical scroll multiplier (e.g. 0.5 = half speed, 2.0 = double speed)
    local h_speed = 2.0 -- Horizontal scroll multiplier (2.0 compensates for character aspect ratio)

    local drag_start = nil
    local prev_opts = nil

    -- Centralized cleanup to restore options and reset drag state
    local function stop_drag()
      if prev_opts then
        if drag_start and api.nvim_win_is_valid(drag_start.winid) then
          vim.wo[drag_start.winid].virtualedit = prev_opts.virtualedit
          vim.wo[drag_start.winid].scrolloff = prev_opts.scrolloff
        end
        o.sidescroll = prev_opts.sidescroll
        o.sidescrolloff = prev_opts.sidescrolloff
      end

      drag_start = nil
      prev_opts = nil
    end

    -- Block multi-click middle mouse pastes and drags
    local multi_clicks = {
      "<2-MiddleMouse>", "<2-MiddleDrag>", "<2-MiddleRelease>",
      "<3-MiddleMouse>", "<3-MiddleDrag>", "<3-MiddleRelease>",
      "<4-MiddleMouse>", "<4-MiddleDrag>", "<4-MiddleRelease>",
    }
    for _, key in ipairs(multi_clicks) do
      km({ "n", "x", "i" }, key, "<Nop>", {
        silent = true,
        desc = "Disable multi-click middle mouse action (_virt_mouse_drag)",
      })
    end

    km({ "n", "x" }, "<MiddleMouse>", function()
      local pos = vim.fn.getmousepos()
      if pos.winid == 0 then return end

      prev_opts = {
        virtualedit = vim.wo[pos.winid].virtualedit,
        scrolloff = vim.wo[pos.winid].scrolloff,
        sidescroll = o.sidescroll,
        sidescrolloff = o.sidescrolloff,
      }
      vim.wo[pos.winid].virtualedit = "all"
      vim.wo[pos.winid].scrolloff = 0
      o.sidescroll = 1
      o.sidescrolloff = 0

      drag_start = {
        row = pos.screenrow,
        col = pos.screencol,
        rem_row = 0,
        rem_col = 0,
        winid = pos.winid,
      }
    end, { silent = true, desc = "Start 2D mouse drag scroll (_virt_mouse_drag)" })

    km({ "n", "x" }, "<MiddleDrag>", function()
      if not drag_start or not api.nvim_win_is_valid(drag_start.winid) then return end

      local pos = vim.fn.getmousepos()
      local raw_row_diff = pos.screenrow - drag_start.row
      local raw_col_diff = pos.screencol - drag_start.col
      local is_wrapped = vim.wo[drag_start.winid].wrap

      api.nvim_win_call(drag_start.winid, function()
        if raw_row_diff ~= 0 then
          local scaled_row = drag_start.rem_row + (raw_row_diff * v_speed)
          local v_steps = scaled_row > 0 and math.floor(scaled_row) or math.ceil(scaled_row)
          drag_start.rem_row = scaled_row - v_steps
          drag_start.row = pos.screenrow

          if v_steps ~= 0 then
            local v_cmd = v_steps > 0 and "\25" or "\5"
            vim.cmd("normal! " .. math.abs(v_steps) .. v_cmd)
          end
        end

        -- Only execute horizontal scroll when wrap is disabled in the target window
        if not is_wrapped and raw_col_diff ~= 0 then
          local scaled_col = drag_start.rem_col + (raw_col_diff * h_speed)
          local h_steps = scaled_col > 0 and math.floor(scaled_col) or math.ceil(scaled_col)
          drag_start.rem_col = scaled_col - h_steps
          drag_start.col = pos.screencol

          if h_steps ~= 0 then
            local h_cmd = h_steps > 0 and "zh" or "zl"
            vim.cmd("normal! " .. math.abs(h_steps) .. h_cmd)
          end
        end
      end)
    end, { silent = true, desc = "2D scroll via mouse drag (_virt_mouse_drag)" })

    km({ "n", "x" }, "<MiddleRelease>", function()
      if drag_start and api.nvim_win_is_valid(drag_start.winid) then
        local is_visual = vim.fn.mode():match("[vV\22]") ~= nil

        if not is_visual then
          api.nvim_win_call(drag_start.winid, function()
            local view = vim.fn.winsaveview()
            if view.leftcol > 0 then
              local line_len = vim.fn.col("$") - 1
              if view.col >= line_len then
                local win_info = vim.fn.getwininfo(drag_start.winid)[1]
                for lnum = win_info.topline, win_info.botline do
                  local l = api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1] or ""
                  if #l > view.leftcol then
                    api.nvim_win_set_cursor(drag_start.winid, { lnum, view.leftcol })
                    break
                  end
                end
              end
            end
          end)
        end
      end

      stop_drag()
    end, { silent = true, desc = "Stop 2D mouse drag scroll (_virt_mouse_drag)" })

    -- Failsafe: restore options if terminal loses focus or mode changes mid-drag
    local drag_augroup = api.nvim_create_augroup("MouseDragScrollGuard", { clear = true })
    api.nvim_create_autocmd({ "FocusLost", "ModeChanged" }, {
      group = drag_augroup,
      desc = "Restore scroll options if drag is interrupted (_virt_mouse_drag)",
      callback = function()
        if drag_start then
          stop_drag()
        end
      end,
    })
  end,
}
