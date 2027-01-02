local lsp = vim.lsp
local env = require("env")

local M = {
  'https://github.com/mason-org/mason.nvim',
  branch = 'main',
  commit = '2a6940af80375532e5e9e7c1f2fc6319a1b7a69d',
  enabled = env.sys_reqr.lsp_plugins,
  init = function()
    vim.lsp.log.set_level("OFF")
  end,
  config = function()
    local diagnostic = vim.diagnostic
    local lspbuf = lsp.buf
    local b = vim.b
    local bo = vim.bo
    local api = vim.api
    local km = vim.keymap.set

    local augroup = vim.api.nvim_create_augroup("mason_nvim_user", { clear = true })

    diagnostic.config({
      severity_sort = true,
      virtual_lines = {
        current_line = true
      },
    })

    -- https://github.com/mason-org/mason-registry/tree/main/packages

    local lsp_servers = {
      'awk_ls@0.10.6',
      'bashls@5.8.1',
      -- 'clangd@23.1.0',
      'cssls@4.10.0',
      -- 'dockerls@0.15.0',
      'eslint@4.10.0',
      'html@4.10.0',
      'jsonls@4.10.0',
      'lua_ls@3.19.4',
      -- 'pylsp@1.15.0?extra=all',
      'ruff@0.17.8',
      'stylelint_lsp@1.2.0',
      'ts_ls@6.1.0',
      'yamlls@2.0.0',
    }

    if env.sys_reqr.lsp_neocmake then table.insert(lsp_servers, 'neocmake@v0.10.2') end
    if env.sys_reqr.lsp_asm then table.insert(lsp_servers, 'asm_lsp@0.10.1') end

    local linters_formatters = {
      'asmfmt@v1.3.2',
      'prettier@3.10.3',
      'shellcheck@v0.11.0',
      'checkmake@v0.3.2',
    }

    -- Default keymaps (doc/lsp.txt):
    -- "grn" is mapped in Normal mode to |vim.lsp.buf.rename()|
    -- "gra" is mapped in Normal and Visual mode to |vim.lsp.buf.code_action()|
    -- "grr" is mapped in Normal mode to |vim.lsp.buf.references()|
    -- "gri" is mapped in Normal mode to |vim.lsp.buf.implementation()|
    -- "gO" is mapped in Normal mode to |vim.lsp.buf.document_symbol()|
    -- CTRL-S is mapped in Insert mode to |vim.lsp.buf.signature_help()|
    -- |K| is mapped to |vim.lsp.buf.hover()| unless |'keywordprg'| is customized or a custom keymap for `K` exists.

    km(
      'n',
      '<Leader>d',
      diagnostic.open_float,
      { desc = 'Show diagnostics in a floating window (LSP)' }
    )
    km(
      'n',
      'grP',
      function()
        diagnostic.jump({ count = -1, float = false })
      end,
      { desc = 'Move to the previous diagnostic in the current buffer (LSP)' }
    )
    km(
      'n',
      'grN',
      function()
        diagnostic.jump({ count = 1, float = false })
      end,
      { desc = 'Move to the next diagnostic in the current buffer (LSP)' }
    )
    km(
      'n',
      '<Leader>q',
      diagnostic.setloclist,
      { desc = 'Add buffer diagnostics to the location list (LSP)' }
    )

    local function buf_format()
      lspbuf.format({ async = true })
    end

    local on_attach = function(client, bufnr)
      -- :help vim.lsp.buf.*
      km(
        'n',
        'grl',
        lspbuf.declaration,
        { buffer = bufnr, desc = 'Jump to the declaration of the symbol under the cursor (LSP)' }
      )
      km(
        'n',
        'grd',
        lspbuf.definition,
        { buffer = bufnr, desc = 'Jump to the definition of the symbol under the cursor (LSP)' }
      )
      km(
        'n',
        'grt',
        lspbuf.type_definition,
        { buffer = bufnr, desc = 'Jump to the definition of the type of the symbol under the cursor (LSP)' }
      )

      local server_capabilities = client.server_capabilities

      if server_capabilities.documentFormattingProvider then
        km(
          'n',
          'grf',
          buf_format,
          { buffer = bufnr, desc = 'Format a buffer using the attached LSP (LSP)' }
        )
      end

      if server_capabilities.documentRangeFormattingProvider then
        km(
          'v',
          'grf',
          buf_format,
          { buffer = bufnr, desc = 'Format the range using the attached LSP (LSP)' }
        )
      end
    end

    -- To use 'prettier' insead of the LSP formatting capabilities
    local function rm_formatting_capabilities(client, bufnr)
      local server_capabilities                           = client.server_capabilities

      server_capabilities.documentFormattingProvider      = false
      server_capabilities.documentRangeFormattingProvider = false

      on_attach(client, bufnr)
    end

    local fn_default_capabilities = require("cmp_nvim_lsp").default_capabilities

    lsp.config('*', {
      capabilities = fn_default_capabilities(),
      on_attach = on_attach,
    })

    lsp.config('lua_ls', {
      settings = {
        Lua = {
          telemetry = {
            enable = false,
          },
        },
      },
    })

    lsp.config('jsonls', {
      before_init = function(_, client_config)
        client_config.settings.json.schemas = require('schemastore').json.schemas()
      end,
      on_attach = rm_formatting_capabilities,
      settings = {
        json = {
          validate = { enable = true },
        },
      },
    })

    lsp.config('yamlls', {
      before_init = function(_, client_config)
        client_config.settings.yaml.schemas = require('schemastore').yaml.schemas()
      end,
      settings = {
        yaml = {
          schemaStore = {
            enable = false,
            url = ""
          },
        },
      },
    })

    lsp.config('cs_ls', {
      on_attach = rm_formatting_capabilities,
    })

    lsp.config('html', {
      on_attach = rm_formatting_capabilities,
    })

    lsp.config('ts_ls', {
      on_attach = rm_formatting_capabilities,
    })

    local clangd_capabilities = fn_default_capabilities()
    clangd_capabilities.offsetEncoding = { "utf-16" }

    lsp.config('clangd', {
      capabilities = clangd_capabilities,
    })

    require("mason").setup()

    require("mason-lspconfig").setup({ ensure_installed = lsp_servers })

    require('mason-null-ls').setup({ ensure_installed = linters_formatters })

    local null_ls = require('null-ls')

    null_ls.setup({
      sources = {
        null_ls.builtins.formatting.asmfmt,
        null_ls.builtins.formatting.prettier,
        null_ls.builtins.diagnostics.checkmake,
        null_ls.builtins.code_actions.gitsigns,
      },
      on_attach = function(client, bufnr)
        local server_capabilities = client.server_capabilities

        if server_capabilities.documentFormattingProvider then
          km(
            'n',
            'grf',
            buf_format,
            { buffer = bufnr, desc = 'Format a buffer using the attached LSP (null-ls)' }
          )
        end

        if server_capabilities.documentRangeFormattingProvider then
          km(
            'v',
            'grf',
            buf_format,
            { buffer = bufnr, desc = 'Format a buffer using the attached LSP (null-ls)' }
          )
        end
      end,
    })

    -- vim.api.nvim_create_autocmd('LspAttach', {
    --   callback = function()
    --     if vim.b.largef then
    --       vim.defer_fn(function()
    --         vim.cmd [[LspStop]]
    --         vim.notify(
    --           "LSP clients for the buffer were stopped because it is large."
    --         )
    --       end, 10)
    --     end
    --   end,
    --   group = augroup,
    --   desc = "TODO DESC (user)"
    -- })
    --

    local ft_ignore_lsp = { 'directory', 'fugitive', 'lazy', 'mason', 'man', 'help', 'qf', '' }

    local severity = diagnostic.severity
    local lsp_severity = {
      { severity.ERROR, 'E' },
      { severity.WARN,  'W' },
      { severity.INFO,  'I' },
      { severity.HINT,  'H' },
    }

    api.nvim_create_autocmd({ 'DiagnosticChanged', 'LspDetach' }, {
      group = augroup,
      desc = 'Update statusline LSP diagnostic counts (mason.nvim, _virt_statusline)',
      callback = function(args)
        local buf = args.buf
        if not api.nvim_buf_is_valid(buf) then
          return
        end

        if bo[buf].buftype ~= ''
            or vim.tbl_contains(ft_ignore_lsp, bo[buf].ft)
            or vim.tbl_isempty(lsp.get_clients({ bufnr = buf }))
        then
          vim.b[buf].statl_lsp = nil
          if vim.fn.bufwinid(buf) ~= -1 then
            vim.cmd.redrawstatus()
          end
          return
        end

        local counts = diagnostic.count(buf)
        local msg = {}

        for _, ty in ipairs(lsp_severity) do
          local n = counts[ty[1]] or 0
          if n > 0 then
            msg[#msg + 1] = ty[2] .. ':' .. n
          end
        end

        vim.b[buf].statl_lsp = #msg > 0 and table.concat(msg, ' ') or nil

        if vim.fn.bufwinid(buf) ~= -1 then
          vim.cmd.redrawstatus()
        end
      end,
    })
  end,
  dependencies = {
    'https://github.com/RRethy/vim-illuminate',
    {
      'https://github.com/b0o/schemastore.nvim',
      branch = 'main',
      commit = 'df82e0f927cbd20169265733d909b1c7042ce180',
    },
    {
      'https://github.com/jayp0521/mason-null-ls.nvim',
      branch = 'main',
      commit = '8e7806acaa87fae64f0bfde25bb4b87c18bd19b4',
    },
    'https://github.com/lewis6991/gitsigns.nvim',
    {
      'https://github.com/mason-org/mason-lspconfig.nvim',
      branch = 'main',
      commit = 'e17625cdc8c2650787467398e02c5d63a2cde966',
    },
    {
      'https://github.com/neovim/nvim-lspconfig',
      branch = 'master',
      commit = '443d92c6bea761ab54cdde46fb197a2b4d614bdd',
    },
    {
      'https://github.com/nvimtools/none-ls.nvim',
      branch = 'main',
      commit = '0b281893e36fe147077b49f022bf9cd78af3ad12',
      dependencies = {
        'https://github.com/nvim-lua/plenary.nvim',
        branch = 'master',
        commit = '74b06c6c75e4eeb3108ec01852001636d85a932b',
      }
    },
  }
}

return M
