local M = {
  "_virt_gx",
  virtual = true,
  config = function()
    local fn = vim.fn
    local uv = vim.uv
    local km = vim.keymap.set
    local notify = vim.notify

    -- Properly anchored Lua patterns (using `.*` instead of glob `*`)
    local editor_mime = {
      '^text/.*',
      '^inode/directory$',
      '^inode/empty$',
      '^image/svg%+xml$',
      '^application/xml$',
      '^application/.*json.*',
      '^application/xhtml.*',
      '^application/javascript$',
      '^application/x%-httpd%-php$',
      '^application/x%-wine%-extension%-ini$',
      '^application/x%-mswinurl$',
      '^application/x%-subrip$',
      '^application/x%-awk$',
    }

    local function escape_pattern(str)
      return (str:gsub('([%^%$%(%)%%%.%[%]%*%+%-%?])', '%%%1'))
    end

    local function create_uris_list(input)
      local uris_list = {}
      local hostname = uv.os_gethostname() or ''
      local escaped_host = escape_pattern(hostname)
      local home = fn.expand('~')
      local cwd = fn.getcwd()
      local buf_dir = fn.expand('%:p:h')

      for _, uri in ipairs(input) do
        if uri == '' then goto continue end

        local is_url = uri:match('^[%w%+%-%.]+://')
        if is_url and uri:match('^[%w%+%-%.]+://$') then goto continue end

        local is_furl = uri:sub(1, 7) == 'file://'
        local is_fp = (not is_url) or is_furl
        local variants

        if is_furl then
          uri = uri:gsub('^file://localhost/', '/', 1)
          if escaped_host ~= '' then
            uri = uri:gsub('^file://' .. escaped_host .. '/', '/', 1)
          end
          uri = uri:gsub('^file://', '', 1)
          uri = uri:gsub('#.*', '', 1)
          uri = uri:gsub('%?.*', '', 1) -- Escaped `?` to avoid malformed pattern error
          uri = uri:gsub('%%([a-fA-F0-9][a-fA-F0-9])', function(hex)
            return string.char(tonumber(hex, 16))
          end)

          if uri == '' then goto continue end
        end

        if is_fp then
          if uri == '~' then
            uri = home
          else
            uri = uri:gsub('^~/', home .. '/', 1)
          end

          if uri:sub(1, 1) == '/' then
            variants = {
              uri,
              cwd .. uri,
              buf_dir .. uri,
            }
          else
            variants = {
              buf_dir .. '/' .. uri,
              cwd .. '/' .. uri,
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

    local function is_editor_mime(mime)
      for _, pat in ipairs(editor_mime) do
        if mime:match(pat) then
          return true
        end
      end
      return false
    end

    local function open_variant(variant, is_fp, with_vim_ui_open)
      if is_fp then
        local resolved = fn.resolve(variant)
        if not uv.fs_stat(resolved) then return false end

        if not with_vim_ui_open then
          local out = fn.system({ 'file', '--mime-type', '--brief', resolved })
          if vim.v.shell_error == 0 and is_editor_mime(vim.trim(out)) then
            vim.cmd.edit(fn.fnameescape(resolved))
            return true
          end
        end

        vim.ui.open(resolved)
        return true
      end

      vim.ui.open(variant)
      return true
    end

    local function open_uris(uris, with_vim_ui_open)
      local opened = {}

      for _, entry in ipairs(create_uris_list(uris)) do
        for _, variant in ipairs(entry.variants) do
          if open_variant(variant, entry.is_fp, with_vim_ui_open) then
            table.insert(opened, variant)
            break
          end
        end
      end

      if #opened > 0 then
        notify('Open: ' .. table.concat(opened, ', '))
      else
        notify('Nothing to open')
      end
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

    km('n', 'gx', function() open_uris_n(false) end, km_opt_normal)
    km('x', 'gx', function() open_uris_x(false) end, km_opt_normal)
    km('n', 'gX', function() open_uris_n(true) end, km_opt_system)
    km('x', 'gX', function() open_uris_x(true) end, km_opt_system)
  end,
  keys = {
    { "gx", mode = { "n", "x" } },
    { "gX", mode = { "n", "x" } },
  },
}

return M
