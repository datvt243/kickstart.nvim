# Cấu trúc thư mục

> Nguồn duy nhất cho cây file — `README.md` và `CLAUDE.md` đều trỏ về đây.
> Thêm / xoá / đổi tên file trong `lua/` → cập nhật cây này trong cùng commit.

```
init.lua                        — shared keymaps, require custom.pack-build, load plugins
nvim-pack-lock.json             — vim.pack lockfile: pin revision từng plugin (commit vào git)
lua/
  options.lua                    — vim.g/vim.o/vim.opt (leader keys, core options, swapfile, autosave); required by init.lua
  globals/init.lua               — global helper methods dùng chung (vd: `gh`); required by init.lua TRƯỚC khi load plugin
  custom/pack-build.lua         — PackChanged build hook (make / :TSUpdate / npm install); dùng chung cho init.lua + scripts/pack-install.lua
  custom/plugins/               — plugin files (auto-loaded recursively by init.lua)
    init.lua                    — auto-loader: requires every .lua file in the tree (incl. subfolders)
    dashboard.lua                — dashboard-nvim: welcome screen (terminal)
    lsp.lua                     — nvim-lspconfig + Mason + fidget + lazydev (terminal)
    telescope.lua                — Telescope fuzzy finder (terminal)
    vscode.lua                  — VSCode keymaps via vscode.action() (VSCode only)
    editor/                     — editing behavior / motion plugins, always auto-loaded (no opt-in toggle)
      flash.lua                 — flash.nvim: jump nhanh bằng s/S/<leader>j (both)
      text-objects.lua          — mini.surround + mini.move + guess-indent (both)
      neoscroll.lua              — neoscroll.nvim: smooth scrolling (terminal)
      smear-cursor.lua          — smear-cursor.nvim: animate con trỏ hiệu ứng smear/vệt kéo (terminal)
      scrollbar.lua              — nvim-scrollbar: git change/diagnostics on the scrollbar (terminal)
      indent_line.lua           — [ENABLED] indent guides (terminal)
      whichkey.lua              — which-key.nvim: keymap hints when pressing leader (terminal)
      trouble.lua               — trouble.nvim: diagnostics/quickfix/loclist/LSP refs list, <leader>x* (terminal)
      goto-preview.lua          — goto-preview.nvim: peek definition/type/impl/decl/refs editable,
                                    gp/gpt/gpi/gpD/gpr/gP/Esc (terminal)
      todo-comments.lua         — todo-comments.nvim: highlight TODO/FIXME/NOTE/HACK/WARN (terminal)
      ufo.lua                   — nvim-ufo: fold code theo scope (treesitter), zR/zM/zr/zm/zK — marker ### UFO KEYMAPS (terminal)
    coding/                     — language/code-writing helper plugins, always auto-loaded (no opt-in toggle)
      ts-comments.lua           — ts-comments.nvim: accurate comment string via treesitter (terminal)
      mini-ai.lua               — mini.ai: text objects mở rộng (both)
      autopairs.lua             — nvim-autopairs: auto-close brackets (terminal)
      blink-cmp.lua             — blink.cmp: autocomplete engine, marker `### BLINK.CMP KEYMAPS` (terminal)
      luasnip.lua               — LuaSnip: snippet engine, nguồn snippet cho blink.cmp (terminal)
      lazydev.lua               — lazydev.nvim: lua_ls type cho Neovim config/plugin (terminal)
    colorscheme/                — colorscheme + theme-adjacent UI plugins, always auto-loaded (no opt-in toggle)
      tokyonight.lua            — [INACTIVE] tokyonight.nvim: colorscheme, full setup options (terminal)
      catppuccin.lua            — [ACTIVE] catppuccin.nvim: colorscheme, full setup options (terminal)
    formatting/                 — code-formatting plugins, always auto-loaded (no opt-in toggle)
      conform.lua               — conform.nvim: formatter, <leader>qf/qF/qc (terminal)
    ui/                         — small standalone UI plugins, always auto-loaded (no opt-in toggle)
      icons.lua                 — mini.icons: icon theo filetype, mock_nvim_web_devicons() — LOAD TRƯỚC (xem custom/plugins/init.lua)
      lualine.lua               — lualine.nvim: statusline, theme = 'auto' theo colorscheme active (terminal)
      noice.lua                 — noice.nvim: floating cmdline + notifications (terminal)
      bufferline.lua            — [DISABLED via `local enabled = false` in file] tab bar showing open buffers, themable;
                                    tabline global (không tách theo split) → xem winbar.lua để hiện tên file theo từng split (terminal)
      winbar.lua                — winbar built-in: hiện tên file ở đầu MỖI split, ẩn ở neo-tree/terminal/qf/help (terminal)
      render-markdown.lua       — render-markdown.nvim: render markdown ngay trong buffer khi edit .md (terminal)
      image.lua                 — snacks.nvim (module image + bigfile): xem ảnh trong buffer/markdown (cần ImageMagick cho ảnh không phải png); file lớn → ft `bigfile`, tắt treesitter/LSP/colorizer/ibl/ufo (terminal)
      colorizer.lua             — nvim-colorizer.lua (catgoose): tô màu theo giá trị màu hex/rgb/hsl/tên/Tailwind (terminal)
    treesitter/                 — syntax parsing, always auto-loaded (no opt-in toggle)
      treesitter.lua            — nvim-treesitter (terminal)
      autotag.lua               — nvim-ts-autotag: auto-close/rename cặp thẻ HTML/JSX/TSX (terminal)
    tools/                      — external tool integrations, always auto-loaded (no opt-in toggle)
      claudecode.lua            — Claude Code integration (terminal)
      project.lua               — project.nvim: auto-detect root + Telescope picker; tự đóng buffer
                                    chưa sửa khi đổi project qua <leader>sp; bỏ qua node_modules (terminal)
      terminal.lua              — toggleterm.nvim: small terminal at the bottom (terminal)
      codesnap.lua              — codesnap.nvim: capture code as an image (terminal)
      import-cost.lua           — vim-import-cost: shows KB per JS/TS import (terminal)
      diffview.lua              — diffview.nvim: panel diff/file history, <leader>gv/gl/gL (terminal)
      ui5.lua                   — ui5-language-assistant: LSP cho SAPUI5/OpenUI5 XML views (completion
                                    theo UI5 metadata); cài thủ công qua npm, không qua Mason — xem comment
                                    đầu file. Dùng kèm ui5-lsp-wrapper.js (bridge IPC → stdio) (terminal)
  kickstart/plugins/            — optional plugins (uncomment in Section 10 to enable)
    debug.lua                   — DAP debugger
    gitsigns.lua                — [ENABLED] full git keymaps
    lint.lua                    — linter
    neo-tree.lua                — [ENABLED] advanced file explorer: \, <leader>e, <leader>ee
  health.lua                    — config health check
scripts/
  health.sh                     — health check headless 4 bước (load, parse, :checkhealth, startup)
  pack-install.lua              — cài plugin theo lockfile từng đợt 8 cái (máy mới, nhất là Windows)
.githooks/pre-commit            — chạy health.sh khi commit đụng config (bật: git config core.hooksPath .githooks)
.github/workflows/
  health.yml                    — CI: health.sh trên ubuntu + windows
  stylua.yml                    — check format (chỉ chạy trên repo gốc nvim-lua/kickstart.nvim)
agent-hub/                      — bộ nhớ quy trình cho Claude Code (diagram, evidence, doctrine) — không phải config
README.md · INSTALL.md · STRUCTURE.md · PLUGIN-RULES.md · CLAUDE.md · keymaps-terminal.md · keymaps-vscode.md
```

> `custom/plugins/ui/icons.lua` is `require`d explicitly at the top of `custom/plugins/init.lua`, before the recursive loader runs — it calls `mini.icons`'s `mock_nvim_web_devicons()`, and every other plugin that calls `require('nvim-web-devicons')` (Telescope, Neo-tree, lualine, bufferline) needs that mock in place first. Directory-walk order isn't guaranteed, so don't remove this early require.
>
> Subfolders under `custom/plugins/` (`editor/`, `coding/`, `colorscheme/`, `formatting/`, `ui/`, `treesitter/`, ...) are loaded by the same recursive auto-loader — files there **cannot** be disabled by commenting a require in Section 10. To disable one, add a local `enabled`/`active` flag inside the file itself (see `bufferline.lua` for the pattern).
>
> **Switching colorscheme:** both `colorscheme/tokyonight.lua` and `colorscheme/catppuccin.lua` always run `vim.pack.add` + `.setup()` (so the plugin is always installed and configured). Which one actually gets applied is decided in `init.lua`, right after `require 'custom.plugins'`, via `local active_colorscheme = '...'` + `vim.cmd.colorscheme(active_colorscheme)`. To switch, change that string (e.g. `'catppuccin'` or `'tokyonight-night'`), then `:ReloadConfig` or restart.
