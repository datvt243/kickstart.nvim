# 2026-12-22 — perf-lazy-load — DIFF

- Worker: implementer
- Version: 0.1.0
- Node: `perf-lazy-load` (`haven/diagrams/dev-loop.prime-mermaid.md`)
- Plan: `evidence/implementer/2026-12-22/perf-lazy-load-plan.md`
- Branch: `master` (`/ship` step 0 will create `fix/perf-lazy-load`)

## Hub bytes before: 77593
## Feature doc: none
## Prior fixes: n/a (perf)

## Diff
| File | Why |
|---|---|
| `lua/globals/init.lua` | new global `once(fn)`: run-once guard, retries after error, ignores re-entrant call |
| `lua/custom/plugins/lsp.lua` | `Lua.diagnostics.globals = { 'gh', 'once' }` (CLAUDE.md rule for new globals) |
| `lua/custom/plugins/telescope.lua` | setup+extensions in `load = once(...)`; `package.preload` hook for `telescope`/`telescope.builtin`/`telescope.command` (load real file via `vim.loader.find`, put in `package.loaded`, then `load()`); `vim.ui.select` stub → loads telescope, falls back to native if ui-select fails; `builtin` proxy table |
| `lua/custom/plugins/tools/codesnap.lua` | `vim.pack.add(..., { load = function() end })`; patches + setup + `source plugin/codesnap.lua` inside `load = once(...)` after `packadd!`; keymaps call `load()` first (Lua callback keeps visual mode) |
| `lua/custom/plugins/tools/diffview.lua` | setup in `once`, triggered by `CmdlineEnter` (once) or the 3 keymaps (`diffview 'Cmd'` wrapper) |
| `lua/custom/plugins/editor/ufo.lua` | setup in `once`, `BufReadPre`/`BufNewFile` once; keymaps via proxy table |
| `lua/custom/plugins/ui/colorizer.lua` | setup on `BufReadPre`/`BufNewFile` once |
| `lua/custom/plugins/coding/luasnip.lua` | removed empty `setup {}` (defaults; blink requires luasnip itself) |
| `editor/{smear-cursor,neoscroll,todo-comments,whichkey,scrollbar}.lua` | `setup` wrapped in `vim.schedule` |
| `scripts/health.sh` | step [4/4] startup median (no fail; warns if no log; median of actual count); labels 1/4..3/4 |
| `CLAUDE.md` | health.sh 4 steps; new "Lazy-load" pattern section incl. what must stay eager |
| `agent-hub/haven/diagrams/dev-loop.prime-mermaid.md` | row `perf-lazy-load` IN_PROGRESS |

Plan items NOT done, with measurement:
- [2] render-markdown / image: not deferred — `require('custom.plugins.ui.render-markdown')` 2.8ms, `ui.image` 0.9ms; render-markdown's own `plugin/` file is sourced anyway. Low gain.
- [5] mason: must stay eager (adds mason bin to PATH before LSP spawns on the first FileType). Startup profile: `require('mason')` 3.9ms, `require('mason-registry')` 0.56ms (tool-installer) → skipped.
- [6] `can_compile()` memo: only a few `executable()` calls, not visible in profile → skipped. `.ts` open profile done (see Output).

## Command
`./scripts/health.sh` (repo root). Typecheck: `n/a — no TypeScript`.
Lint: `~/.local/share/nvim/mason/bin/stylua --check init.lua lua/**/*.lua`.

## Output
health.sh (final code):
```
[1/4] load config...
  ✓ OK
[2/4] parse .lua...
  ✓ OK (50 files)
[3/4] checkhealth...
  → 0 ERROR, 54 WARNING
[4/4] startup time...
  → 141 ms (trung vị 5 lần, headless)

DONE ✓ — không có lỗi
EXIT=0
```
Lint (final code):
```
Diff in lua/custom/plugins/dashboard.lua:
Diff in lua/custom/plugins/tools/diffview.lua:
Diff in lua/custom/plugins/ui/winbar.lua:
Diff in lua/kickstart/plugins/gitsigns.lua:
```
= baseline 4. `dashboard.lua` has no diff in this node (`git diff --quiet` → "dashboard.lua project.lua: no diff"). `diffview.lua` is touched: stylua changed-lines HEAD=14 NOW=14 (pre-existing trailing spaces only). Touched-only check `stylua --check lua/globals/init.lua lua/custom/plugins/telescope.lua lua/custom/plugins/tools/codesnap.lua lua/custom/plugins/editor/ufo.lua lua/custom/plugins/coding/luasnip.lua lua/custom/plugins/tools/project.lua` → `STYLUA=0`.

A/B benchmark (`ab.sh`: HEAD = `git worktree` of 4cbbd19 loaded via `XDG_CONFIG_HOME`, NEW = working tree; 3 warmups each, then 15 interleaved runs each, median of `NVIM STARTED`):
Round 1 (after steps 1,2,4 — before review fixes):
```
args=[]  HEAD median=176.132  NEW median=128.536
args=[.../r1/a.ts]  HEAD median=341.796  NEW median=302.501
args=[README.md]  HEAD median=254.179  NEW median=221.193
```
Round 2 (+ step 3):
```
args=[]  HEAD median=189.603  NEW median=132.671
args=[.../r1/a.ts]  HEAD median=345.896  NEW median=303.603
args=[README.md]  HEAD median=248.890  NEW median=195.883
```
Round 3 (final code, machine under heavier load):
```
args=[]  HEAD median=250.735  NEW median=180.196
args=[.../r1/a.ts]  HEAD median=416.776  NEW median=354.305
args=[README.md]  HEAD median=298.799  NEW median=248.617
```

Lazy-load probe (`lz.lua`, final code):
```
startup: ft= telescope=not telescope.builtin=not codesnap=not diffview=not ufo=not colorizer=not luasnip=not :CodeSnap=0
after schedule: which-key=loaded smear_cursor=loaded neoscroll=loaded todo-comments=loaded scrollbar=loaded
css: colorizer attached=true ufo=loaded
lua: ufo attached=nil
InsertEnter: luasnip=loaded
CmdlineEnter: diffview=loaded Esc-in-config=true
ui.select: telescope=loaded replaced=true ui-select-ext=true
<leader>sf: telescope.builtin=loaded
codesnap: loaded=loaded :CodeSnap=2 cpath-same=true
```
Same probe on HEAD (parity check for `ft=` and `ufo attached`):
```
startup: ft= telescope=loaded telescope.builtin=loaded codesnap=loaded diffview=loaded ufo=loaded colorizer=loaded luasnip=loaded :CodeSnap=2
...
lua: ufo attached=nil
...
ui.select: telescope=loaded replaced=false ui-select-ext=true
```
→ `ft=` empty (no Dashboard in headless) and `ufo attached=nil` are identical on HEAD: headless artifacts, not regressions.

Telescope entry points + ReloadConfig (`t2.lua`, final code):
```
:Telescope → selection_window from=telescope.lua fzf=true
require('telescope') → selection_window from=telescope.lua setup-type=function
after ReloadConfig codesnap: :CodeSnap=2 err=none
after ReloadConfig <leader>sf: selection_window from=telescope.lua
```
(telescope's default `get_selection_window` would come from `telescope/config.lua`; `telescope.lua` = `custom/plugins/telescope.lua`.)

`.ts` open profile (9-run medians, one noisy session):
```
normal:        373.416
no LSP enable: 300.563
no TS start:   302.034
neither:       259.566
```
→ ~70ms LSP (ts_ls, eslint, tailwindcss, harper_ls attach to .ts) + ~70ms treesitter. No cheap code change; reported to operator as an option.

## Acceptance
| Criterion | Evidence |
|---|---|
| 1. health.sh 0 + [4/4] | `→ 0 ERROR`, `[4/4] ... → 141 ms`, `EXIT=0` |
| 2. A/B no-file lower | 3 rounds: 176.1→128.5, 189.6→132.7, 250.7→180.2 (≈ −28…−30%); .ts and .md also lower in all 3 |
| 3. lazy + triggers | probe `startup: ... =not` ×7; `colorizer attached=true`, `luasnip=loaded`, `Esc-in-config=true`, `replaced=true ui-select-ext=true`, `telescope.builtin=loaded`, `:CodeSnap=2 cpath-same=true` |
| 4. telescope entry points + reload | `t2` lines: `:Telescope → ... from=telescope.lua`, `require('telescope') → ... from=telescope.lua`, `after ReloadConfig ... err=none`, `... from=telescope.lua` |
| 5. lint | 4 `Diff in` = baseline; diffview 14=14; touched-only `STYLUA=0` |
| 6. no keymap change | keys + behavior unchanged: codesnap `<leader>cp/cP`, diffview `<leader>gv/gl/gL`, ufo `zR/zM/zr/zm/zK`, telescope maps only change rhs wiring; `git diff --stat` has no keymaps-*.md |
| 7. comments per code-comments.md | all added comments are one-line `--` WHY (Lua repo convention): once() semantics, preload hook reason, ui.select fallback, packadd! order, visual-mode callback, BufReadPre-before-BufWinEnter/FileType, CmdlineEnter reason, schedule reason, luasnip no-setup reason, health [4/4] no-fail + median count. No issue refs, no history |

## Supersedes: none
## Still open: none

## Review
`/code-review medium` (10 findings):
1. codesnap path nil after `:ReloadConfig` (vim.pack load cb not re-run) → **fixed**: path via `nvim_get_runtime_file('plugin/codesnap.lua')` after `packadd!`; t2 `err=none`.
2. Dashboard string actions / typed `:Telescope` skip setup → **fixed** via preload hook on `telescope.command` (t2 `:Telescope → from=telescope.lua`).
3. load() needed at every caller (wrong level) → **fixed**: hook at module level (`telescope`, `telescope.builtin`, `telescope.command`); manual `load()` calls removed from dashboard.lua/project.lua (both back to HEAD).
4. run-once flag set before success → **fixed**: `once()` resets on error.
5. first codesnap keypress loads native lib synchronously → accepted (≈6ms that startup paid before); Noticed.
6. `telescope.themes` still required at startup → accepted: measured `require('telescope.themes')` 0.6ms; keeps the `config` block convention.
7. which-key still required at startup by gitsigns `wk.add` → accepted: `custom.plugins.editor.whichkey` 0.84ms; registrations queue until setup.
8. run-once guard duplicated in 4 files → **fixed**: shared `once()` global.
9. luasnip InsertEnter wraps empty setup → **fixed**: setup call removed.
10. health.sh [4/4] silent on failure / wrong median with <5 values → **fixed**: warning line + median of actual count.

## Noticed, not done
- `.ts` open: 4 LSP servers attach (harper_ls on code files) ≈70ms; dropping/limiting harper filetypes is a feature decision for the operator.
- First `<leader>cp` per session pays codesnap native-lib load.
- Headless numbers exclude UI/Dashboard drawing; not measured in a real terminal UI.
- ufo attach not observable headless (same `nil` on HEAD); real-UI fold check pending.

## Dead ends
- First post-edit measurement showed 350ms / telescope 27.8ms: cold `vim.loader` cache after edits; warm re-run 168.7ms. Moved to interleaved A/B with warmups.
- Single-run `bench.sh` showed NOW 205.6 vs earlier BASE 169.5 (machine noise across time) → replaced by interleaved HEAD-worktree A/B.

## 2-axis check
- VSCode: every touched plugin file keeps its `if vim.g.vscode ~= nil then return end`; `once()` global is plain Lua (loads in both). health.sh is bash-only (as before).
- Windows: `vim.loader.find`/`nvim_get_runtime_file` return native paths; no new separators; codesnap Windows patches unchanged and still run before setup. Not run on Windows.

## Seal gate
none in this pass (commit/push via `/ship`).
