# 2026-12-22 — ci-health-and-precommit — diff

- Worker: implementer · Version 0.1.0
- Node: `ci-health-and-precommit` (haven/diagrams/dev-loop.prime-mermaid.md)
- Task: see plan note `evidence/implementer/2026-12-22/ci-health-and-precommit-plan.md`
- Branch: `fix/ci-health-precommit` from `master@06bc205`, pushed to origin (operator approved: "ok, ship đi") to run CI. Commits: 1ec536f, 972c33a, 5af6321, c6f59c3, 1e37201.

## Hub bytes before: 77809
## Feature doc: none
## Prior fixes: n/a

## Acceptance criteria clarified
Plan approach "warm-up `nvim --headless +qa` installs the lockfile" was replaced after CI run 51060052741 (see Dead ends): plugins are now installed by `scripts/pack-install.lua` in batches. Added criteria:
7. `pack-install.lua` installs all lockfile plugins on a fresh machine without changing the tracked lockfile, and fires the same build hooks as a normal start.
8. CI ignore list hides only "missing external tool" ERRORs, not config errors.

## Diff
| File | Why |
|---|---|
| `.github/workflows/health.yml` (new) | ubuntu-latest + windows-latest, Neovim v0.12.2 via rhysd/action-setup-vim@v1, checkout to `<ws>/nvim` + `XDG_CONFIG_HOME`; Install plugins = `pack-install.lua`; First start (log only); Health check = `health.sh`; `HEALTH_IGNORE` = exact missing-tool messages; trigger: push on config/scripts/.githooks paths + workflow_dispatch |
| `.githooks/pre-commit` (new) | runs `health.sh` when staged paths match `init.lua|lua/|nvim-pack-lock.json|scripts/`; enabled locally via `git config core.hooksPath .githooks` |
| `scripts/pack-install.lua` (new) | batches of 8 `vim.pack.add({src,name,version=rev}, {confirm=false, load=false})`; lockfile moved to `.bak` during install and restored (also recovers a `.bak` left by an interrupted run); `dofile` of `lua/custom/pack-build.lua` so build hooks run |
| `lua/custom/pack-build.lua` (new) | `run_build` + `PackChanged` autocmd moved verbatim (dedented) out of init.lua Section 2 |
| `init.lua` | Section 2 body → `require 'custom.pack-build'` |
| `scripts/health.sh` | `IGNORE_PAT` gains `${HEALTH_IGNORE:+|ERROR .*($HEALTH_IGNORE)}` (no-op when unset) |
| `CLAUDE.md` | health section: pre-commit hook, CI, new-machine `pack-install.lua` usage |

## Command
`./scripts/health.sh` (repo root, doctrine/MEMORY.md). Typecheck: n/a — no TypeScript. Lint: `stylua --check init.lua lua/custom/pack-build.lua scripts/pack-install.lua`. CI: `gh run watch <id> --exit-status` + `gh run view <id> --log`.

## Output
Local health (final tree, also run by the pre-commit hook on commit c6f59c3):
```
  → 0 ERROR, 53 WARNING
  → 118 ms (trung vị 5 lần, headless)
DONE ✓ — không có lỗi
```
Lint: `STYLUA=0` (init.lua, lua/custom/pack-build.lua); `STYLUA=0` (scripts/pack-install.lua).

Hook tests:
```
== (a) docs-only
.githooks/pre-commit  0.01s user 0.01s system 3% cpu 0.458 total
HOOK_A=0
== broken lua via real git commit
COMMIT_EXIT=1
[1/4] load config...
  ✗ FAIL — lỗi khi load config:
    E5113: Lua chunk: vim/loader.lua:0: /Users/_david/.config/nvim/lua/custom/plugins/zz_probe.lua:2: unexpected symbol near '<eof>'
[2/4] parse .lua...
  ✗ lua/custom/plugins/zz_probe.lua
  ✗ FAIL (1/51 files)
06bc205 Merge branch 'fix/bigfile-guard-lockfile'      ← HEAD unchanged
== valid lua staged
DONE ✓ — không có lỗi
HOOK_B=0
```
Fresh-machine simulation (macOS, clean XDG_* dirs, `git archive HEAD` + working files), `nvim -u NONE --headless -l scripts/pack-install.lua`:
```
[nvim-treesitter]: All parsers are up-to-date
pack-install: 50 plugin(s) OK
.../telescope-fzf-native.nvim/build/libfzf.so
.../vim-import-cost/node_modules
.../LuaSnip/deps/luasnip-jsregexp.so
 nvim-pack-lock.json          ← no .bak left
DONE ✓ — không có lỗi
```
(earlier sim of same script: `LOCK_UNCHANGED` via `git diff --no-index --quiet` against repo lockfile)

HEALTH_IGNORE regex vs the 12 real missing-tool ERROR lines from CI run 51060052741 + 2 synthetic config errors: `grep -cvE` → `2`, kept lines = `'fd' option invalid`, `image.lua misconfig mentions magick`.

CI run 51064170350 (head 1e37201) — `WATCH_EXIT=0`:
```
health (windows-latest) | pack-install: 50 plugin(s) OK
health (windows-latest) |   → 0 ERROR, 69 WARNING
health (windows-latest) |   → 242 ms (trung vị 5 lần, headless)
health (windows-latest) | DONE ✓ — không có lỗi
health (ubuntu-latest) | pack-install: 50 plugin(s) OK
health (ubuntu-latest) |   → 0 ERROR, 69 WARNING
health (ubuntu-latest) |   → 63 ms (trung vị 5 lần, headless)
health (ubuntu-latest) | DONE ✓ — không có lỗi
```

## Acceptance
| Criterion | Evidence |
|---|---|
| 1. hook skips docs-only | `HOOK_A=0`, `0.458 total` |
| 2. hook blocks broken Lua | `COMMIT_EXIT=1`, `✗ FAIL — lỗi khi load config`, HEAD still `06bc205` |
| 3. hook passes valid Lua | `DONE ✓`, `HOOK_B=0` |
| 4. CI green on ubuntu + windows | run 51064170350 `WATCH_EXIT=0`, both `DONE ✓ — không có lỗi`, `0 ERROR` |
| 5. local health | `0 ERROR, 53 WARNING`, `DONE ✓` |
| 6. comments per code-comments.md | each added comment is a one-line WHY (120s vim.pack limit, lockfile stash reason, .bak recovery, why dofile, why First start doesn't grep, why HEALTH_IGNORE); one `shortcut:` note in pre-commit (working tree vs staged) |
| 7. pack-install correct | sim: `pack-install: 50 plugin(s) OK`, build artifacts present, lockfile unchanged/no .bak; CI both OS `pack-install: 50 plugin(s) OK` |
| 8. ignore list narrow | regex test: 12/12 tool errors hidden, 2/2 synthetic config errors kept |
| 2-axis | CI itself is the Windows axis: windows-latest green. pack-build.lua keeps the `cmd.exe /c` win32 routing verbatim; VSCode: `require 'custom.pack-build'` stays inside `if not is_vscode` |

## Supersedes: none

## Review
`/code-review medium master...HEAD` (8 findings) on 5af6321:
1. `--clean` install skipped PackChanged build hooks → **fixed**: hooks moved to `lua/custom/pack-build.lua`, script `dofile`s it, run with `-u NONE` (sim shows libfzf.so / node_modules / jsregexp.so built).
2. `! printf | grep -q` + pipefail SIGPIPE can invert → **fixed**: First start no longer greps (`|| true`, log only); health.sh [1/4] is the verdict.
3. CI `paths` missed scripts/pack-install.lua, .githooks → **fixed**: `scripts/**`, `.githooks/**`.
4. hook regex missed scripts/pack-install.lua → **fixed**: `scripts/`.
5. Ctrl-C leaves lockfile only in `.bak` → **fixed**: script restores `.bak` at start when lockfile missing.
6. HEALTH_IGNORE too broad → **fixed**: exact messages (regex test above); surfaced one more real-message variant on Windows (`'rg', 'fd' or 'find' is required`), added explicitly in 1e37201.
7. First start duplicates health [1/4] with looser pattern → **fixed** with #2.
8. plan note stale → **fixed**: this note + "Acceptance criteria clarified".

## Noticed, not done
- Windows install with build hooks takes ~167s total (13:02:25 → 13:05:11); each batch stays under 120s today, but a slow npm/make inside one batch could approach the limit — lower `BATCH` if it ever times out.
- Fresh Windows machine without `pack-install.lua` still hits the vim.pack 120s timeout — documented in CLAUDE.md.
- `.github/workflows/stylua.yml` only runs on upstream `nvim-lua/kickstart.nvim`, so stylua isn't checked in this fork's CI.

## Dead ends
- Warm-up `nvim --headless +qa` to install lockfile (run 51060052741): Windows `E5113: Lua chunk: .../vim/_async.lua:53: timeout` at 22/50 plugins; step still "success" because nvim exits 0.
- Disable Defender realtime scan (run 51061148280): Windows still `vim/_async.lua:53: timeout`; step removed.

## Seal gate
Branch push approved by operator ("ok, ship đi"); merge to master pending SEAL.
