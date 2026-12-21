# 2026-12-21 — review-bugfix-keymaps — PLAN

- Worker: implementer
- Version: 0.1.0
- Node: `review-bugfix-keymaps` (`haven/diagrams/dev-loop.prime-mermaid.md`, new node, state IN_PROGRESS)
- Task (verbatim): "Ghi nhận thay đổi đã làm trong working tree: (1) fix 3 bug — eslint fix-on-save (LspEslintFixAll qua LspAttach), project.nvim xoá buffer khi auto-detect root (exclude node_modules + chỉ đóng buffer khi <leader>sp), goto-preview Esc kẹt; (2) keymap — K hover (gk trả cho mini.move), B→<leader>J, <leader>qq/<leader>q→<leader>xd, terminal Esc Esc→<C-q>, paste-over-textobject dùng P, autosave BufLeave=update"
- Origin: operator asked for a repo review ("vào vai người dùng nvim 10 năm"), then "sửa các bugs" and "fix theo đề xuất, cho cả terminal và vscode"; operator chose "Chạy verifier rồi ship" when `/ship` refused (no node).

## Hub bytes before: 77339

## No PENDING node matched
All existing rows are SEALED; `grep -c review-bugfix-keymaps haven/diagrams/dev-loop-archive.md` → `0` (slug free). New node per LAI-13.

## Feature doc: none
`doctrine/features/INDEX.md` has no row matching eslint/project/goto-preview/keymap/autosave/paste/lsp (grep returned nothing). Suggest `/worker analyst "document keymaps"` — not done here.

## Prior fixes
`git log --oneline -n 5 -- lua/custom/plugins/lsp.lua lua/custom/plugins/tools/project.lua lua/custom/plugins/editor/goto-preview.lua lua/options.lua`:
- `0e8a6a1` — dọn WARNING :checkhealth (not these lines)
- `06ba016` — options linebreak (not these lines)
- `678f619`, `7a7d803`, `c4bf0dd` — LSP server additions (not eslint on_attach)
`grep -rlE "goto-preview|project.lua|eslint|options.lua" evidence/implementer` → no hits. No prior fix on these anchors.

## Root causes (shown by this node's own probes, see -diff.md)
1. eslint: `servers.eslint.on_attach` overrode lspconfig's `on_attach` (`nvim-lspconfig/lsp/eslint.lua:101`, which creates `LspEslintFixAll`) and called a non-existent `EslintFixAll`.
2. project.nvim: `DirChanged` autocmd deleted every listed unmodified buffer on ANY global cd, incl. auto-detect when opening a file; `node_modules/<pkg>/package.json` matched pattern `package.json`.
3. goto-preview: `post_open_hook` set buffer-local `<Esc>` on the real file buffer and never removed it.

## Acceptance criteria
1. `./scripts/health.sh` exits 0 (0 ERROR).
2. Opening `node_modules/foo/index.d.ts` from a git repo keeps cwd and all buffers (project probe).
3. `vim.lsp.config.eslint.on_attach` resolves to lspconfig's `lsp/eslint.lua` (so `LspEslintFixAll` exists); fix-on-save autocmd calls `LspEslintFixAll`.
4. goto-preview hook deletes the buffer-local `<Esc>` on `WinClosed` of the preview window (code read; no headless UI probe possible).
5. Keymaps: `B` unmapped, `<leader>J` = break line, `<leader>xd` = diagnostics (VSCode: Problems), `<leader>qq` gone, terminal `<C-q>` exits, `<Esc><Esc>` gone, `gk` = mini.move "Move line up", hover on `K` (terminal + VSCode).
6. Paste-over maps use visual `P`: pasting twice keeps the register (paste probe).
7. Autosave: `BufLeave` = `silent! update`, `FocusLost` = `silent! wa`.
8. `keymaps-terminal.md` + `keymaps-vscode.md` updated in the same diff.
9. Comments per `doctrine/standards/code-comments.md`.
