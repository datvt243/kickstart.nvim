-- LSP: nvim-lspconfig + Mason + fidget + tiny-inline-diagnostic (terminal only)
-- nvim-lspconfig: cấu hình LSP client cho từng ngôn ngữ (ts_ls, lua_ls, gopls, eslint...)
-- Mason (+ mason-lspconfig, mason-tool-installer): tự cài LSP server khai báo trong `servers`
-- fidget: hiển thị tiến trình LSP ở góc màn hình
-- tiny-inline-diagnostic: hiển thị lỗi/warning inline giống Error Lens (tắt virtual_text mặc định)
-- lazydev (type Neovim API cho lua_ls): xem lua/custom/plugins/coding/lazydev.lua
-- https://github.com/neovim/nvim-lspconfig
-- https://github.com/mason-org/mason.nvim
-- https://github.com/j-hui/fidget.nvim
-- https://github.com/rachartier/tiny-inline-diagnostic.nvim
-- Keymap nổi bật: gd/gk/grn/gra/grD, <leader>th toggle inlay hints — marker ### LSP KEYMAPS bên dưới

if vim.g.vscode ~= nil then return end

vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {}

vim.pack.add { gh 'rachartier/tiny-inline-diagnostic.nvim' }
require('tiny-inline-diagnostic').setup {}
vim.diagnostic.config { virtual_text = false }

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', {
    clear = true,
  }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, {
        buffer = event.buf,
        desc = 'LSP: ' .. desc,
      })
    end

    -- ### LSP KEYMAPS

    -- Nhảy đến nơi định nghĩa symbol (thay thế Ctrl+click)
    map('gd', vim.lsp.buf.definition, 'Goto definition')

    -- Đổi tên symbol và cập nhật tất cả references trong workspace
    map('grn', vim.lsp.buf.rename, 'Đổi tên symbol')
    -- Hiển thị danh sách code action tại cursor (quick fix, import thiếu, extract...)
    map('gra', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
    -- Xem tài liệu / kiểu của symbol dưới cursor trong popup
    -- K = mặc định của Neovim 0.10+; gk để dành cho mini.move (dời dòng lên, cặp với gj)
    map('K', vim.lsp.buf.hover, 'Hover documentation')
    -- Nhảy đến declaration (thường là prototype/header, khác với definition)
    map('grD', vim.lsp.buf.declaration, 'Goto declaration')

    -- Highlight tất cả references của symbol dưới cursor
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', {
        clear = false,
      })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-detach', {
          clear = true,
        }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds {
            group = 'kickstart-lsp-highlight',
            buffer = event2.buf,
          }
        end,
      })
    end

    -- Toggle inlay hints nếu LSP hỗ trợ
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      -- Bật/tắt inlay hints (hiển thị type annotation inline trong code)
      map(
        '<leader>th',
        function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled {
            bufnr = event.buf,
          })
        end,
        'Toggle Inlay Hints'
      )
    end
  end,
})

-- Danh sách LSP servers — Mason sẽ tự cài khi khởi động
-- Thêm/xóa server theo nhu cầu của project
---@type table<string, vim.lsp.Config>
local servers = {
  -- ts_ls + vue_ls chạy "hybrid mode": vue_ls lo phần template/CSS trong .vue,
  -- còn phần <script>/TS thì forward qua ts_ls nhờ plugin @vue/typescript-plugin
  -- (nằm sẵn trong package vue-language-server mà Mason cài) — xem lsp/vue_ls.lua
  -- trong nvim-lspconfig hoặc https://github.com/vuejs/language-tools/wiki/Neovim
  ts_ls = { -- TypeScript / JavaScript (+ phần <script> trong .vue qua @vue/typescript-plugin)
    filetypes = { 'javascript', 'javascriptreact', 'javascript.jsx', 'typescript', 'typescriptreact', 'typescript.tsx', 'vue' },
    init_options = {
      plugins = {
        {
          name = '@vue/typescript-plugin',
          location = vim.fn.stdpath 'data' .. '/mason/packages/vue-language-server/node_modules/@vue/language-server',
          languages = { 'vue' },
        },
      },
    },
  },
  vue_ls = {}, -- Vue SFC: template/directive/component-tag nav (gd đến component .vue) — dùng chung ts_ls ở trên
  html = {}, -- HTML tag/attribute completion
  tailwindcss = {}, -- Tailwind class completion, color preview, hover CSS
  -- Go: chỉ bật khi máy có Go toolchain — thiếu `go` thì Mason không cài được gopls
  -- và :checkhealth báo "'gopls' is not executable"
  gopls = vim.fn.executable 'go' == 1 and {} or nil,
  cds_lsp = {}, -- SAP CAP: CDS (Core Data Services) — Mason cài package "cds-lsp" (npm @sap/cds-lsp, proprietary)
  harper_ls = { -- Grammar/spell check offline (Rust) — https://writewithharper.com
    settings = {
      ['harper-ls'] = {
        -- Chỉ kiểm tra ở comment/markdown/text để không quấy rầy code
        linters = {
          -- Tắt spell + viết hoa đầu câu vì hay báo sai với comment/markdown tiếng Việt
          SpellCheck = false,
          SentenceCapitalization = false,
        },
      },
    },
  },
  -- Lint JS/TS; không override on_attach vì on_attach gốc tạo lệnh LspEslintFixAll (fix-on-save ở LspAttach bên dưới)
  eslint = {},
  stylua = {}, -- Formatter Lua (dùng bởi conform.nvim)
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end
      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = {
          version = 'LuaJIT',
          path = { 'lua/?.lua', 'lua/?/init.lua' },
        },
        workspace = {
          checkThirdParty = false,
          library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), { '${3rd}/luv/library', '${3rd}/busted/library' }),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = {
        format = {
          enable = false,
        },
        diagnostics = {
          -- Global method dùng chung khai báo ở lua/globals/init.lua — báo cho lua_ls
          -- biết để không cảnh báo "undefined global". Thêm global mới thì bổ sung vào đây.
          globals = { 'gh', 'once' },
        },
      },
    },
  },
}

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

require('mason').setup {}

local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  -- Formatter dùng trong conform.lua — khai báo ở đây để Mason tự cài (không thì máy mới thiếu
  -- binary → conform báo "not executable", đúng lỗi gặp trên máy Windows lần đầu setup)
  'stylua', -- format Lua (dùng qua CLI trong docs + fallback)
  'prettierd', -- format JS/TS/JSX/TSX/vue/json/css/html
  -- Thêm tool khác nếu cần, vd: 'black', 'pyright'
})
require('mason-tool-installer').setup {
  ensure_installed = ensure_installed,
}

-- ESLint auto-fix khi lưu (LspEslintFixAll do on_attach gốc của lspconfig tạo cho buffer)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('eslint-fix-on-save', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client or client.name ~= 'eslint' then return end
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('eslint-fix-on-save-' .. event.buf, { clear = true }),
      buffer = event.buf,
      command = 'LspEslintFixAll',
    })
  end,
})

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end
