-- Adapted from https://github.com/xiyaowong/fast-cursor-move.nvim (license: MIT).
local km = vim.keymap.set

local kmd = { "n", "o", "x" }

local M = {
  "_virt_fast_cursor_move",
  virtual = true,
  config = function()
    -- Accelerates movement of h, j, k, l, arrow and word-motion keys.
    -- Adapted from https://github.com (license: MIT).

    local fn = vim.fn
    local hrtime = vim.uv.hrtime

    local accel_v = { 5, 15, 45, 60, 90, 120, 160, 190, 220, 250, 280, 320 }
    local accel_h = { 5, 30, 60, 90, 120, 160, 190, 220, 250, 280, 320, 350 }

    local prev_key
    local prev_time = 0
    local move_count = 0

    local function get_multiplier(key, accel)
      if fn.reg_recording() ~= "" or fn.reg_executing() ~= "" or vim.v.count > 0 then
        return ""
      end

      local current_time = hrtime()
      if key == prev_key and (current_time - prev_time) / 1e6 <= 150 then
        move_count = move_count + 1
      else
        move_count = 0
        prev_key = key
      end
      prev_time = current_time

      for idx, count in ipairs(accel) do
        if move_count < count then
          return tostring(idx)
        end
      end

      return tostring(#accel)
    end

    local function mv(key, accel)
      return get_multiplier(key, accel) .. key
    end

    local function mv_spider(motion, accel)
      local count = get_multiplier("spider_" .. motion, accel)
      return string.format("%s<cmd>lua require('spider').motion('%s')<CR>", count, motion)
    end

    local kopt = { expr = true }

    -- Standard & arrow directional keys
    km(kmd, "h", function() return mv("h", accel_h) end, kopt)
    km(kmd, "j", function() return mv("j", accel_v) end, kopt)
    km(kmd, "k", function() return mv("k", accel_v) end, kopt)
    km(kmd, "l", function() return mv("l", accel_h) end, kopt)

    km(kmd, "<Left>", function() return mv("<Left>", accel_h) end, kopt)
    km(kmd, "<Down>", function() return mv("<Down>", accel_v) end, kopt)
    km(kmd, "<Up>", function() return mv("<Up>", accel_v) end, kopt)
    km(kmd, "<Right>", function() return mv("<Right>", accel_h) end, kopt)

    -- Line jump keys
    km(kmd, "-", function() return mv("-", accel_h) end, kopt)
    km(kmd, "=", function() return mv("+", accel_h) end, kopt)
    km(kmd, "+", "=")

    -- Word & subword motions
    km(kmd, "w", function() return mv_spider("w", accel_h) end, kopt)
    km(kmd, "e", function() return mv_spider("e", accel_h) end, kopt)
    km(kmd, "b", function() return mv_spider("b", accel_h) end, kopt)

    km(kmd, "W", function() return mv("W", accel_h) end, kopt)
    km(kmd, "E", function() return mv("E", accel_h) end, kopt)
    km(kmd, "B", function() return mv("B", accel_h) end, kopt)
  end,
  keys = {
    { "h",       mode = kmd },
    { "j",       mode = kmd },
    { "k",       mode = kmd },
    { "l",       mode = kmd },
    { "<Left>",  mode = kmd },
    { "<Down>",  mode = kmd },
    { "<Up>",    mode = kmd },
    { "<Right>", mode = kmd },
    { "-",       mode = kmd },
    { "=",       mode = kmd },
    { "+",       mode = kmd },
    { "w",       mode = kmd },
    { "W",       mode = kmd },
    { "e",       mode = kmd },
    { "E",       mode = kmd },
    { "b",       mode = kmd },
    { "B",       mode = kmd },
  },
  dependencies = {
    "https://github.com/chrisgrieser/nvim-spider",
    branch = "main",
    commit = "4fdd56a4f45bca13a607632e15a6f9f8d1b1f99e",
    config = function()
      km(kmd, "ge", "<cmd>lua require('spider').motion('ge')<CR>")
      require("spider").setup({
        skipInsignificantPunctuation = false,
      })
    end,
  },
}

return M
