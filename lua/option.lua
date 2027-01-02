local b = vim.b
local g = vim.g
local o = vim.o
local opt = vim.opt
local optl = vim.opt_local
local fn = vim.fn
local cmd = vim.cmd
local km = vim.keymap.set
local api = vim.api
local env = vim.env
local uv = vim.uv
local ac = api.nvim_create_autocmd
local uc = api.nvim_create_user_command

g.maxfsize_kb = 100
g.maxfsize_b = 1024 * g.maxfsize_kb -- 1024 * KB

g.mapleader = ' '
g.maplocalleader = ' '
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
opt.listchars:append('eol:↲,extends:>,precedes:<,tab:» ')
o.mouse = 'a'
o.mousemoveevent = true
o.mousescroll = 'ver:6,hor:12'
o.number = true
o.pumblend = 10
o.relativenumber = true
o.scrolljump = -100
o.shiftwidth = 2
opt.shm:append 'I'
o.showmode = false
o.sidescrolloff = 20
o.signcolumn = 'yes:2'
o.splitkeep = 'screen'
o.splitright = true
o.splitbelow = true
o.statuscolumn = "%s%=%T%{v:virtnum < 1 ? (v:relnum ? v:relnum : v:lnum) : '┊'} %T"
o.swapfile = false
o.tabstop = 2
o.timeoutlen = 300
o.title = true
o.titlelen = 1000
o.titlestring = [[%{%v:lua.CustomTitle()%}]]
o.updatetime = 150
opt.virtualedit:append 'block'
opt.whichwrap:append '<,>,h,l'
o.winblend = 10
o.writebackup = false

if not env.LANG then
  env.LANG = 'en_US.UTF-8'
end

env.PATH = fn.stdpath('config') .. '/bin:' .. env.PATH

vim.cmd("packadd nvim.undotree")

require('vim._core.ui2').enable({ enable = true })

cmd.aunmenu("PopUp.How-to\\ disable\\ mouse")
cmd.amenu("PopUp.-2-", "<Nop>")
cmd.amenu("PopUp.Up\\ directory", "<Plug>(nvim-dir-up)")
cmd.amenu("PopUp.-3-", "<Nop>")
cmd.amenu("PopUp.Horizontal\\ split", ":split<cr>")
cmd.amenu("PopUp.Vertical\\ split", ":vsplit<cr>")
cmd.amenu("PopUp.-4-", "<Nop>")
cmd.amenu("PopUp.Quit\\ all", "<Cmd>qa<CR>")
cmd.amenu("PopUp.Quit", "<Cmd>q<CR>")

do
  local function with_trailing_slash(path)
    return path:sub(-1) == "/" and path or (path .. "/")
  end

  local function format_dir(path)
    local full_dir = vim.fn.fnamemodify(path, ":p:h")
    if full_dir == "/" then
      return "/"
    end
    local basename = vim.fn.fnamemodify(full_dir, ":t")
    local parent = with_trailing_slash(vim.fn.fnamemodify(full_dir, ":h"))
    return string.format("%s/ - %s", basename, parent)
  end

  local function get_flags()
    local flags = ""
    if vim.bo.modified then
      flags = flags .. "[+]"
    end
    if vim.bo.readonly then
      flags = flags .. "[RO]"
    end
    if not vim.bo.modifiable then
      flags = flags .. "[-]"
    end
    return flags ~= "" and (flags .. " ") or ""
  end

  function _G.CustomTitle()
    local bufname = vim.api.nvim_buf_get_name(0)
    local buftype = vim.bo.buftype
    local cwd = with_trailing_slash(vim.fn.getcwd())
    local flags = get_flags()

    -- 1. URI / URL schema buffers: [+][RO][-] scheme://...
    if bufname:match("^[%w+.-]+://") then
      return string.format("%s%s", flags, bufname)
    end

    -- 2. Quickfix and Location lists
    if buftype == "quickfix" then
      local qf_title = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].loclist == 1
          and "Location List" or "Quickfix List"
      return string.format("%s - %s", qf_title, cwd)
    end

    -- 3. Scratch / prompt buffers (nofile, prompt)
    if buftype == "nofile" or buftype == "prompt" then
      local label = bufname ~= "" and vim.fn.fnamemodify(bufname, ":t") or "[Scratch]"
      return string.format("%s%s - %s", flags, label, cwd)
    end

    -- 4. Empty/unnamed normal buffers
    if bufname == "" then
      if flags ~= "" then
        return string.format("%s[No Name] - %s", flags, cwd)
      end
      return format_dir(vim.fn.getcwd())
    end

    -- 5. Standard directories
    if vim.fn.isdirectory(bufname) == 1 then
      return format_dir(bufname)
    end

    -- 6. Regular files & help docs: [+][RO][-] filename.ext - /expanded/dir/path/
    local filename = vim.fn.fnamemodify(bufname, ":t")
    local dirpath = with_trailing_slash(vim.fn.fnamemodify(bufname, ":p:h"))
    return string.format("%s%s - %s", flags, filename, dirpath)
  end
end

-- km({ 'n', 'v' }, '=', '+')
-- km({ 'n', 'v' }, '+', '=')
km('t', '<C-w>', '<C-\\><C-n>', { desc = "Return to normal mode in terminal buffer (user)" })
km({ 'n', 'v' }, '/', '/\\c', { desc = "Search forward (user)" })
km({ 'n', 'v' }, '?', '?\\c', { desc = "Search backward (user)" })
km('n', '<leader>v', cmd.split, { desc = "Split window (split) (user)" })
km('n', '<leader>o', cmd.vsplit, { desc = "Split window (vsplit) (user)" })
km('n', '<C-A-j>', function() cmd.resize('+2') end, { desc = "Increase window size (resize) (user)" })
km('n', '<C-A-k>', function() cmd.resize('-2') end, { desc = "Decrease window size (resize) (user)" })
km('n', '<C-A-l>', function() cmd('vertical resize +4') end, { desc = "Increase window size (vertical resize) (user)" })
km('n', '<C-A-h>', function() cmd('vertical resize -4') end, { desc = "Decrease window size (vertical resize) (user)" })
km('n', '<leader>j', '<C-w>j', { desc = "Move cursor to window below current one (user)" })
km('n', '<leader>k', '<C-w>k', { desc = "Move cursor to window above current one (user)" })
km('n', '<leader>l', '<C-w>l', { desc = "Move cursor to window right of current one (user)" })
km('n', '<leader>h', '<C-w>h', { desc = "Move cursor to window left of current one (user)" })
km('n', '<leader>u', require('undotree').open, { desc = "Open undotree (user)" })

km(
  'n',
  '<Esc>',
  function()
    vim.cmd.nohlsearch()
    print("")
  end,
  { desc = "Hide search highlight and the command-line message (user)" }
)

km(
  'n',
  '<leader>a',
  function()
    vim.wo.wrap = not vim.wo.wrap
    vim.notify('vim.wo.wrap = ' .. (vim.wo.wrap and 'true' or 'false'))
  end,
  { desc = "Toggle line wrap (user)" }
)

local ft_ignore_mousefocus = { 'fzf', 'lazy', 'mason' }

km(
  { 'n', 't' },
  '<MouseMove>',
  function()
    local winid = fn.getmousepos().winid

    if
        api.nvim_get_current_win() == winid or
        api.nvim_win_get_config(winid).relative ~= '' or
        api.nvim_win_get_config(0).relative ~= '' or
        vim.tbl_contains(ft_ignore_mousefocus, vim.bo.ft)
    then
      return
    end

    api.nvim_set_current_win(winid)
  end,
  { desc = "Navigate to the window the mouse cursor is in (user)" }
)

local augroup = api.nvim_create_augroup("options_user", { clear = true })

ac(
  'VimEnter',
  {
    callback = function()
      pcall(function() cmd.cd('%:p:h') end)
    end,
    group = augroup,
    desc = "Change the current directory to the current file directory (user)"
  }
)

ac(
  'VimResized',
  {
    command = "wincmd =",
    group = augroup,
    desc = "Make all windows equally high and wide (user)"
  }
)

ac(
  'TermOpen',
  {
    callback = function()
      optl.number = false
      optl.relativenumber = false
      optl.signcolumn = 'no'
      optl.statuscolumn = ''
      cmd.startinsert()
    end,
    group = augroup,
    desc = "Set local options and start in insert mode (user)"
  }
)

ac(
  'FileType',
  {
    pattern = { 'man' },
    callback = function()
      vim.keymap.del('n', 'j', { buffer = 0 })
      vim.keymap.del('n', 'k', { buffer = 0 })
    end,
    group = augroup,
    desc = "Remove the man.lua default j, k bindings (user)"
  }
)

ac(
  'FileType',
  {
    pattern = { 'man', 'help', 'vimdoc' },
    callback = function()
      optl.number = true
      optl.relativenumber = true
    end,
    group = augroup,
    desc = "Enable 'number' and 'relativenumber' local options (user)"
  }
)

ac(
  'FileType',
  {
    pattern = { 'asm', 'make', 'gitconfig' },
    callback = function()
      optl.expandtab = false
    end,
    group = augroup,
    desc = "Disable 'expandtab' local option (user)"
  }
)

ac(
  'FileType',
  {
    pattern = { 'markdown' },
    callback = function()
      optl.formatoptions:append 'r'
    end,
    group = augroup,
    desc = "Extend 'formatoptions' with 'r' (user)"
  }
)

ac(
  'TextYankPost',
  {
    pattern = '*',
    callback = function() vim.hl.hl_op({ higroup = 'Visual', timeout = 230 }) end,
    group = augroup,
    desc = "Highlight text yank (user)"
  }
)

ac(
  'TextPutPost',
  {
    pattern = '*',
    callback = function() vim.hl.hl_op({ higroup = 'Visual', timeout = 230 }) end,
    group = augroup,
    desc = "Highlight text put (user)"
  }
)

ac({ 'BufReadPre', 'BufWritePost', 'FileChangedShellPost' }, {
  group = augroup,
  desc = 'Determine if the buffer file is large (user)',
  callback = function(args)
    local buf = args.buf
    if not api.nvim_buf_is_valid(buf) then
      return
    end

    local fname = api.nvim_buf_get_name(buf)
    local stats = fname ~= '' and uv.fs_stat(fname) or nil
    local is_large = stats ~= nil and (stats.size > g.maxfsize_b)

    vim.b[buf].largef = is_large

    if is_large then
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.wo[win].foldmethod = 'manual'
      end
    end

    api.nvim_exec_autocmds('User', {
      pattern = 'LargeFileUpdated',
      data = { buf = buf },
    })
  end,
})

-- Ensure windows opened later for an already-flagged large buffer also get manual folding
ac('BufWinEnter', {
  group = augroup,
  desc = 'Disable expensive folding when displaying a large buffer (user)',
  callback = function(args)
    if vim.b[args.buf].largef then
      vim.wo[api.nvim_get_current_win()].foldmethod = 'manual'
    end
  end,
})

ac(
  'BufEnter',
  {
    callback = function()
      optl.ro = false
    end,
    group = augroup,
    desc = "Disable 'ro' local option (user)"
  }
)

-- mkdir on save.
-- Adapted from https://github.com/jghauser/mkdir.nvim (License: GPL-3.0)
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
    group = augroup,
    desc = "Create nested directories for the current file (user)"
  }
)
--

uc(
  'CopyLocRel',
  function()
    local output = fn.expand('%:.') .. ':' .. fn.line('.') .. ':' .. fn.col('.') .. '\n'
    fn.setreg('"', output)
    fn.setreg('+', output)
  end,
  { desc = "Write the relative file path, line and column number into the '+' selection register (user)" }
)

uc(
  'CopyLocAbs',
  function()
    local output = fn.expand('%:p') .. ':' .. fn.line('.') .. ':' .. fn.col('.') .. '\n'
    fn.setreg('"', output)
    fn.setreg('+', output)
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
    vim.cmd.edit(fn.stdpath("config"))
  end,
  { desc = "Open user configuration director (user)" }
)

km(
  'c',
  '%%',
  function()
    -- Only expand in Ex commands (not `/` or `?` search prompts)
    if vim.fn.getcmdtype() ~= ':' then
      return '%%'
    end

    local global_cwd = vim.fn.getcwd(-1)
    local active_cwd = vim.fn.getcwd()

    -- When :bcd or :lcd overrides the global :cd (e.g., inside dir.lua)
    if active_cwd ~= global_cwd then
      return vim.fn.fnameescape(global_cwd) .. '/'
    end

    -- Otherwise behave like classic vim-unimpaired `%%` (current file's directory)
    local dir = vim.fn.expand('%:h')
    return (dir == '.' or dir == '') and '' or (vim.fn.fnameescape(dir) .. '/')
  end,
  { expr = true, desc = 'Expand global :cd or current buffer directory (user)' }
)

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
