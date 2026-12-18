---
status: complete
duration: 18m
key-files:
  created: []
  modified:
    - scripts/dispatch.sh
    - scripts/watch-run.sh
    - implement/scripts/dispatch-plan.sh
    - define/SKILL.md
    - review/SKILL.md
    - prompts/codebase-scan.md
    - scripts/auto-selftest.sh
requirements-completed:
  - CCS-03
  - CCS-05
  - CCS-06
key-decisions:
  - "Per-role allow list as THE scoping — deliberately no --permission-mode; blanket modes (acceptEdits/bypassPermissions) would widen past the run's sanctioned scope."
  - "Edit-rule paths repo-root-relative (dispatch spawns runs from the repo root); an executor worktree outside the repo root emits its absolute path — the one reading-dependent spelling, accepted and noted in the code comment."
  - "Denial flip gated on dead PID AND a denial signature in the log (blocked by auto mode / permission); a plain abort keeps its orphaned .running (advisory, unchanged)."
deviations:
  - "dispatch-plan.sh executor completion contract: the plan's echo block wraps 'the' at end of line and 'watcher's denial scan flips it (CCS-05).' on the next echo, but the plan's own verify grep and final checklist require the contiguous string 'the watcher's denial scan flips it (CCS-05)' in the source. Moved the one word 'the' from the end of the fifth echo line to the start of the sixth — identical echo count, identical emitted prompt prose, only the wrap point changed. Files: implement/scripts/dispatch-plan.sh."
---

# Plan 10-03 Summary: Claude headless dispatch — per-role permission flags, --model passthrough, and the denial marker flip

dispatch.sh's claude arm now composes per-role `--allowedTools` permission rules and threads `--model` through, every dispatch site passes its role, and a permission-denial-orphaned `.running` marker flips to `.failed` with the hand-apply recovery receipt — pinned by selftest cases 24/25 (81 checks green).

## Accomplishments

- **CCS-03:** `dispatch.sh` parses and validates `--role <researcher|scan|executor|verifier>` (+ `--wt` for executor — required loudly); `claude_rules()` composes the 23 canonical Bash prefix rules plus role-scoped Edit rules (state-dir scope for researcher/verifier/scan; executor adds its `--wt` worktree scope and the state-dir SUMMARY write) into one comma-separated `--allowedTools` value. No `--permission-mode` — the allow list IS the scoping.
- **CCS-06:** the claude arm rides `--model` on both forms (with and without a role), using pi's own `${model[@]+…}` expansion; the header documents pi+claude as model-threaded, codex/omp still never guessed.
- **CCS-05 (watcher):** `watch-run.sh`'s `deny_flip()` fires only on a dead-PID `.running` whose log carries a denial signature, flipping it to `.failed` with the one-line hand-apply receipt (.claude/settings.json / /permissions); a plain abort keeps its orphaned marker.
- **CCS-05 (contracts):** all four dispatch prompt completion contracts (dispatch-plan.sh executor, define research, review verify, codebase-scan) now name the permission-denial path — "never write your own permission rules; reason `permission denial: <the refused call>`; if even the mv/rename is denied, leave the marker — the watcher's denial scan flips it".
- **Callers:** `dispatch-plan.sh` passes `--role executor --wt "$wt_ctx"` (worktree in worktrees mode, repo root in branch mode); define's research dispatch carries `--role researcher`, the stub-net and drift-remap scan dispatches carry `--role scan`; review's verify dispatch carries `--role verifier`.
- **Regression gates:** selftest cases 24 (fake-claude mapping: `-p` + `--model` passthrough + researcher/executor-scoped `--allowedTools`, bare no-role back-compat, loud `--wt` refusal) and 25 (denial flip positive + plain-abort negative) — `SELFTEST PASSED (81 checks)`.

## Task commits

1. **dispatch.sh's claude arm (per-role --allowedTools + --model) and watch-run.sh's denial marker flip** — `a0b97fd` feat(10-03): dispatch.sh claude arm — per-role --allowedTools + --model passthrough; watch-run.sh flips denial-orphaned markers (CCS-03/05/06, todo 26)
2. **Pass the role from every dispatch site and add the denial clause to all four completion contracts** — `37a28dc` feat(10-03): every dispatch site passes its role; the permission-denial recovery clause lands in all four completion contracts (CCS-03/05 callers)
3. **Selftest cases 24 (claude mapping) and 25 (denial flip) + the phase-10 changelog** — `9acd4d9` test(10-03): selftest cases 24 (claude mapping: per-role --allowedTools + --model) and 25 (denial-orphaned marker flip) — 81 checks (CCS-03/05/06 gates)

## Files created/modified

- `scripts/dispatch.sh` — claude arm: per-role `--allowedTools` via `claude_rules()`, `--model` passthrough, `--role`/`--wt` parsing + loud validation; header + usage updated.
- `scripts/watch-run.sh` — `deny_flip()`: dead-PID denial-signature scan flips `.running` → `.failed` with the hand-apply receipt; called from status_of's dead-PID branch.
- `implement/scripts/dispatch-plan.sh` — `wt_ctx` work-context variable (both modes); dispatch call passes `--role executor --wt`; executor completion contract carries the denial clause.
- `define/SKILL.md` — research dispatch `--role researcher`; stub-net + drift-remap `--role scan`; research prompt contract carries the denial clause.
- `review/SKILL.md` — verify dispatch `--role verifier`; verify prompt contract carries the denial clause.
- `prompts/codebase-scan.md` — scan completion contract step 3 carries the denial clause.
- `scripts/auto-selftest.sh` — header changelog notes cases 24/25; the two new cases (fake claude binary, denial-flip fixtures) bring the tally to 81 checks.

## Decisions & deviations

Decisions are the plan's own, pinned in code comments: no `--permission-mode` (the per-role allow list is the scoping); Edit-rule paths repo-root-relative with the absolute-path fallback for out-of-repo worktrees; `deny_flip` fires only on terminal (dead-PID) state with a denial signature in the log. See frontmatter key-decisions.

One deviation (frontmatter): the plan's echo block for dispatch-plan.sh's executor completion contract wrapped `the` / `watcher's…` across two echo lines, which would have broken both the task's verify grep and the plan's final checklist (both require the contiguous string `the watcher's denial scan flips it (CCS-05)` in the source). Minimum fix: moved the word `the` from the end of the fifth echo line to the start of the sixth — same echo count, same emitted prompt prose, only the wrap point changed. Nothing else deviated.

## Next phase readiness

The claude dispatch half of todo 26 is wired, contract-pinned, and regression-gated (81 checks). Flag-spelling honesty per the plan's own note: the `--allowedTools` spelling is pinned by selftest case 24 as a string contract and by banked live evidence, not by a local `claude --help` (no claude CLI on this machine — 10-RESEARCH's named risk); a live harness=claude mismatch is a one-line fix in dispatch.sh's claude arm, and live verification on an actual harness=claude host remains the phase's ship-side concern (success criterion 2).
