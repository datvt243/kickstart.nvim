# 2026-12-22 — bigfile-guard-and-lockfile — plan

- Worker: implementer · Version 0.1.0
- Node: `bigfile-guard-and-lockfile` (haven/diagrams/dev-loop.prime-mermaid.md)
- Task: "bigfile-guard-and-lockfile: (1) bỏ nvim-pack-lock.json khỏi .gitignore để commit lockfile; (3) thêm guard file lớn — mở file vượt ngưỡng thì tắt treesitter/ufo/colorizer/LSP/indent cho buffer đó"

## Hub bytes before: 77641
## Feature doc: none (doctrine/features/INDEX.md has no snacks/colorizer/ufo/indent entry)
## Prior fixes: n/a — not a fix task

## Approach
Use the already-installed snacks.nvim `bigfile` module (no new dependency): it sets
filetype `bigfile` when file > 1.5MB or avg line length > 1000. Effects:
- treesitter: FileType autocmd gets ft `bigfile` → no parser → not started.
- LSP: no server lists ft `bigfile` → none attaches.
- colorizer: `filetypes = { '*' }` would still attach → add `'!bigfile'` exclusion (supported, colorizer.lua:759).
- ibl: add `'bigfile'` to exclude.filetypes (full default list already kept — Trap row).
- ufo: provider_selector returns `''` for ft `bigfile` (ufo README "disable all providers").
- Lockfile: drop `nvim-pack-lock.json` from .gitignore, commit the file.

## Acceptance criteria
1. `./scripts/health.sh` exit 0, `0 ERROR`, WARNING ≤ 54 (baseline run today: `0 ERROR, 54 WARNING`, `125 ms`).
2. Headless probe opening a generated >1.5MB `.lua` file: `ft=bigfile`, treesitter highlighter inactive, 0 LSP clients, colorizer not attached, ibl disabled, ufo not attached.
3. Same probe on a small `.lua` file: ft `lua`, treesitter active (no regression).
4. `git check-ignore nvim-pack-lock.json` exits 1 (not ignored); file staged.
5. Comments per code-comments.md (one-line WHY only).
6. 2-axis: all touched files are terminal-only (existing `vim.g.vscode` guard); no OS-specific code added.
