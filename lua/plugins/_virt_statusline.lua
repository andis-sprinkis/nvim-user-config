return {
  "_virt_statusline",
  virtual = true,
  config = function()
    local api = vim.api
    local b = vim.b
    local w = vim.w
    local bo = vim.bo
    local fn = vim.fn
    local g = vim.g
    local o = vim.opt
    local wo = vim.wo
    local augroup = api.nvim_create_augroup("_virt_statusline", { clear = true })
    local ac = api.nvim_create_autocmd

    -- nvim 0.12.0:
    --
    -- %<%f %h%w%m%r %{% v:lua.require('vim._core.util').term_exitcode() %}%=%{% luaeval('(package.loaded[''vim.ui''] and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')%}%{% &showcmdloc == 'statusline' ? '%-10.S ' : '' %}%{% exists('b:keymap_name') ? '<'..b:keymap_name..'> ' : '' %}%{% &busy > 0 ? '◐ ' : '' %}%{% luaeval('(package.loaded[''vim.diagnostic''] and next(vim.diagnostic.count()) and vim.diagnostic.status() .. '' '') or '''' ') %}%{% &ruler ? ( &rulerformat == '' ? '%-14.(%l,%c%V%) %P' : &rulerformat ) : '' %}
    --
    -- %<%f %h%w%m%r
    -- %{% v:lua.require('vim._core.util').term_exitcode() %}%=
    -- %{% luaeval('(package.loaded[''vim.ui''] and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')%}
    -- %{% &showcmdloc == 'statusline' ? '%-10.S ' : '' %}
    -- %{% exists('b:keymap_name') ? '<'..b:keymap_name..'> ' : '' %}
    -- %{% &busy > 0 ? '◐ ' : '' %}
    -- %{% luaeval('(package.loaded[''vim.diagnostic''] and next(vim.diagnostic.count()) and vim.diagnostic.status() .. '' '') or '''' ') %}
    -- %{% &ruler ? ( &rulerformat == '' ? '%-14.(%l,%c%V%) %P' : &rulerformat ) : '' %}

    local p1 =
        '%#StatusLineNC#'
        .. '%('
        .. '%( ' .. "%{exists('b:statl_git')?b:statl_git:''}" .. '%)' -- ./gitsigns_nvim.lua
        .. '%( ' .. "%{exists('b:statl_lsp')?b:statl_lsp:''}" .. '%)' -- ./mason_nvim.lua
        .. ' %)'
        .. '%#StatusLine'

    local p2 =
        '#'
        .. '%='
        .. '%( ' .. "%{exists('w:statl_bname')?w:statl_bname:''}" .. ' %)'
        .. '%=%#StatusLineNC#'
        .. '%( '
        .. '%(' .. "%{exists('b:statl_largef')?b:statl_largef:''}" .. '%h%q%w%r%m' .. ' %)'
        .. '%(' .. "%{exists('b:statl_mimeft')?b:statl_mimeft:''}" .. ' %)'
        .. '%(' .. "%{exists('b:statl_encfmt')?b:statl_encfmt:''}" .. ' %)'
        .. '%3c %2l/%-L %3p%%'
        .. ' %)'

    local statl_focused = p1 .. p2
    local statl_unfocused = p1 .. 'NC' .. p2

    local largef_msg = '[Size >' .. g.maxfsize_kb .. 'K]'

    local function set_statl_largef()
      if vim.bo.buftype ~= '' and vim.bo.buftype ~= 'help' then
        b.statl_largef = nil
        return
      end

      b.statl_largef = b.largef and largef_msg or ''
    end

    local ft_ignore_encfmt = { 'dirvish', 'directory', 'futigive', 'lazy', 'mason', 'man', 'help', 'qf' }

    local function set_statl_encfmt()
      if vim.bo.buftype ~= ''
          or vim.tbl_contains(ft_ignore_encfmt, bo.ft)
      then
        b.statl_encfmt = nil
        return
      end

      local enc = bo.fileencoding and bo.fileencoding or o.encoding
      local fmt = bo.fileformat

      local msg = {}

      if enc ~= 'utf-8' then
        msg[#msg + 1] = enc
      end

      if fmt ~= 'unix' then
        msg[#msg + 1] = '[' .. fmt .. ']'
      end

      if #msg > 0 then
        b.statl_encfmt = table.concat(msg, ' ')
        return
      end

      b.statl_encfmt = nil
    end

    local function set_statl_mimeft()
      if bo.filetype and bo.filetype ~= '' then
        b.statl_mimeft = bo.filetype
        return
      end

      if bo.buftype ~= '' then
        b.statl_mimeft = nil
        return
      end

      local fname = fn.expand('%:p')

      if (fname == '') or (not vim.uv.fs_stat(fname)) then
        b.statl_mimeft = nil
        return
      end

      local cmd_mime_output = fn.system({ 'file', '--mime-type', '--brief', fname })

      if (vim.v.shell_error ~= 0) then
        b.statl_mimeft = nil
        return
      end

      b.statl_mimeft = fn.trim(cmd_mime_output)
    end

    local function set_statl_bname()
      local global_cwd = fn.getcwd(-1)

      for _, win in ipairs(api.nvim_list_wins()) do
        local max_width = math.floor(api.nvim_win_get_width(win) * 0.5)
        local buf = api.nvim_win_get_buf(win)
        local raw_name = api.nvim_buf_get_name(buf)
        local name

        if raw_name == '' then
          name = ''
        elseif bo[buf].filetype == 'directory' then
          local clean_path = raw_name:gsub('/+$', '')
          local rel = vim.fs.relpath(global_cwd, clean_path)
          if rel == '.' then
            name = ''
          elseif rel then
            name = rel .. '/'
          else
            name = raw_name
          end
        else
          name = fn.fnamemodify(raw_name, ':.')
        end

        if #name > max_width then
          name = '...' .. name:sub(-max_width)
        end

        w[win].statl_bname = name
      end
    end

    ac(
      {
        'BufReadPre',
        'BufWritePost',
        'FileChangedShellPost'
      },
      {
        callback = set_statl_largef,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      {
        'BufWinEnter',
        'FileType'
      },
      {
        callback = set_statl_mimeft,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      {
        'BufEnter',
        'BufNew',
        'BufWinEnter',
        'BufWritePost',
        'FileChangedShellPost',
        'FileType',
        'VimResume'
      },
      {
        callback = set_statl_encfmt,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      {
        'BufEnter',
        'BufWinEnter',
        'BufWritePost',
        'DirChanged',
        'OptionSet',
        'VimResized',
        'WinEnter',
        'WinNew',
        'WinResized',
      },
      {
        callback = set_statl_bname,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      {
        'BufWinEnter',
        'WinEnter',
        'FocusGained',
      },
      {
        callback = function()
          if (api.nvim_win_get_config(0).relative == '') then wo.statusline = statl_focused end
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )

    ac(
      {
        'WinLeave',
        'FocusLost',
      },
      {
        callback = function()
          if (api.nvim_win_get_config(0).relative == '') then wo.statusline = statl_unfocused end
        end,
        group = augroup,
        desc = "TODO DESC (user)"
      }
    )
  end
}
