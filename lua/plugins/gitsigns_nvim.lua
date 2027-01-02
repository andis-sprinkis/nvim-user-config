local M = {
  'https://github.com/lewis6991/gitsigns.nvim',
  branch = 'main',
  commit = 'af9d944f1975414b5642cc189fb80af65f04d547',
  config = function()
    require('gitsigns').setup {
      sign_priority = 11,
      attach_to_untracked = true
    }

    local api = vim.api

    local ft_ignore_git = { 'lazy', 'mason', 'man', 'help', 'qf' }

    local augroup = vim.api.nvim_create_augroup("gitsigns_nvim_user", { clear = true })

    local function update_statl_git(args)
      local buf = args.buf
      if not api.nvim_buf_is_valid(buf) then
        return
      end

      if vim.tbl_contains(ft_ignore_git, vim.bo[buf].ft) then
        vim.b[buf].statl_git = nil
        return
      end

      local head = vim.b[buf].gitsigns_head or vim.g.gitsigns_head
      local status = vim.b[buf].gitsigns_status

      if head and status and status ~= '' then
        vim.b[buf].statl_git = head .. ' ' .. status
      else
        vim.b[buf].statl_git = head
      end

      if vim.fn.bufwinid(buf) ~= -1 then
        vim.cmd.redrawstatus()
      end
    end

    api.nvim_create_autocmd('BufEnter', {
      group = augroup,
      desc = 'Update statusline Git status on buffer enter (gitsigns, _virt_statusline)',
      callback = update_statl_git,
    })

    api.nvim_create_autocmd('User', {
      pattern = 'GitSignsUpdate',
      group = augroup,
      desc = 'Update statusline Git status on gitsigns update (gitsigns, _virt_statusline)',
      callback = update_statl_git,
    })
  end,
  event = 'VeryLazy'
}

return M
