---
status: complete
duration: 6min
key-files:
  created: []
  modified:
    - scripts/dispatch.sh
    - scripts/watch-run.sh
    - implement/scripts/dispatch-plan.sh
    - implement/scripts/merge-back.sh
    - README.md
    - bootstrap/README.md
    - scripts/auto-selftest.sh
requirements-completed:
  - "todo 16 — home-dir paths render ~/… in every suite display: dispatch receipts and --status (disp_path three-arm), watch-run resolution lines, dispatch-plan worktree receipt, merge-back precheck/DRIFT/CONFLICT/pr_fallback"
  - "todo 16 (docs + guard) — three-tier path display law documented in README.md and bootstrap/README.md; authored-text sweep verified clean (no literal home-dir spelled-out path in suite files); selftest case 23 proves the ~/ receipt with a runs home under $HOME"
key-decisions:
  - "Continued from verified prior phase work: commits 08-01..08-07 already on the agent branch, tree clean, no 08-08 commits — plan applied fresh on top per the idempotence law."
  - "Only display lines were wrapped with disp(); functional internals stayed absolute per decision 14 — the executor prompt file keeps the absolute worktree path, and marker/log file operations are untouched."
  - "disp_path case order is repo-root first, then home, then fallback — a path under both would be impossible (the repo root is not under the home dir here), and repo-relative keeps POL-02 priority."
deviations:
  - "scripts/auto-selftest.sh case 23: the plan's snippet spells the sandbox home path literally in three places, which would plant the exact literal substring the plan's own Task-2 sweep greps for (the verify's negated grep would fail). Minimum unblocking deviation: the sandbox home is spelled once as case23_home=\"$tmp/home\" and referenced as \"$case23_home/runs\" / \"$case23_home/runs/23\" — runtime paths and the written config.json content are byte-identical to the plan's intent; only the source spelling differs (noted in a code comment at the definition)."
  - "GitHub-mirror progress: the assignment's command path (.agents/skills/shippEdd/scripts/gh-mirror.sh) does not exist at the worktree root (the suite lives at root there — no .agents prefix — and .planning lives only in the main checkout). Ran the identical command from the main repo root instead; both task flips landed cleanly ([08-08] T1 ✓ and T2 ✓ on issue #104)."
---

# Plan 08-08 Summary: Tilde display law — home paths render ~/ everywhere the suite prints them

Home-dir paths now collapse to `~/…` in every line the suite displays — receipts, `--status`, watch lines, and merge-back handoffs — while repo-internal paths stay repo-relative (POL-02) and functional internals stay absolute (decision 14); the law is documented in both READMEs, guarded by the authored-text sweep, and proven by selftest case 23.

## Accomplishments

- `disp_path()` in dispatch.sh is now a three-arm case (repo-root → repo-relative, home → `~/…`, else absolute), covering the dispatch receipt and `--status` for every run placement; `runs.absolute_paths` still opts into absolute.
- watch-run.sh, dispatch-plan.sh, and merge-back.sh each gained the `disp()` helper at the plan-specified anchors; the two watch path echoes (failed run log, timeout unresolved), the dispatch-plan worktree receipt lines, and merge-back's precheck/DRIFT/CONFLICT/pr_fallback path mentions all render `~/…` under the home dir. The executor prompt file's absolute worktree path and all marker/log operations are untouched — functional paths stay absolute.
- README.md's Configuration reference and bootstrap/README.md's `runs.absolute_paths` row now document the three-tier display law with the `todo 16` marker.
- The authored-text sweep (literal spelled-out home-dir path prefix across bootstrap/, define/, implement/, review/, scripts/, todo/, wayfind/, README.md) returns no matches — the guard holds.
- Selftest case 23 (final count: 23 cases, 75 checks) proves the receipt end-to-end: a runs home placed under a sandbox `$HOME` renders `→ ~/runs/23/23-test.log` in the dispatch receipt. Full selftest: `SELFTEST PASSED`.

## Task commits

1. **the ~/ collapse in the four path-printing scripts** — `927e94a` feat(08-08): tilde display law in the four path-printing scripts — disp_path three-arm + disp helpers (todo 16)
2. **document the path law + authored-text sweep + selftest case 23** — `626bc96` feat(08-08): tilde display law documented in READMEs + authored-text sweep guard + selftest case 23 (todo 16)

## Files created/modified

- `scripts/dispatch.sh` — `disp_path()` three-arm case: repo-relative, home `~/…`, absolute; covers receipts and `--status`.
- `scripts/watch-run.sh` — `disp()` helper + the failed-resolution run-log line and the timeout unresolved line wrapped.
- `implement/scripts/dispatch-plan.sh` — `disp()` helper above the final output block + both worktree receipt lines wrapped; prompt file keeps the absolute path.
- `implement/scripts/merge-back.sh` — `disp()` helper after the mirror line + precheck, DRIFT, CONFLICT, and pr_fallback path mentions wrapped.
- `README.md` — Configuration paragraph gains the path-display-law sentence (todo 16).
- `bootstrap/README.md` — `runs.absolute_paths` row gains the three-tier default description (todo 16).
- `scripts/auto-selftest.sh` — header comment case-23 line + case 23 asserting the `~/runs/23/23-test.log` receipt.

## Decisions & deviations

Decisions: continued from the verified 08-01..08-07 base (clean tree, no 08-08 commits — fresh application, nothing redone); wrapped display lines only, leaving functional paths absolute per decision 14.

Deviations (both minimum-unblocking, recorded above in the frontmatter): (1) case 23's sandbox home is spelled through a `case23_home` variable because the plan's own snippet would plant the literal home-dir path prefix its own sweep greps — runtime behavior is byte-identical; (2) the mirror-progress command ran from the main repo root because its script path and `.planning` state don't exist in the worktree — both task flips succeeded on issue #104, nothing was blocked.

## Next phase readiness

Wave 8 of 8 — this closes phase 08's plan chain (08-01 contract → 08-02 machinery → 08-03/04 PR body → 08-05 bootstrap → 08-06 harness → 08-07 readout → 08-08 tilde). Both commits sit on `agent/08-suite-polish-sweep/master` ready for the orchestrator's merge-back; the worktree is clean (no uncommitted changes). Full selftest green (23 cases, 75 checks). One observation for the orchestrator, per the plan's closing note: the vendored suite copy stays stale by decision 11 — a manual subtree pull catches it up later; no action this phase.
