# dev-loop archive

> Old SEALED nodes move out of `dev-loop.prime-mermaid.md` to keep the
> active file small (read in full every worker session). DELETE
> NOTHING, SHORTEN NOTHING — every line below is a verbatim copy from the
> active file. The only reason to open this file: looking up the detail
> of a specific old node. `pick_next`/`verify_seal` never read it in
> full — only append to it (`verify_seal` step 11) or `grep` a slug in it.
> Rows are appended at the END only (same `AppendOnly` + `merge=union`
> rule as the active file, §9️⃣.7).
>
> Archived: 2026-11-18. Scope: SEALED nodes 2026-09-20 → 2026-10-10. A
> node that isn't SEALED yet (PENDING/IN_PROGRESS/
> BLOCKED_ON_BACKEND) is never archived — always stays in the active
> file.

## PM status (archived)
| Node | State | Notes |
|---|---|---|
| `bootstrap-agent-hub` | SEALED | see evidence/verifier/2026-09-20/bootstrap-agent-hub-seal.md |
| `dashboard-reopen-and-quiet` | SEALED | issue #1, see evidence/verifier/2026-09-28/dashboard-reopen-and-quiet-seal.md |
| `dashboard-exclude-indent-guides` | SEALED | see evidence/verifier/2026-09-28/dashboard-exclude-indent-guides-seal.md |
| `claudecode-disable-track-selection` | SEALED | issue #4, see evidence/verifier/2026-10-10/claudecode-disable-track-selection-seal.md |
| `review-bugfix-keymaps` | SEALED | see evidence/implementer/2026-12-21/review-bugfix-keymaps-plan.md |
| `perf-lazy-load` | SEALED | see evidence/implementer/2026-12-22/perf-lazy-load-plan.md |
| `bigfile-guard-and-lockfile` | SEALED | see evidence/implementer/2026-12-22/bigfile-guard-and-lockfile-plan.md |

| `ci-health-and-precommit` | SEALED | see evidence/implementer/2026-12-22/ci-health-and-precommit-plan.md |
