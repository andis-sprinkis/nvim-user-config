return {
  "_virt_statusline",
  virtual = true,
  config = function()
    vim.g.qf_disable_statusline = 1
    local api = vim.api
    local b = vim.b
    local w = vim.w
    local bo = vim.bo
    local fn = vim.fn
    local g = vim.g
    local o = vim.opt
    local augroup = api.nvim_create_augroup("_virt_statusline", { clear = true })
    local ac = api.nvim_create_autocmd

    o.statusline =
        '%#StatusLineNC#'
        .. '%('
        .. '%( ' .. "%{exists('b:statl_git')?b:statl_git:''}" .. '%)' -- ./gitsigns_nvim.lua
        .. '%( ' .. "%{exists('b:statl_lsp')?b:statl_lsp:''}" .. '%)' -- ./mason_nvim.lua
        .. ' %)'
        .. '%*'
        .. '%='
        .. '%( ' .. "%{exists('w:statl_bname')?w:statl_bname:''}" .. ' %)'
        .. '%=%#StatusLineNC#'
        .. '%( '
        .. '%(' .. "%{exists('b:statl_largef')?b:statl_largef:''}" .. '%h%q%w%r%m' .. ' %)'
        .. '%(' .. "%{exists('b:statl_mimeft')?b:statl_mimeft:''}" .. ' %)'
        .. '%(' .. "%{exists('b:statl_encfmt')?b:statl_encfmt:''}" .. ' %)'
        .. '%3c %2l/%-L %3p%%'
        .. ' %)'

    local largef_msg = '[Size >' .. g.maxfsize_kb .. 'K]'

    local function set_statl_largef(args)
      local buf = (args and args.data and args.data.buf) or (args and args.buf) or api.nvim_get_current_buf()
      if not api.nvim_buf_is_valid(buf) then
        return
      end

      if bo[buf].buftype ~= '' and bo[buf].buftype ~= 'help' then
        vim.b[buf].statl_largef = nil
        return
      end

      vim.b[buf].statl_largef = vim.b[buf].largef and largef_msg or nil

      if vim.fn.bufwinid(buf) ~= -1 then
        vim.cmd.redrawstatus()
      end
    end

    local ft_ignore_encfmt = { 'directory', 'fugitive', 'lazy', 'mason', 'man', 'help', 'qf' }

    local function set_statl_encfmt()
      if bo.buftype ~= '' or vim.tbl_contains(ft_ignore_encfmt, bo.ft) then
        b.statl_encfmt = nil
        return
      end

      local enc = bo.fileencoding ~= '' and bo.fileencoding or o.encoding:get()
      local fmt = bo.fileformat

      local msg = {}

      if enc ~= 'utf-8' then
        msg[#msg + 1] = enc
      end

      if fmt ~= 'unix' then
        msg[#msg + 1] = '[' .. fmt .. ']'
      end

      b.statl_encfmt = #msg > 0 and table.concat(msg, ' ') or nil
    end

    local function set_statl_mimeft(args)
      local buf = args and args.buf or api.nvim_get_current_buf()

      if not api.nvim_buf_is_valid(buf) then
        return
      end

      if bo[buf].filetype and bo[buf].filetype ~= '' then
        b[buf].statl_mimeft = bo[buf].filetype
        return
      end

      if bo[buf].buftype ~= '' then
        b[buf].statl_mimeft = nil
        return
      end

      local fname = api.nvim_buf_get_name(buf)

      if fname == '' then
        b[buf].statl_mimeft = nil
        return
      end

      vim.uv.fs_stat(fname, function(stat_err, stat)
        if stat_err or not stat then
          vim.schedule(function()
            if api.nvim_buf_is_valid(buf) then
              b[buf].statl_mimeft = nil
            end
          end)
          return
        end

        vim.system(
          { 'file', '--mime-type', '--brief', fname },
          { text = true },
          function(obj)
            vim.schedule(function()
              if not api.nvim_buf_is_valid(buf) then
                return
              end

              if bo[buf].filetype ~= '' then
                b[buf].statl_mimeft = bo[buf].filetype
                return
              end

              if obj.code == 0 and obj.stdout then
                b[buf].statl_mimeft = vim.trim(obj.stdout)
                vim.cmd.redrawstatus()
              else
                b[buf].statl_mimeft = nil
              end
            end)
          end
        )
      end)
    end

    local function set_statl_bname()
      local global_cwd = fn.getcwd(-1)

      for _, win in ipairs(api.nvim_list_wins()) do
        local max_width = math.floor(api.nvim_win_get_width(win) * 0.5)
        local buf = api.nvim_win_get_buf(win)
        local raw_name = api.nvim_buf_get_name(buf)
        local name

        if bo[buf].filetype == 'qf' then
          local wininfo = fn.getwininfo(win)[1]
          local is_loclist = wininfo and wininfo.loclist == 1
          local list = is_loclist and fn.getloclist(win, { title = 1 }) or fn.getqflist({ title = 1 })
          name = (list and list.title) or ''
        elseif raw_name == '' then
          name = ''
        elseif bo[buf].filetype == 'directory' then
          local clean_path = raw_name:gsub('/+$', '')
          local rel = vim.fs.relpath(global_cwd, clean_path)
          if rel == '.' then
            name = raw_name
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
      'User',
      {
        pattern = 'LargeFileUpdated',
        callback = set_statl_largef,
        group = augroup,
        desc = 'Update large file warning indicator in statusline (_virt_statusline)',
      }
    )

    ac(
      {
        'BufWinEnter',
        'FileType',
      },
      {
        callback = set_statl_mimeft,
        group = augroup,
        desc = 'Update filetype or MIME type indicator in statusline asynchronously (_virt_statusline)',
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
        'VimResume',
      },
      {
        callback = set_statl_encfmt,
        group = augroup,
        desc = 'Update non-UTF8 encoding and non-Unix line ending indicators in statusline (_virt_statusline)',
      }
    )

    ac(
      {
        'BufEnter',
        'BufWinEnter',
        'BufWritePost',
        'DirChanged',
        'QuickFixCmdPost',
        'VimResized',
        'WinEnter',
        'WinNew',
        'WinResized',
      },
      {
        callback = set_statl_bname,
        group = augroup,
        desc = 'Update truncated relative buffer names across all windows (_virt_statusline)',
      }
    )

    local saved_statusline_hl

    ac('FocusLost', {
      group = augroup,
      desc = 'Dim active statusline when terminal loses focus (_virt_statusline)',
      callback = function()
        saved_statusline_hl = api.nvim_get_hl(0, { name = 'StatusLine', link = true })
        api.nvim_set_hl(0, 'StatusLine', { link = 'StatusLineNC' })
      end,
    })

    ac('FocusGained', {
      group = augroup,
      desc = 'Restore active statusline highlight when terminal gains focus (_virt_statusline)',
      callback = function()
        if saved_statusline_hl then
          api.nvim_set_hl(0, 'StatusLine', saved_statusline_hl)
          saved_statusline_hl = nil
        end
      end,
    })
  end,
}
