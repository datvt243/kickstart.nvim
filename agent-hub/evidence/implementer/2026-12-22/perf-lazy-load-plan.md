# 2026-12-22 — perf-lazy-load — PLAN

- Worker: implementer
- Version: 0.1.0
- Node: `perf-lazy-load` (`haven/diagrams/dev-loop.prime-mermaid.md`, new node, state IN_PROGRESS)
- Task (verbatim): "2. fix tối ưu" — executing the perf plan the session gave the operator: "[0] đo startup trong health.sh, [1] setup khi gọi lệnh lần đầu: codesnap, diffview, [2] theo filetype/BufReadPost: render-markdown, image, ufo, colorizer, [3] vim.schedule: smear-cursor, neoscroll, scrollbar, todo-comments, which-key (noice giữ eager), [4] telescope setup khi bấm <leader>s* lần đầu, [5] LSP: dời mason/mason-tool-installer, [6] cache can_compile + profile mở .ts; không dời blink.cmp".

## Hub bytes before: 77593

## No PENDING node matched
All rows SEALED (previous `review-bugfix-keymaps` archived). `grep -c perf-lazy-load haven/diagrams/dev-loop-archive.md` → 0. New node per LAI-13.

## Feature doc: none
No `doctrine/features/` doc covers startup/lazy-load.

## Prior fixes
n/a — perf task, not fix/hotfix.

## Acceptance criteria (measurable)
1. `./scripts/health.sh` exits 0; new step [4/4] prints a startup median.
2. Interleaved A/B (HEAD worktree via `XDG_CONFIG_HOME` vs working tree, 15 runs each, median): no-file startup lower than HEAD.
3. At startup (no file) telescope, telescope.builtin, codesnap, diffview, ufo, colorizer, luasnip are NOT in `package.loaded`; each loads on its trigger (BufReadPre, InsertEnter, CmdlineEnter, vim.ui.select, keymap) with config applied.
4. Every telescope entry point applies the user config (`get_selection_window` from `custom/plugins/telescope.lua`): `:Telescope ...` (dashboard string actions), `require('telescope')`, keymaps; also after `:ReloadConfig`.
5. Lint: stylua count ≤ baseline 4, no new stylua diff in touched files.
6. No keymap key/behavior change (rhs rewiring only) → keymap docs unchanged.
7. Comments per `doctrine/standards/code-comments.md`.
