# 2026-12-22 — perf-lazy-load — SHIP

- Node: `perf-lazy-load` — SEALED (`evidence/verifier/2026-12-22/perf-lazy-load-seal.md`)
- Branch: `fix/perf-lazy-load` (auto-created by BranchBeforeCommit from `master`)
- Remote: `origin`

## Commands
```
git checkout -b fix/perf-lazy-load master
git add CLAUDE.md scripts/health.sh lua/globals/init.lua lua/custom/plugins/lsp.lua lua/custom/plugins/telescope.lua lua/custom/plugins/coding/luasnip.lua lua/custom/plugins/editor/{neoscroll,scrollbar,smear-cursor,todo-comments,ufo,whichkey}.lua lua/custom/plugins/tools/{codesnap,diffview}.lua lua/custom/plugins/ui/colorizer.lua agent-hub/evidence/implementer/2026-12-22 agent-hub/evidence/verifier/2026-12-22 agent-hub/evidence/ship/2026-12-22 agent-hub/evidence/ship/2026-12-21/review-bugfix-keymaps-ship.md agent-hub/evidence/worker-runs.log agent-hub/haven/diagrams/dev-loop.prime-mermaid.md agent-hub/haven/diagrams/dev-loop-archive.md
git commit -m "perf(startup): lazy-load telescope, codesnap, diffview, ufo, colorizer; defer UI setup; đo startup trong health.sh"
git push -u origin fix/perf-lazy-load   # only after operator approval
```
Also carries the previous node's ship-note addendum (push/merge result of review-bugfix-keymaps). Not staged: `agent-hub/.kit-version`, `agent-hub/.sys-ignore` (pre-existing kit sync).

## Output
See the commit that adds this note: `git log -1 -- agent-hub/evidence/ship/2026-12-22/perf-lazy-load-ship.md`.

## Seal gate
Operator asked "2. fix tối ưu" after "1. ship" and chose "Chạy verifier rồi ship" — approval for commit (AutoCommitNoGate). Push waits for explicit approval.
