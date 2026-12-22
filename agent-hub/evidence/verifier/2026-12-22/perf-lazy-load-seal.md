# 2026-12-22 — perf-lazy-load — VERDICT: SEAL

- Worker: verifier
- Node: `perf-lazy-load`
- New PM status: SEALED

## Isolation proof
Spawned fresh (spawn=fresh) as a blank-context subagent by the main session with task "verify node perf-lazy-load ... follow recipes/verify_seal.md"; I did not write the diff.

## Reasoning
Audited the notes `evidence/implementer/2026-12-22/perf-lazy-load-{plan,diff}.md` only.
1. health.sh exit 0 + [4/4]: `[4/4] startup time... → 141 ms`, `EXIT=0`, `→ 0 ERROR, 54 WARNING`.
2. A/B lower: 3 rounds, e.g. `HEAD median=176.132  NEW median=128.536`; .ts and .md also lower.
3. Lazy + triggers: `startup: ... telescope=not telescope.builtin=not codesnap=not diffview=not ufo=not colorizer=not luasnip=not`; trigger lines `colorizer attached=true`, `luasnip=loaded`, `Esc-in-config=true`, `replaced=true ui-select-ext=true`, `:CodeSnap=2 cpath-same=true`; HEAD parity probe shows the two `nil`/empty items are headless artifacts.
4. Telescope entry points: `:Telescope → selection_window from=telescope.lua`, `require('telescope') → ... from=telescope.lua`, `after ReloadConfig ... err=none`.
5. Lint: 4 `Diff in` = baseline 4 (doctrine/MEMORY.md); diffview 14=14; touched-only `STYLUA=0`.
6. No keymap change: git status shows no keymaps-*.md modified, consistent with rhs-only rewiring.
7. Comments per code-comments.md: row present, one-line WHY comments.
Other gates: `## Feature doc: none`, `## Review` present (10 findings each fixed/accepted with reason), Supersedes/Still open none, 2-axis check recorded (VSCode guards kept; Windows static only, not run on Windows), Seal gate none, not outward-facing. Command matches doctrine/MEMORY.md; typecheck n/a. Output verbatim, no truncation. Diff proportionate (files listed all serve the perf plan; unfinished plan items justified with measurements).
Forbidden states: none hit.

## Caveats (not blocking)
- Real-UI fold (ufo) check and Windows run pending, as stated by implementer.

## Re-run
none (audit-only; node not outward-facing)
