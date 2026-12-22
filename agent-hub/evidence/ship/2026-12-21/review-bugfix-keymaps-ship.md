# 2026-12-21 — review-bugfix-keymaps — SHIP

- Node: `review-bugfix-keymaps` — SEALED (`evidence/verifier/2026-12-21/review-bugfix-keymaps-seal.md`)
- Branch: `fix/review-bugfix-keymaps` (auto-created by BranchBeforeCommit from `master`)
- Remote: `origin` (https://github.com/datvt243/kickstart.nvim.git)

## Commands
```
git checkout -b fix/review-bugfix-keymaps master
git add CLAUDE.md init.lua keymaps-terminal.md keymaps-vscode.md lua/options.lua lua/custom/plugins/lsp.lua lua/custom/plugins/vscode.lua lua/custom/plugins/tools/project.lua lua/custom/plugins/editor/goto-preview.lua agent-hub/evidence/implementer/2026-12-21 agent-hub/evidence/verifier/2026-12-21 agent-hub/evidence/ship/2026-12-21 agent-hub/evidence/worker-runs.log agent-hub/haven/diagrams/dev-loop.prime-mermaid.md agent-hub/haven/diagrams/dev-loop-archive.md
git commit -m "fix(config): eslint fix-on-save, project.nvim xoá buffer, goto-preview Esc; keymap K/<leader>J/<leader>xd/<C-q>, paste P, autosave update"
git push -u origin fix/review-bugfix-keymaps   # only after operator approval
```
Not staged (pre-existing kit-sync changes, outside this node): `agent-hub/.kit-version`, `agent-hub/.sys-ignore`. The diagram file and `dev-loop-archive.md` also carry pre-existing kit-sync edits; they ship with this commit because the node's PM row/archive entry live in them.

## Output
See the commit that adds this note: `git log -1 -- agent-hub/evidence/ship/2026-12-21/review-bugfix-keymaps-ship.md`. Push output is printed at run time.

## Seal gate
Operator typed `/ship` ("1. ship") and chose "Chạy verifier rồi ship" — approval for commit (AutoCommitNoGate). Push waits for a separate explicit approval.

## Push + merge + cleanup (operator approved "Push + merge vào master", 2026-12-22)
```
git push -u origin fix/review-bugfix-keymaps   →  * [new branch] fix/review-bugfix-keymaps -> fix/review-bugfix-keymaps
git checkout master && git pull                →  Already up to date.
git merge --no-ff fix/review-bugfix-keymaps    →  merge commit 4cbbd19
git push                                       →  1a7bb00..4cbbd19  master -> master
git branch -d fix/review-bugfix-keymaps        →  Deleted branch fix/review-bugfix-keymaps (was 6682add).
git push origin --delete fix/review-bugfix-keymaps → - [deleted] fix/review-bugfix-keymaps
```
Final branch: `master`. This addendum is committed with the next node (not pushed separately).
