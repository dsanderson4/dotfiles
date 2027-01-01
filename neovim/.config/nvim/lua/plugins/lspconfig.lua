-- LSP Plugins
return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {},
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      { 'williamboman/mason.nvim', config = true }, -- NOTE: Must be loaded before dependants
      'williamboman/mason-lspconfig.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)

          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Wrapped so snacks is only required when a key is pressed, and the
          -- picker doesn't receive the keymap's arguments as options.
          local pick = function(name)
            return function() require('snacks').picker[name]() end
          end

          map('gd', pick('lsp_definitions'), '[G]oto [D]efinition')

          map("grr", pick('lsp_references'), '[G]oto [R]eferences')
          map("gri", pick('lsp_implementations'), '[G]oto [I]mplementation')
          map("grt", pick('lsp_type_definitions'), 'Type [D]efinition')
          map("grn", vim.lsp.buf.rename, '[R]e[n]ame')
          map("gra", vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

          map('gsd', pick('lsp_symbols'), '[D]ocument [S]ymbols')
          -- Live by default: re-queries the server as you type, like
          -- Telescope's lsp_dynamic_workspace_symbols.
          map('gsw', pick('lsp_workspace_symbols'), '[W]orkspace [S]ymbols')
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local hi_group = vim.api.nvim_create_augroup("lspconfig-lsp-highlight", { clear = false })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
              buffer = event.buf,
              group = hi_group,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
              buffer = event.buf,
              group = hi_group,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd("LspDetach", {
              group = vim.api.nvim_create_augroup("lspconfig-lsp-detach", { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds({ group = "lspconfig-lsp-highlight", buffer = event2.buf })
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map('grh', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      local servers = {
        -- clangd = {},
        -- gopls = {},
        -- pyright = {},
        -- rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`ts_ls`) will work just fine
        -- ts_ls = {},
        --

        lua_ls = {
          -- cmd = {...},
          -- filetypes = { ...},
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
            },
          },
        },
      }

      require("mason").setup({
          registries = {
              "github:mason-org/mason-registry",
              "github:Crashdummyy/mason-registry",
          },
      })

      require('mason-lspconfig').setup {
        handlers = {
          function(server_name)
            require('lspconfig')[server_name].setup(server)
          end,
          lua_ls = function()
            require("lspconfig").lua_ls.setup({
              settings = {
                Lua = { completion = { callSnippet = "Replace" } },
              },
            })
          end,
        },
      }
    end,
  },
}
