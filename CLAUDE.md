# CLAUDE.md — Neovim Config (_david)

## Working rules

- **Only push code when explicitly asked.** Stop after committing — never push on your own.
- **Every time any keymap changes, update `keymaps-terminal.md` and/or `keymaps-vscode.md`.**
- **Every keymap (new or edited) must have an explanatory comment above it, and keymaps must be separated by a blank line** — no back-to-back `vim.keymap.set` calls without a blank line between them.
- **When introducing a new plugin** (proposing to install it, comparing it to another, or just answering "what is plugin X") **include GitHub star count and popularity/reputation** — fetch real numbers instead of guessing, since they change over time.
- **When installing a new plugin, verify it runs cleanly on both axes before considering it done:**
  1. **VSCode vs Terminal** — either it loads without error in both, or it's guarded to the right environment (`if vim.g.vscode ~= nil then return end` for terminal-only, `if vim.g.vscode == nil then return end` for VSCode-only). Never let a terminal-only plugin crash the VSCode session.
  2. **Windows vs macOS** — no OS-specific breakage: watch for path separators (`\` vs `/`), hardcoded Unix paths (`~/`, `/tmp`), external tools that only ship on one OS (e.g. `xmllint`, `make`), and spawning `.cmd`/`.bat` on Windows via `vim.system` (route through `cmd.exe /c`). Guard OS-specific code with `vim.fn.has 'win32'`. If a machine of the other OS isn't available, verify by static analysis + simulation and note that end-to-end testing on the other OS is still pending.
- **Installing / removing a plugin → follow the full checklist in `PLUGIN-RULES.md`** (gate A → B → C).

## Overview

This is a personal Neovim config based on kickstart.nvim, running in **two environments**:

- **Terminal Neovim** — full plugin stack
- **VSCode with vscode-neovim** (`asvetliakov.vscode-neovim`) — mini.ai + mini.surround + mini.move + flash.nvim + guess-indent; editor commands are called via `vscode.action()`

## File structure

See `STRUCTURE.md` (shared with README) — imported below so it stays in context:

@STRUCTURE.md

## init.lua — Section layout

| Section | Content | Environment |
|---|---|---|
| 1 | `require 'options'` + shared keymaps | Both |
| 2 | vim.pack build hooks (PackChanged) | Terminal only |
| — | `require 'custom.plugins'` — loads all plugin files | — |
| 10 | Optional plugins (kickstart/plugins/) | Terminal only |

> Sections 3–9 have been split out into separate files under `lua/custom/plugins/`.

## Important patterns

### Environment detection
```lua
local is_vscode = vim.g.vscode ~= nil   -- used in files that behave differently per environment (e.g. editor/text-objects.lua)
```

### Guard for terminal-only files (early return)
```lua
if vim.g.vscode ~= nil then return end  -- place at the top of the file, before any other code
```

### Guard for VSCode-only files
```lua
if vim.g.vscode == nil then return end  -- e.g.: vscode.lua
```

### Calling a VSCode command
```lua
local vscode = require 'vscode'
local function act(cmd) return function() vscode.action(cmd) end end
-- Or use the shorthand helper in vscode.lua:
local function n(key, cmd, desc) vim.keymap.set('n', key, act(cmd), { desc = desc }) end
n('gd', 'editor.action.revealDefinition', 'Goto definition')
```

### Plugin manager
```lua
-- vim.pack is the built-in plugin manager (not lazy.nvim)
-- `gh 'user/repo'` → full GitHub URL. `gh` is a GLOBAL defined in lua/globals/init.lua
-- (loaded before plugins in init.lua), so plugin files call it directly — DON'T redeclare
-- `local function gh` per file. New shared globals: add to lua/globals/init.lua AND to
-- Lua.diagnostics.globals in lua/custom/plugins/lsp.lua.
vim.pack.add { gh 'user/repo' }

-- Update:           :PackUpdate
-- Check status:      :lua vim.pack.update(nil, { offline = true })
-- Reload config:     :ReloadConfig (no need to quit/reopen Neovim)
```

### Lazy-load (giảm startup)
`vim.pack` không tự lazy-load — plugin không cần cho khung hình đầu tiên thì dời `setup()` ra sau, theo mẫu đã dùng:
- **Theo sự kiện**: `nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, { once = true, callback = setup })` (ufo, colorizer), `InsertEnter` (luasnip), `CmdlineEnter` + keymap (diffview).
- **Theo keymap**: proxy `setmetatable({}, { __index = ... })` gọi `load()` rồi mới `require` (telescope `builtin`, ufo); file khác cần telescope thì gọi `require('custom.plugins.telescope').load()` trước.
- **Không cần ngay nhưng phải có**: `vim.schedule(function() require('x').setup(config) end)` (which-key, smear-cursor, neoscroll, todo-comments, scrollbar).
- **Plugin mà `plugin/` tự `require` nặng** (codesnap nạp lib native): `vim.pack.add(spec, { load = function() end })` rồi `packadd` khi dùng.
- Đo trước/sau bằng `./scripts/health.sh` (bước [4/4]). Không lazy-load: mason (thêm bin vào PATH trước khi LSP spawn), blink.cmp (capabilities cho LSP), noice (bắt message lúc startup), lualine/colorscheme (khung hình đầu).

### Plugin setup config (convention)
Every plugin file exposes its `setup()` options as a single `local config = {...}` block near the top (right after `vim.pack.add`), marked with a banner comment, then calls `setup(config)`. Keep this pattern when adding/editing a plugin so all tunable values live in one place at the top of each file.
```lua
vim.pack.add { gh 'user/repo' }

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  some_option = true,
}

require('plugin').setup(config)
```
- **Multiple `setup()` calls in one file** → give each its own descriptive variable (e.g. `move_config` in `editor/text-objects.lua`), not a shared `config`.
- **Empty `setup {}` / `setup()`** (no options) → leave as-is; wrapping an empty table adds noise with nothing to tune.
- **`setup()` guarded by an `if`** (e.g. `tools/claudecode.lua`) → declare `local config` inside that block, just before the call, to keep the guard intact.

## Quick search (type `/###`)

`###` markers are scattered across plugin files:

| Marker | File | Content |
|---|---|---|
| `### KEYMAPS CHUNG` | `init.lua` | j/k, {/}, buffer, save, indent, move lines, splits |
| `### MINI.AI` | `custom/plugins/coding/mini-ai.lua` | text objects: af/if (function), ac/ic (class), treesitter |
| `### MINI.SURROUND` | `custom/plugins/editor/text-objects.lua` | add/delete/replace surround |

## VSCode — Required extensions

| Extension | ID | Purpose |
|---|---|---|
| vscode-neovim | `asvetliakov.vscode-neovim` | Real Neovim embedded in VSCode |
| Which Key | `vspacecode.whichkey` | `\` → keymap hint menu |
| Find It Faster | `TomiTurtinen.find-it-faster` | leader ff/fF/fs/fS |
| Fuzzy Search | `jacobdufault.fuzzy-search` | leader / |
| Bookmarks | `alefragnani.Bookmarks` | leader m* |
| Harpoon | `tobias-z.vscode-harpoon` | leader h* |
| Project Manager | `alefragnani.project-manager` | leader p* |

> **Jump:** Use `flash.nvim` (a Neovim plugin) instead of Jumpy — `<leader>j`. Jumpy conflicts with vscode-neovim due to its `type` command hook.

> **Note:** `vscodevim.vim` must be disabled if installed — the two extensions conflict.
> Run: `code --disable-extension vscodevim.vim`

> **Which Key:** the `\` trigger is set in `keybindings.json` (not Lua) so that
> vspacecode.whichkey works correctly with vscode-neovim.

## Adding a new LSP server

Open `lua/custom/plugins/lsp.lua`, find `local servers = {`, and add to it:
```lua
local servers = {
  ts_ls = {},
  pyright = {},   -- new
  -- ...
}
```
Mason will install it automatically on the next Neovim restart.

## Adding a new formatter

Open `lua/custom/plugins/formatting/conform.lua`, find `formatters_by_ft`:
```lua
formatters_by_ft = {
  python = { 'black' },  -- new
  -- ...
}
```

## Enabling an optional plugin

- **`kickstart/plugins/*.lua`** (opt-in): uncomment its `require` in Section 10 of `init.lua`.
  ```lua
  require 'kickstart.plugins.lint'
  ```
  Then restart Neovim.
- **subfolders under `custom/plugins/`** (`editor/`, `coding/`, `colorscheme/`, `formatting/`, `ui/`, `treesitter/`) — always auto-loaded, no Section 10 toggle: if the file has a local `enabled`/`active` flag (e.g. `ui/bufferline.lua`, `colorscheme/*.lua`), flip it. Otherwise the plugin is already active by virtue of being in the directory.

## Formatting Lua code

```bash
~/.local/share/nvim/mason/bin/stylua init.lua lua/**/*.lua
```

## Kiểm tra config (health check)

```bash
./scripts/health.sh
```
Chạy headless (không cần mở Neovim), 4 bước: [1] load config bắt lỗi startup → [2] `luac -p` parse toàn bộ `.lua` → [3] `:checkhealth` đếm ERROR/WARNING → [4] đo startup (trung vị 5 lần, chỉ để theo dõi, không fail). Exit code 0 nếu sạch, khác 0 nếu có ERROR/parse fail → dùng được trong pre-commit / CI. Nên chạy sau khi sửa config hoặc thêm/sửa plugin.

- **Pre-commit hook** (`.githooks/pre-commit`): tự chạy `health.sh` khi commit có đụng `init.lua`/`lua/`/`nvim-pack-lock.json`/`scripts/`; fail → commit bị chặn. Bật một lần cho mỗi clone (Mac và Windows): `git config core.hooksPath .githooks`.
- **CI** (`.github/workflows/health.yml`): chạy `health.sh` trên `ubuntu-latest` + `windows-latest` (Neovim v0.12.2) mỗi lần push đụng config — đây là chỗ kiểm trục Windows thay cho máy thật. Nâng Neovim trên máy dev thì sửa `version:` trong workflow theo.
- **Máy mới (nhất là Windows):** chạy `nvim -u NONE --headless -l scripts/pack-install.lua` trước lần mở nvim đầu tiên. `vim.pack` cài cả lockfile trong một lần chờ cứng 120s, git clone chậm trên Windows sẽ timeout và để lại plugin cài dở; script cài theo đợt 8 plugin và vẫn chạy build hook (`lua/custom/pack-build.lua`).
