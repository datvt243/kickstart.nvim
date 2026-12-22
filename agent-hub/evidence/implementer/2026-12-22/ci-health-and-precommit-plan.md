# 2026-12-22 — ci-health-and-precommit — plan

- Worker: implementer · Version 0.1.0
- Node: `ci-health-and-precommit` (haven/diagrams/dev-loop.prime-mermaid.md)
- Task: "làm tiếp mục 2 và 4" — (2) CI job chạy `health.sh` trên ubuntu + windows; (4) pre-commit hook chạy `health.sh`
- Branch: `fix/ci-health-precommit` from `master@06bc205`

## Hub bytes before: 77809
## Feature doc: none
## Prior fixes: n/a — not a fix task

## Approach
- `.github/workflows/health.yml`: matrix ubuntu-latest + windows-latest, `rhysd/action-setup-vim@v1` (170★, pushed 2026-12-18, latest v1.6.2; supports pinned Neovim versions on Windows) pinned to v0.12.2, checkout to `<workspace>/nvim` + `XDG_CONFIG_HOME=<workspace>`, warm-up `nvim --headless +qa` (lockfile install), then `./nvim/scripts/health.sh`. Trigger: push touching config paths + workflow_dispatch.
- `.githooks/pre-commit`: skip unless staged paths match `init.lua|lua/|nvim-pack-lock.json|scripts/health.sh`, else `exec scripts/health.sh`. Enabled via `git config core.hooksPath .githooks` (local, per clone).
- CLAUDE.md health section documents both.

## Pre-check (fresh-machine simulation on macOS, clean XDG_* dirs, `git archive HEAD` copy)
```
vim.pack: 100% Installing plugins (50/50)
EXIT=0
[3/4] checkhealth...
  → 0 ERROR, 64 WARNING
DONE ✓ — không có lỗi
EXIT=0
```
→ lockfile install runs headless without a confirm prompt; health passes from scratch.

## Acceptance criteria
1. Hook, docs-only staged → exits 0 without running health (< 1s).
2. Hook, staged broken Lua → real `git commit` blocked (exit ≠ 0, HEAD unchanged, health output shows FAIL).
3. Hook, staged valid Lua → health runs, exit 0.
4. CI workflow run on GitHub: both `ubuntu-latest` and `windows-latest` jobs green (needs branch push — Seal gate).
5. `./scripts/health.sh` exit 0, 0 ERROR (no Lua changed).
6. Comments per code-comments.md.
