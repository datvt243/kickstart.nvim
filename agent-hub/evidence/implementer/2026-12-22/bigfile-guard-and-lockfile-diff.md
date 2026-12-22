# 2026-12-22 — bigfile-guard-and-lockfile — diff

- Worker: implementer · Version 0.1.0
- Node: `bigfile-guard-and-lockfile` (haven/diagrams/dev-loop.prime-mermaid.md)
- Task: see plan note `evidence/implementer/2026-12-22/bigfile-guard-and-lockfile-plan.md`
- Branch: `fix/bigfile-guard-lockfile` from `master@c519989`

## Hub bytes before: 77641
## Feature doc: none — suggest `/worker analyst "document bigfile guard"` only if it grows
## Prior fixes: n/a

## Acceptance criteria clarified
Criterion 4 "file staged" → "file not ignored, shows `??` in git status" — staging/commit is left to `/ship` (Seal gate).

## Diff
| File | Why |
|---|---|
| `nvim-pack-lock.json` | now tracked; orphan `nvim-web-devicons` removed via `vim.pack.del` |
| `.gitignore` | removed the `nvim-pack-lock.json` line + its 4-line kickstart comment → lockfile tracked, same plugin revs on macOS/Windows, rollback possible |
| `lua/custom/plugins/ui/image.lua` | `bigfile = { enabled = true, line_length = 10000 }` in snacks config; header comment updated (module image + bigfile) |
| `lua/custom/plugins/ui/colorizer.lua` | `filetypes = { '*', '!bigfile' }` + 1-line WHY |
| `lua/custom/plugins/editor/indent_line.lua` | `'bigfile'` added to the full default exclude list (Trap row respected); comment mentions it |
| `lua/custom/plugins/editor/ufo.lua` | `provider_selector` returns `''` for ft `bigfile` + 1-line WHY |
| `CLAUDE.md` | File-structure row for `image.lua` updated (also carries the earlier uncommitted PLUGIN-RULES.md pointer line from this session) |
| `PLUGIN-RULES.md` (untracked, earlier this session) | docs only, not part of this node's code |

## Command
`./scripts/health.sh` (from repo root, per doctrine/MEMORY.md). Typecheck: n/a — no TypeScript.
Lint (touched files only): `~/.local/share/nvim/mason/bin/stylua --check lua/custom/plugins/ui/image.lua lua/custom/plugins/ui/colorizer.lua lua/custom/plugins/editor/ufo.lua lua/custom/plugins/editor/indent_line.lua`
Probe: scratchpad `probe.lua` run as `PROBE_FILE=<file> nvim --headless +"luafile probe.lua"` on `big.lua` (2.4MB generated, 60000 lines) and `small.lua` (7 lines); BASE = same probe after `git stash` (pre-diff), then `git stash pop`.

## Output
Baseline (before diff, master@c519989):
```
[3/4] checkhealth...
  → 0 ERROR, 54 WARNING
[4/4] startup time...
  → 125 ms (trung vị 5 lần, headless)

DONE ✓ — không có lỗi
```
After diff:
```
[1/4] load config...
  ✓ OK
[2/4] parse .lua...
  ✓ OK (50 files)
[3/4] checkhealth...
  → 0 ERROR, 53 WARNING
[4/4] startup time...
  → 130 ms (trung vị 5 lần, headless)

DONE ✓ — không có lỗi
EXIT=0
STYLUA=0
CHECKIGNORE=1
?? nvim-pack-lock.json
```
Probe:
```
PROBE big.lua ft=bigfile ts=false lsp=0 colorizer=false ibl_excluded=true ibl_marks=0 ufo_attached=true ufo_folds_disabled=true
PROBE small.lua ft=lua ts=true lsp=3 colorizer=true ibl_excluded=false ibl_marks=4 ufo_attached=true ufo_folds_disabled=false
BASE PROBE big.lua ft=lua ts=true lsp=3 colorizer=true ibl_excluded=false ibl_marks=0 ufo_attached=true ufo_folds_disabled=false
BASE PROBE small.lua ft=lua ts=true lsp=3 colorizer=true ibl_excluded=false ibl_marks=4 ufo_attached=true ufo_folds_disabled=false
```

## Acceptance
| Criterion | Evidence |
|---|---|
| 1. health exit 0, 0 ERROR, WARNING ≤ 54 | `EXIT=0`, `→ 0 ERROR, 53 WARNING`, `DONE ✓` |
| 2. big file: guards active | `PROBE big.lua ft=bigfile ts=false lsp=0 colorizer=false ibl_excluded=true ... ufo_folds_disabled=true` vs BASE `ft=lua ts=true lsp=3 colorizer=true ... ufo_folds_disabled=false` |
| 3. small file: no regression | `PROBE small.lua ft=lua ts=true lsp=3 colorizer=true ibl_excluded=false ibl_marks=4` identical to BASE line |
| 4. lockfile not ignored | `CHECKIGNORE=1` (git check-ignore: not ignored), `?? nvim-pack-lock.json` |
| 5. comments per code-comments.md | each added comment is a single-line WHY (colorizer `'!bigfile'` reason, ufo `''` reason); header comment in image.lua describes module behavior; no issue refs |
| 6. 2-axis | all 4 Lua files keep their existing `if vim.g.vscode ~= nil then return end` (terminal-only, VSCode untouched); no paths/external tools/OS calls added — snacks bigfile uses `vim.fn.getfsize` + `vim.fs.normalize` (cross-platform). Windows: static only, not run on Windows. Lockfile content = URLs + revs, OS-neutral |
| Lint | `STYLUA=0` on the 4 touched files |

Note on ufo: `ufo_attached=true` stays true on bigfile — ufo attaches before the selector runs; `''` makes `isFoldMethodsDisabled` true (`fold/manager.lua:134`), so no fold computation — the documented ufo way to disable providers.
Startup 125 → 130 ms (+5 ms) — within PLUGIN-RULES.md C2 threshold (≤ 5 ms); snacks bigfile setup is one `vim.filetype.add` + one autocmd, so likely run-to-run noise.

## Supersedes: none (no other open row in the diagram)

## Review
`/code-review medium` (forked skill run, 7 findings) + inline read of touched files and snacks `bigfile.lua`:
1. default `line_length = 1000` flags tiny 1-line files (1.5KB json) as bigfile → **fixed**: `line_length = 10000` in `ui/image.lua` (+1-line WHY). Re-probe (round 2):
```
PROBE big.lua ft=bigfile ts=false lsp=0 colorizer=false ibl_excluded=true ibl_marks=0 ufo_attached=true ufo_folds_disabled=true
PROBE small.lua ft=lua ts=true lsp=3 colorizer=true ibl_excluded=false ibl_marks=4 ufo_attached=true ufo_folds_disabled=false
PROBE small1line.json ft=json ts=true lsp=0 colorizer=true ibl_excluded=false ibl_marks=1 ufo_attached=true ufo_folds_disabled=false
PROBE minified.js ft=bigfile ts=false lsp=0 colorizer=false ibl_excluded=true ibl_marks=0 ufo_attached=true ufo_folds_disabled=true
```
   (`small1line.json` = 1.5KB one line → stays `json`; `minified.js` = 320KB one line → `bigfile`.)
2. snacks re-enables regex `syntax` for the real ft → **accepted**: comments/CLAUDE.md only claim treesitter/LSP/colorizer/ibl/ufo are off (true); Vim's `synmaxcol` (default 3000) caps per-line regex cost. Snacks/LazyVim default.
3. lockfile had orphan `nvim-web-devicons` (mini.icons mocks it) → **fixed**: `vim.pack.del({"nvim-web-devicons"})` → `vim.pack: Removed plugin 'nvim-web-devicons'`; `grep -c web-devicons nvim-pack-lock.json` → `0`. Orphan scan also showed `bufferline.nvim` — kept on purpose (disabled via `local enabled = false`, flipping it back must not re-download).
4. lockfile still `??` → **accepted**: staging/commit belongs to `/ship` (Seal gate); `/ship` must include `nvim-pack-lock.json` and `PLUGIN-RULES.md`.
5. guard hardcoded in 3 files instead of one `bigfile.setup` override → **accepted / Noticed**: overriding `setup` replaces snacks' defaults (NoMatchParen, foldmethod=manual, completion off); per-plugin exclusion is each plugin's own documented API. Moved to Noticed.
6. `foldcolumn='1'` stays on bigfile buffers → cosmetic, Noticed.
7. CLAUDE.md points to untracked `PLUGIN-RULES.md` → same as 4, commit together.
Round-2 health after fixes:
```
  → 0 ERROR, 53 WARNING
[4/4] startup time...
  → 123 ms (trung vị 5 lần, headless)

DONE ✓ — không có lỗi
EXIT=0
STYLUA=0
```

## Noticed, not done
- gitsigns, nvim-scrollbar, todo-comments, render-markdown still attach to `bigfile` buffers — out of task scope (task listed treesitter/ufo/colorizer/LSP/indent).
- Centralising per-plugin bigfile disables in one `bigfile.setup` override (review #5); empty `foldcolumn` on bigfile buffers (review #6).
- `ufo.lua`/`colorizer.lua`/`diffview.lua` lazy-load autocmds have no augroup (once=true) — PLUGIN-RULES.md B8.

## Dead ends
none

## Seal gate
none — no commit/push; lockfile left untracked-but-visible for `/ship`.
