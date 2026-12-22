# 2026-12-21 — review-bugfix-keymaps — DIFF

- Worker: implementer
- Version: 0.1.0
- Node: `review-bugfix-keymaps` (`haven/diagrams/dev-loop.prime-mermaid.md`)
- Plan: `evidence/implementer/2026-12-21/review-bugfix-keymaps-plan.md`
- Task (verbatim): see plan note.
- Branch: `master` (no branch yet — `/ship` step 0 creates `fix/review-bugfix-keymaps`)

## Hub bytes before: 77339

## Feature doc: none

## Prior fixes
none — `git log --oneline -n 5 -- lua/custom/plugins/lsp.lua lua/custom/plugins/tools/project.lua lua/custom/plugins/editor/goto-preview.lua lua/options.lua` touched none of these lines; `grep -rlE "goto-preview|project.lua|eslint|options.lua" evidence/implementer` → no hits.

## Diff
| File | Why |
|---|---|
| `lua/custom/plugins/lsp.lua` | `eslint = {}` (stop overriding lspconfig `on_attach`); new `LspAttach` autocmd (group `eslint-fix-on-save`) → buffer `BufWritePre` runs `LspEslintFixAll`; hover map `gk` → `K` |
| `lua/custom/plugins/tools/project.lua` | `exclude_dirs` for `/` and `\` node_modules; DirChanged autocmd removed → `close_clean_buffers()` called only from `<leader>sp` and only when the picked dir ≠ cwd; skips `buftype ~= ''` (terminal); Dashboard fallback counts only named/changed listed buffers |
| `lua/custom/plugins/editor/goto-preview.lua` | `post_open_hook` adds `WinClosed` (per-window augroup, clear) that deletes the buffer-local `<Esc>` |
| `init.lua` | `B` → `<leader>J`; `<leader>qq` → `<leader>xd`; terminal `<Esc><Esc>` → `<C-q>`; 8 paste maps → `vi?P`/`va?P`, `remap = true` on `piq`/`paq` (mini.ai `q`) |
| `lua/options.lua` | autosave split: `FocusLost` = `silent! wa`, `BufLeave` = `silent! update` |
| `lua/custom/plugins/vscode.lua` | `gk` → `K` (showHover); `<leader>q` → `<leader>xd` (problems) |
| `keymaps-terminal.md`, `keymaps-vscode.md` | rows for `<leader>J`, `K`, `<leader>xd`, `<C-q>`, paste-P note |
| `CLAUDE.md` | project.lua description line (no longer "DirChanged") |
| `agent-hub/haven/diagrams/dev-loop.prime-mermaid.md` | new row `review-bugfix-keymaps` IN_PROGRESS (NodeBeforeCode) |

## Command
`./scripts/health.sh` (repo root). Typecheck: `n/a — no TypeScript`.

## Output
```
[1/3] load config...
  ✓ OK
[2/3] parse .lua...
  ✓ OK (50 files)
[3/3] checkhealth...
  → 0 ERROR, 54 WARNING

DONE ✓ — không có lỗi
EXIT=0
```

Project probe (git repo `r1` with `node_modules/foo/package.json`; open a.ts, b.ts, then `:e node_modules/foo/index.d.ts`), script in session scratchpad `t.lua`.
BEFORE the fix (original code):
```
BEFORE cwd=r1 bufs=a.ts,b.ts
ERR vim/_core/editor.lua:0: nvim_exec2()[1]..BufEnter Autocommands for "*": Vim(append):Lua callback: /Users/_david/.config/nvim/lua/custom/plugins/ui/winbar.lua:15: Invalid buffer id: 15
AFTER cwd=foo bufs=
```
AFTER the fix (final code):
```
BEFORE cwd=r1 bufs=a.ts,b.ts
AFTER cwd=r1 bufs=a.ts,b.ts,index.d.ts
```

eslint on_attach source (`debug.getinfo(vim.lsp.config.eslint.on_attach,"S")`):
```
...re/nvim/site/pack/core/opt/nvim-lspconfig/lsp/eslint.lua:101
```
(`lsp/eslint.lua:101-102`: `on_attach = function(client, bufnr)` / `vim.api.nvim_buf_create_user_command(bufnr, 'LspEslintFixAll', ...`)

Keymap probe (`maparg`):
```
B=- | <leader>J=Ngắt dòng tại cursor | <leader>xd=Mở danh sách diagnostic | <leader>qq=- | t<C-q>=Thoát terminal mode | t<Esc><Esc>=- | gk=Move line up
```

Paste probe through the real mappings (`vim.cmd.normal(vim.keycode(lhs))`, register `+` = NEW, applied on "old1" then "old2"):
```
<Space>piq: a = "NEW" b = "NEW"
<Space>paq: a = NEW b = NEW
after delete last: listed=1 remaining(named|changed)=0
```
Earlier rhs-only comparison (`:normal viqp` vs `:normal viqP`):
```
viqp: a = "NEW" b = "old1"
viqP: a = "NEW" b = "NEW"
```

Autosave autocmds (`nvim_get_autocmds{group="options-autosave"}`):
```
BufLeave=silent! update
FocusLost=silent! wa
```

Windows glob check (`globtopattern` from project.nvim, `--clean`):
```
^.*%/node%_modules%/.*$
^.*%\node%_modules%\.*$
true      <- C:\proj\node_modules\foo matches the `\` pattern
true      <- /a/node_modules/foo matches the `/` pattern
false     <- /a/src does not match
```

## Lint (added after REOPEN `evidence/verifier/2026-12-21/review-bugfix-keymaps-reopen.md`)
Command (verbatim from `doctrine/MEMORY.md` Lint row): `~/.local/share/nvim/mason/bin/stylua --check init.lua lua/**/*.lua` (repo root, zsh glob), piped through `grep -E "^Diff in"`:
```
Diff in lua/custom/plugins/dashboard.lua:
Diff in lua/custom/plugins/tools/diffview.lua:
Diff in lua/custom/plugins/ui/winbar.lua:
Diff in lua/kickstart/plugins/gitsigns.lua:
EXIT=1
```
4 files = baseline `4 errors on master @ 4d924e0`; none of them is touched by this diff.
Touched files only: `~/.local/share/nvim/mason/bin/stylua --check init.lua lua/options.lua lua/custom/plugins/lsp.lua lua/custom/plugins/tools/project.lua lua/custom/plugins/editor/goto-preview.lua lua/custom/plugins/vscode.lua`:
```
EXIT=0
```

## Acceptance
| Criterion | Evidence |
|---|---|
| 0. Lint ≤ baseline, touched files clean | full run: 4 `Diff in` (dashboard, diffview, winbar, gitsigns — none touched) = baseline 4; touched-only run `EXIT=0` |
| 1. health.sh exits 0 | `→ 0 ERROR, 54 WARNING`, `DONE ✓`, `EXIT=0` |
| 2. node_modules open keeps cwd + buffers | AFTER probe: `cwd=r1 bufs=a.ts,b.ts,index.d.ts` (before fix: `cwd=foo bufs=` + winbar ERR) |
| 3. eslint uses lspconfig on_attach; fix-on-save calls LspEslintFixAll | `nvim-lspconfig/lsp/eslint.lua:101`; `lsp.lua` LspAttach autocmd `command = 'LspEslintFixAll'`. Not run against a live ESLint server (no JS project in this pass) |
| 4. goto-preview Esc removed on WinClosed | code read only: `goto-preview.lua` hook → `WinClosed` `pattern = tostring(preview_win)` → `pcall(vim.keymap.del, 'n', '<Esc>', { buffer = preview_buf })`. No headless UI probe |
| 5. keymaps | keymap probe line above; `K` hover is buffer-local on LspAttach (not probed — needs a live LSP); vscode.lua `n('K', 'editor.action.showHover', ...)`, `n('<leader>xd', 'workbench.actions.view.problems', ...)` |
| 6. paste keeps register | `<Space>piq: a = "NEW" b = "NEW"`, `<Space>paq: a = NEW b = NEW` |
| 7. autosave | `BufLeave=silent! update`, `FocusLost=silent! wa` |
| 8. keymap docs same diff | `git diff --stat`: `keymaps-terminal.md | 10`, `keymaps-vscode.md | 8` |
| 9. comments per code-comments.md | every added comment is a one-line `--` WHY (Lua has no `//`/`/** */`; the repo convention is `--`): project.lua (DirChanged reason, `\` Windows form, terminal skip, [No Name] count, re-pick), goto-preview.lua (real-buffer map, per-window augroup), init.lua (`<leader>J` vs `B`, paste `P`, `remap` for mini.ai, `<C-q>` reason), options.lua (BufLeave reason), lsp.lua (eslint on_attach, `K`). No issue refs, no narrated history |

## Supersedes: none
## Still open: none

## Review
`/code-review medium` on the working-tree diff (10 findings):
1. VSCode `\` whichkey makes `<leader>J`/`<leader>xd` unreachable → **false positive**: `vscode/keybindings.json:32-34` binds only `\` to `whichkey.show`; mapleader is Space (`lua/options.lua:5`), so `<Space>J`/`<Space>xd` reach Neovim.
2. Dashboard fallback never fires (auto [No Name]) → **fixed** (count named|changed; probe `remaining(named|changed)=0`).
3. `exclude_dirs` ignores Windows `\` → **fixed** (added `[[*\\node_modules\\*]]`; glob check above). End-to-end on Windows still pending.
4. `piq`/`paq` noremap can't use mini.ai `iq` → **fixed** (`remap = true`; paste probe via real mapping).
5. ESLint fix now actually runs on every BufLeave/FocusLost save (sync request) → accepted, moved to Noticed.
6. Nested same-buffer previews: closing inner removes Esc for outer → moved to Noticed (edge case).
7. `nvim_buf_delete` errors on terminal buffers → **fixed** (skip `buftype ~= ''`).
8. Re-picking current project closes buffers → **fixed** (`switching` guard).
9. Re-entering preview stacks WinClosed autocmds → **fixed** (per-window augroup, `clear = true`).
10. `K` maps duplicate built-in defaults → **false positive / kept on purpose**: explicit map keeps the which-key `desc` and the documented key consistent in both environments.

## Noticed, not done
- ESLint fix-on-save is synchronous (`request_sync`); with autosave on BufLeave it can add latency per window switch on modified JS/TS buffers. Not measured.
- goto-preview nested same-file previews (finding 6).
- 54 checkhealth WARNINGs: count identical across every run in this pass; true pre-diff baseline not measured.
- `lua/custom/plugins/tools/terminal.lua:20` maps `<leader>tt` in terminal mode → every Space typed in a terminal waits `timeoutlen`. Out of scope.
- `vscode/settings.json` still holds vscodevim-style `vim.*` bindings (`g k` → showHover, `<leader> p i q` → `viqp`); vscodevim is disabled, so inactive. Not touched.
- No feature doc for keymaps/LSP — suggest `/worker analyst "document keymaps"`.

## Dead ends
- Headless repro with stdout + `qa!` hung (background task stopped); switched to writing a log file + `os.exit`.
- First paste probe used `setreg('"')`; with `clipboard=unnamedplus` the paste read `+` → output `viqP: a = "old2" b = "old2"`; redone with `setreg('+')`.
- `nvim_feedkeys('<Space>piq')` probe returned garbage (`a = "oBAX DW TESTq2ld2"`), keys swallowed in headless; redone with `vim.cmd.normal(vim.keycode(lhs))`.

## 2-axis check
- VSCode vs Terminal: lsp/project/goto-preview files keep their `vim.g.vscode ~= nil` guard; shared init.lua maps work in both; vscode.lua overrides `<leader>xd`/`K` with VSCode commands. Not run inside VSCode.
- Windows vs macOS: `\` exclude pattern added; `vim.fs.normalize` for the cwd compare. Not run on Windows.

## Seal gate
none in this pass — operator chose "Chạy verifier rồi ship"; commit/push happen in `/ship`.
