# Neovim Config — _david

Config Neovim cá nhân dựa trên [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim), chạy được ở **hai môi trường**:

- **Terminal Neovim** — full plugin stack (LSP, Telescope, Treesitter, blink.cmp, flash.nvim...)
- **VSCode + vscode-neovim** — mini.ai + mini.surround + mini.move + flash.nvim + keymaps qua `vscode.action()`

## Mục lục

- [Cài đặt](#cài-đặt)
- [Plugin manager](#plugin-manager)
- [Cấu trúc](#cấu-trúc)
- [Keymaps nổi bật](#keymaps-nổi-bật)
- [Thêm LSP server](#thêm-lsp-server)
- [Format Lua](#format-lua)
- [VSCode — Extensions cần cài](#vscode--extensions-cần-cài)

## Cài đặt

Hướng dẫn đầy đủ cho **Windows / macOS / Linux** (tool cần cài, clone, cài plugin lần đầu, kiểm tra): xem **[INSTALL.md](INSTALL.md)**.

## Plugin manager

Dùng **`vim.pack`** — plugin manager tích hợp sẵn trong Neovim (không dùng lazy.nvim):

```bash
:PackUpdate          # cập nhật plugin
:lua vim.pack.update(nil, { offline = true })   # xem trạng thái
:ReloadConfig         # reload toàn bộ config, không cần thoát/vào lại
```

## Cấu trúc

Cây thư mục + vai trò từng file: xem **[STRUCTURE.md](STRUCTURE.md)** (dùng chung với `CLAUDE.md`).

## Keymaps nổi bật

> Xem đầy đủ tại 
 - [`keymaps-terminal.md`](keymaps-terminal.md) (Terminal Neovim) 
 - [`keymaps-vscode.md`](keymaps-vscode.md) (VSCode)

## Thêm LSP server

Mở `lua/custom/plugins/lsp.lua`, thêm vào `local servers = { ... }`:

```lua
pyright = {},
```

Mason sẽ tự cài khi khởi động lại.

## Format Lua

```bash
~/.local/share/nvim/mason/bin/stylua init.lua lua/**/*.lua
```

## VSCode — Extensions cần cài

| Extension | ID |
|---|---|
| vscode-neovim | `asvetliakov.vscode-neovim` |
| Which Key | `vspacecode.whichkey` |
| Find It Faster | `TomiTurtinen.find-it-faster` |
| Fuzzy Search | `jacobdufault.fuzzy-search` |
| Bookmarks | `alefragnani.Bookmarks` |
| Harpoon | `tobias-z.vscode-harpoon` |
| Project Manager | `alefragnani.project-manager` |

> Disable `vscodevim.vim` nếu đã cài: `code --disable-extension vscodevim.vim`

> **Jump:** Dùng `flash.nvim` (Neovim plugin) thay Jumpy — `<leader>j`. Jumpy bị bỏ vì conflict với vscode-neovim do hook `type` command.
