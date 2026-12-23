local b = vim.b
local g = vim.g
local o = vim.o
local opt = vim.opt
local optl = vim.opt_local
local fn = vim.fn
local cmd = vim.cmd
local loop = vim.loop
local uv = vim.uv
local km = vim.keymap.set
local api = vim.api
local env = vim.env
local ag = api.nvim_create_augroup
local ac = api.nvim_create_autocmd
local uc = api.nvim_create_user_command
local tbl_filter = vim.tbl_filter

g.maxfsize_kb = 100
g.maxfsize_b = 1024 * g.maxfsize_kb -- 1024 * KB

if fn.has('nvim-0.10') == 1 then
  g.os = uv.os_uname().sysname
else
  g.os = loop.os_uname().sysname
end

g.mapleader = ' '
g.maplocalleader = ' '
g.netrw_banner = false
g.netrw_liststyle = 0
g.netrw_sort_sequence = '[\\/]\\s'
o.backup = false
o.breakindent = true
vim.schedule(function()
  o.clipboard = 'unnamedplus'
end)
o.cursorline = true
o.expandtab = true
o.foldlevel = 99
o.foldlevelstart = 99
o.list = true
opt.listchars:append {
  eol = '↲',
  extends = '>',
  precedes = '<',
  space = '·',
  tab = '» ',
  trail = '·'
}
o.mouse = 'a'
o.mousescroll = 'ver:6,hor:12'
o.number = true
o.pumblend = 10
o.relativenumber = true
o.scrolljump = -100
o.shiftwidth = 2
opt.shm:append 'I'
o.showmode = false
o.sidescrolloff = 20
o.splitright = true
o.splitbelow = true

if fn.has('nvim-0.8.2') == 1 then
  o.splitkeep = 'screen'
end

if fn.has('nvim-0.10') == 1 then
  o.statuscolumn = "%s%=%T%{v:virtnum < 1 ? (v:relnum ? v:relnum : v:lnum) : '┊'} %T"
end

o.swapfile = false
o.tabstop = 2
o.timeoutlen = 300
o.title = true
o.titlelen = 1000
o.titlestring = '%t%(%M%)%( (%{expand("%:~:h")})%)%a'
o.updatetime = 150
opt.virtualedit:append 'block'
opt.whichwrap:append '<,>,h,l'
o.winblend = 10
o.writebackup = false

if not env.LANG then
  env.LANG = 'en_US.UTF-8'
end

local dir_up_cmd = ':let @/=expand("%:t") <Bar> execute \'Explore\' expand("%:h") <Bar> normal n<CR>'

if fn.has('nvim-0.12') == 1 then
  vim.cmd("packadd nvim.undotree")
end

cmd.aunmenu("PopUp.How-to\\ disable\\ mouse")
cmd.amenu("PopUp.-2-", "<Nop>")
cmd.amenu("PopUp.Up\\ directory", dir_up_cmd)
cmd.amenu("PopUp.-3-", "<Nop>")
cmd.amenu("PopUp.Horizontal\\ split", ":split<cr>")
cmd.amenu("PopUp.Vertical\\ split", ":vsplit<cr>")
cmd.amenu("PopUp.-4-", "<Nop>")
cmd.amenu("PopUp.Quit\\ window", "<Cmd>q<CR>")
cmd.amenu("PopUp.Quit\\ all", "<Cmd>qa<CR>")

-- km({ 'n', 'v' }, '=', '+')
-- km({ 'n', 'v' }, '+', '=')
km('t', '<C-w>', '<C-\\><C-n>')
km('n', '<leader>-', dir_up_cmd)
km('n', '<leader>b', ":set nomore <Bar> :ls <Bar> :set more <CR>:b<Space>", { silent = true })
km({ 'n', 'v' }, '/', '/\\c')
km({ 'n', 'v' }, '?', '?\\c')
km('n', '<Esc>', '<cmd>nohlsearch<CR>')
km('n', '<leader>v', ':split<cr>', { silent = true })
km('n', '<leader>o', ':vsplit<cr>', { silent = true })
km('n', '<C-A-j>', ':resize +2<cr>', { silent = true })
km('n', '<C-A-k>', ':resize -2<cr>', { silent = true })
km('n', '<C-A-l>', ':vertical resize +4<cr>', { silent = true })
km('n', '<C-A-h>', ':vertical resize -4<cr>', { silent = true })
km('n', '<leader>j', '<C-W><C-J>')
km('n', '<leader>k', '<C-W><C-K>')
km('n', '<leader>l', '<C-W><C-L>')
km('n', '<leader>h', '<C-W><C-H>')

if fn.has('nvim-0.12') == 1 then
  km('n', '<leader>u', require('undotree').open)
end

km(
  'n',
  '<leader>a',
  function()
    vim.wo.wrap = not vim.wo.wrap
    vim.notify('vim.wo.wrap = ' .. (vim.wo.wrap and 'true' or 'false'))
  end,
  { desc = "Toggle line wrap" }
)

local ag_option = ag('option', {})

ac(
  'VimEnter',
  {
    group = ag_option,
    callback = function()
      pcall(function() cmd([[cd %:p:h]]) end)
    end
  }
)

ac(
  'UIEnter',
  {
    group = ag_option,
    callback = function()
      if (not vim.g.started_with_stdin) and fn.argc() == 0 then
        cmd.Explore()
      end
    end
  }
)

ac(
  'VimResized',
  {
    group = ag_option,
    command = "wincmd ="
  }
)

ac(
  'TermOpen',
  {
    group = ag_option,
    callback = function()
      optl.number = false
      optl.relativenumber = false
      optl.signcolumn = 'no'

      if fn.has('nvim-0.10') == 1 then
        optl.statuscolumn = ''
      end

      cmd.startinsert()
    end
  }
)

ac(
  { 'BufEnter' },
  {
    callback = function()
      optl.ro = false
    end,
    group = ag_option,
  }
)

ac(
  'FileType',
  {
    group = ag_option,
    pattern = { 'man', 'help', 'vimdoc', 'netrw' },
    callback = function()
      optl.number = true
      optl.relativenumber = true
    end
  }
)

ac(
  'FileType',
  {
    group = ag_option,
    pattern = { 'man' },
    callback = function()
      vim.keymap.del('n', 'j', { buffer = 0 })
      vim.keymap.del('n', 'k', { buffer = 0 })
    end
  }
)

ac(
  'FileType',
  {
    group = ag_option,
    pattern = { 'netrw' },
    callback = function()
      km('n', '=', '<Plug>NetrwLocalBrowseCheck', { buffer = true })
    end
  }
)

ac(
  'FileType',
  {
    group = ag_option,
    pattern = { 'asm', 'make', 'gitconfig' },
    callback = function()
      optl.expandtab = false
    end
  }
)

ac(
  'FileType',
  {
    group = ag_option,
    pattern = { 'markdown' },
    callback = function()
      optl.formatoptions:append 'r'
    end
  }
)

ac(
  'TextYankPost',
  {
    group = ag_option,
    pattern = '*',
    callback = function()
      vim.highlight.on_yank({ timeout = 170 })
    end,
  }
)

ac(
  { 'BufReadPre', 'BufWritePost', 'FileChangedShell' },
  {
    callback = function()
      local ok, stats = pcall(uv.fs_stat, api.nvim_buf_get_name(api.nvim_get_current_buf()))

      if ok and stats and (stats.size > g.maxfsize_b) then
        b.largef = true
        optl.foldmethod = "expr"
        return
      end

      b.largef = false
    end,
    group = ag_option,
  }
)

-- mkdir on save.
-- Adapted from https://github.com/jghauser/mkdir.nvim (license: GPL-3.0).
ac(
  'BufWritePre',
  {
    callback = function()
      local dir = fn.expand('<afile>:p:h')

      if dir:find('%l+://') == 1 then
        return
      end

      if fn.isdirectory(dir) == 0 then
        fn.mkdir(dir, 'p')
      end
    end,
    group = ag_option,
  }
)
--

do
  -- [window view topline is not preserved when switching buffers · Issue #26828 · neovim/neovim](https://github.com/neovim/neovim/issues/26828)
  -- Workaround.
  -- Adapted from https://github.com/BranimirE/fix-auto-scroll.nvim (license: Apache-2.0).
  if fn.has('nvim-0.11.6') == 0 then
    local saved_buff_view = {}

    ac('BufEnter', {
      group = ag_option,
      pattern = '*',
      callback = function()
        local buf = fn.bufnr("%")
        local win_id = fn.win_getid()

        if saved_buff_view[win_id] and saved_buff_view[win_id][buf] then
          local v = fn.winsaveview()

          if v.lnum == 1 and v.col == 0 and not api.nvim_get_option_value('diff', {}) then
            fn.winrestview(saved_buff_view[win_id][buf])
          end

          saved_buff_view[win_id][buf] = nil
        end
      end
    })

    ac('BufLeave', {
      group = ag_option,
      pattern = '*',
      callback = function()
        local buf = fn.bufnr("%")
        local win_id = fn.win_getid()

        if not saved_buff_view[win_id] then
          saved_buff_view[win_id] = {}
        end

        saved_buff_view[win_id][buf] = fn.winsaveview()
      end
    })
  end
  --
end

uc(
  'CopyLocRel',
  function()
    fn.setreg('+', fn.expand('%:.') .. ' ' .. fn.line('.') .. ':' .. fn.col('.') .. '\n')
  end,
  { desc = "Write the relative file path, line and column number into the '+' selection register (user)" }
)

uc(
  'CopyLocAbs',
  function()
    fn.setreg('+', fn.expand('%:p') .. ' ' .. fn.line('.') .. ':' .. fn.col('.') .. '\n')
  end,
  { desc = "Write the absolute file path, line and column number into the '+' selection register (user)" }
)

uc(
  'Scrap',
  function()
    local cmd_scrap_path_output = fn.system({ 'scrap', 'path' })

    if (vim.v.shell_error ~= 0) then
      vim.notify('Failed to get the scrap note file path', vim.log.levels.ERROR)
      return
    end

    cmd.e(fn.trim(cmd_scrap_path_output))
  end,
  { desc = "Open a new scrap note buffer (user)" }
)

uc(
  'Config',
  function()
    vim.cmd.edit(vim.fn.stdpath("config"))
  end,
  { desc = "Open user configuration director (user)" }
)

uc(
  'ExploreFind',
  'let @/=expand("%:t") | execute \'Explore\' expand("%:h") | normal n',
  {
    bang = true,
    desc = "Open directory of the current file in Netrw (user)"
  }
)

-- Opening the lf file manager in a floating terminal window.
-- Adapted from https://github.com/is0n/fm-nvim (license: GPL-3.0).
if fn.executable('lf') == 1 then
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
          group = ag("LfWindow", {}),
          buffer = buf,
          callback = function()
            api.nvim_win_set_width(win, api.nvim_get_option_value("columns", {}))
            api.nvim_win_set_height(win, api.nvim_get_option_value("lines", {}) - 1)
          end,
        }
      )

      local cache_sel_path = fn.stdpath("cache") .. "/lf_sel_path"

      local cmd_select_file = { "lf", "-selection-path", cache_sel_path, (option.fargs[1] or ".") }

      local on_exit = function()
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
      end

      if vim.fn.has('nvim-0.11') == 1 then
        fn.jobstart(
          cmd_select_file,
          { term = true, on_exit = on_exit }
        )
      else
        fn.termopen(
          cmd_select_file,
          { on_exit = on_exit }
        )
      end

      cmd.startinsert()

      if vim.fn.has('nvim-0.10') == 1 then
        api.nvim_set_option_value('winhl', "Normal:Normal", { win = win })
      else
        api.nvim_win_set_option(win, 'winhl', "Normal:Normal")
      end
    end,
    {
      nargs = "?",
      complete = "dir",
      desc = "Open lf file manager in a floating terminal window (user)"
    }
  )
end
--

do
  -- Cycling between the last n viewed buffers using key maps.
  -- Adapted from https://github.com/mihaifm/bufstop (license: MIT).
  local buf_hist = {}

  ac(
    "BufWinEnter",
    {
      group = ag("Bufkeys", {}),
      callback = function()
        local curr_buf_id = api.nvim_get_current_buf()

        buf_hist = tbl_filter(function(buf_id) return buf_id ~= curr_buf_id end, buf_hist)

        table.insert(buf_hist, 1, curr_buf_id)
      end,
    }
  )

  local filter_buf_exists_listed = function(buf_id)
    return fn.bufexists(buf_id) == 1 and fn.buflisted(buf_id) == 1
  end

  local function switch_to_buf_idx(buf_idx)
    if vim.api.nvim_win_get_config(0).relative ~= "" then return end

    buf_hist = tbl_filter(filter_buf_exists_listed, buf_hist)

    local len_hist = #buf_hist

    if len_hist <= 1 then return end

    vim.cmd.b(buf_hist[buf_idx <= len_hist and buf_idx or len_hist])
  end

  local idx_keys = { "<F2>", "<F3>", "<F4>", "<F5>", "<F6>", "<F7>", "<F8>", "<F9>", "<F10>", "<F11>", "<F12>" }

  for idx, key in ipairs(idx_keys) do
    km(
      'n',
      key,
      function() switch_to_buf_idx(idx + 1) end,
      { desc = 'Cycle between the last ' .. idx + 1 .. ' buffers (_virt_bufkeys)' }
    )
  end

  km(
    'n',
    '<F1>',
    function() switch_to_buf_idx(2) end,
    { desc = 'Cycle between the last 2 buffers (_virt_bufkeys)' }
  )

  km(
    'n',
    '<leader><leader>',
    function() switch_to_buf_idx(2) end,
    { desc = 'Cycle between the last 2 buffers (_virt_bufkeys)' }
  )
  --
end

do
  if g.os ~= 'Windows_NT' then
    local notify = vim.notify

    local editor_mime = {
      'text/*',
      'inode/directory',
      'inode/empty',
      'image/svg%+xml',
      'application/xml',
      'application/*json*',
      'application/xhtml*',
      'application/javascript',
      'application/x%-httpd%-php',
      'application/x%-wine%-extension%-ini',
      'application/x%-mswinurl',
      'application/x%-subrip',
      'application/x%-awk',
    }

    local function create_uris_list(input)
      local uris_list = {}
      local hostname = uv.os_gethostname()

      for _, uri in ipairs(input) do
        if uri == '' then goto continue end

        local is_url = uri:match('^[%l%u%d]+://')
        if is_url and uri:match('^[%l%u%d]+://$') then goto continue end

        local is_furl = uri:sub(1, 7) == 'file://'
        local is_fp = (not is_url) or is_furl
        local variants

        if is_furl then
          uri = uri:gsub('^file://localhost/', '/', 1)
          uri = uri:gsub('^file://' .. hostname .. '/', '/', 1)
          uri = uri:gsub('^file://', '', 1)
          uri = uri:gsub('#.*', '', 1)
          uri = uri:gsub('?.*', '', 1)
          uri = uri:gsub('%%([a-f0-9A-F][a-f0-9A-F])', function(x) return string.char(tonumber(x, 16)) end)

          if uri == '' then goto continue end
        end

        if is_fp then
          if uri == '~' then uri = fn.expand('~') end
          uri = uri:gsub('^~/', fn.expand('~/'), 1)

          if uri:sub(1, 1) == '/' then
            variants = {
              uri,
              fn.getcwd() .. '/' .. uri,
              fn.expand('%:p:h') .. '/' .. uri,
            }
          else
            variants = {
              fn.expand('%:p:h') .. '/' .. uri,
              fn.getcwd() .. '/' .. uri,
            }
          end
        else
          variants = { uri }
        end

        table.insert(uris_list, { variants = variants, is_fp = is_fp })

        ::continue::
      end

      return uris_list
    end

    local function open_variant(variant, is_fp, with_vim_ui_open)
      if is_fp then
        variant = fn.resolve(variant)

        if not uv.fs_stat(variant) then return false end

        if not with_vim_ui_open then
          local cmd_mime_output = fn.system({ 'file', '--mime-type', '--brief', variant })

          if (vim.v.shell_error ~= 0) then return false end

          local mime = fn.trim(cmd_mime_output)

          for _, pat in ipairs(editor_mime) do
            if string.match(mime, pat) then
              vim.cmd.e(variant)
              return true
            end
          end
        end
      end

      vim.ui.open(variant)
      return true
    end

    local function open_uris(uris, with_vim_ui_open)
      local opened = {}

      for _, uri in ipairs(create_uris_list(uris)) do
        for _, variant in ipairs(uri.variants) do
          if open_variant(variant, uri.is_fp, with_vim_ui_open) then
            table.insert(opened, variant)
            goto continue
          end
        end
        :: continue ::
      end

      if #opened > 0 then notify('Open: ' .. table.concat(opened, ', ')) else notify('Nothing to open') end
    end

    local function open_uris_n(with_vim_ui_open)
      local uris = require('vim.ui')._get_urls()
      open_uris(uris, with_vim_ui_open)
    end

    local function open_uris_x(with_vim_ui_open)
      local lines = fn.getregion(fn.getpos('.'), fn.getpos('v'), { type = fn.mode() })
      local uris = vim.iter(lines):map(vim.trim):totable()
      open_uris(uris, with_vim_ui_open)
    end

    local km_opt_normal = { desc = 'Opens filepath or URI under cursor (user)' }
    local km_opt_system = { desc = 'Opens filepath or URI under cursor with the system handler (user)' }

    km('n', 'gx', open_uris_n, km_opt_normal)
    km('x', 'gx', open_uris_x, km_opt_normal)
    km('n', 'gX', function() open_uris_n(true) end, km_opt_system)
    km('x', 'gX', function() open_uris_x(true) end, km_opt_system)
  end
end

do
  -- Accelerates movement of h, j, k, l, arrow and word-motion keys.
  -- Adapted from https://github.com/xiyaowong/fast-cursor-move.nvim (license: MIT).

  local accel_v = { 5, 15, 45, 60, 90, 120, 160, 190, 220, 250, 280, 320 }
  local accel_h = { 5, 30, 60, 90, 120, 160, 190, 220, 250, 280, 320, 350 }

  local prev_key
  local prev_time = 0
  local move_count = 0

  local function mv(key, accel)
    if fn.reg_recording() ~= "" or fn.reg_executing() ~= "" or vim.v.count > 0 then
      return key
    end

    if key == prev_key then
      local current_time = vim.loop.hrtime()
      move_count = (current_time - prev_time) / 1e6 > 150 and 0 or move_count + 1
      prev_time = current_time
    else
      prev_time = 0
      move_count = 0
      prev_key = key
    end

    for idx, count in ipairs(accel) do
      if move_count < count then return idx .. key end
    end

    return #accel .. key
  end

  local kopt = { expr = true }

  local kmd = { "n", "o", "x" }

  km(kmd, 'h', function() return mv('h', accel_h) end, kopt)
  km(kmd, 'j', function() return mv('j', accel_v) end, kopt)
  km(kmd, 'k', function() return mv('k', accel_v) end, kopt)
  km(kmd, 'l', function() return mv('l', accel_h) end, kopt)

  km(kmd, '<Left>', function() return mv('<Left>', accel_h) end, kopt)
  km(kmd, '<Down>', function() return mv('<Down>', accel_v) end, kopt)
  km(kmd, '<Up>', function() return mv('<Up>', accel_v) end, kopt)
  km(kmd, '<Right>', function() return mv('<Right>', accel_h) end, kopt)

  km(kmd, '-', function() return mv('-', accel_h) end, kopt)

  km(kmd, '=', function() return mv('+', accel_h) end, kopt)
  km(kmd, '+', '=')

  km(kmd, 'w', function() return mv("w", accel_h) end, kopt)

  km(kmd, 'W', function() return mv('W', accel_h) end, kopt)

  km(kmd, 'e', function() return mv('e', accel_h) end, kopt)

  km(kmd, 'E', function() return mv('E', accel_h) end, kopt)

  km(kmd, 'b', function() return mv('b', accel_h) end, kopt)

  km(kmd, 'B', function() return mv('B', accel_h) end, kopt)
  --
end

for alias, fcmd in pairs({
  C = 'Config',
  H = 'help',
  L = 'Lf',
  M = 'Man',
  Q = 'q',
  S = 'Scrap',
  man = 'Man',
  scrap = 'Scrap',
}) do
  km(
    'ca',
    alias,
    function() return (vim.fn.getcmdtype() == ':' and vim.fn.getcmdline() == alias) and fcmd or alias end,
    {
      expr = true,
      desc = "Expand command alias \"" .. alias .. "\" to command \"" .. fcmd .. "\" (user)"
    }
  )
end

if g.neoray == 1 then
  o.guifont = 'CascadiaCodePL:h13'

  cmd([[
    NeoraySet KeyZoomIn <C-ScrollWheelUp>
    NeoraySet KeyZoomOut <C-ScrollWheelDown>
    NeoraySet WindowSize 108x40
    NeoraySet WindowState centered
  ]])
end
