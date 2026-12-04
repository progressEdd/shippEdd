# Phase 08-suite-polish-sweep Context

**Gathered:** 2026-12-03 — via `/skill:define`; todos 14–21 were banked across 2026-11-19 → 2026-12-02 and promoted in one batch, so their Research and Decisions below are pre-settled input

**GitHub parent:** #78

**Todos:** 14–21

## Goal

Deliver the 8 promoted todos (14–21) — one-branch-one-PR phase flow, batched-and-explained bootstrap setup, tilde-path shorthand, mattpocock PR-body instructions, retired UI-safety gate, dispatch `--status` live readout, harness-headless dispatch — plus the todo-lifecycle handoff: review's ship sweep moves promoted todos pending → done.

## Decisions

| # | Question | Decision | Why | Issue |
|---|-----------------------------------|-------------------|---------------------------|
| 1 | Phase 08 scope | All 8 banked todos (14–21) promoted | User's call at roadmap mint — "commit the pending todos and promote them to the phase" | #79 |
| 2 | Todo 16 — home-path convention | `~` is the shorthand for the home directory in all prompts — never `/home/<user>/…` — now that the worktree flow works | AGENTS.md rule 1 already mandates it; worktree machinery shipped in phases 02–07, so the "once it works" condition is met | #80 |
| 3 | Todo 17 — no new skill | No `pr` skill, nothing vendored; the mattpocock Summary/Evidence/Merge Danger template lands as additional instructions on the existing PR-submission surfaces | Settled at todo capture by the user's corrections | #81 |
| 4 | Todo 18 — toggle defaults | Research stays ON (verify only); `workflow.ui_safety_gate` enabled iff `workflow.ui_phase` *(gate half superseded by #16 — the key retires)* | The gate is declared-but-never-consumed today; pairing it with UI phase OFF is the wrong default combo | #82 |
| 5 | Todo 19 — toggle explanations | The toggles question includes what + why per toggle, on combo and customize paths | Meanings exist only in README today; the wizard never surfaces them | #83 |
| 6 | Todo 20 — readout scope | Readout covers the dispatched researcher and implementer runs; it mirrors the subagent display (task, tool-call log, footer stats), not a bespoke format | Settled at capture | #84 |
| 7 | Todo 21 — config key | Harness setting is a first-class key in `.planning/config.json`, aligned with bootstrap's harness question; the `SHIPPEDD_EXECUTOR_CMD` env hook stays for auto-selftest | Settled at capture | #85 |
| 8 | Todo 20 — readout harness scope | One universal readout in the pi display shape (task, rolling tool-call log, turns/tokens/ctx/$/model footer) rendered for every harness; collection respects each harness's headless mode and log format | User's call in grilling — pi's format is the target everywhere, not a pi-only feature | #86 |
| 9 | Todo 14 — phase flow | Phases are single-target: one landing branch declared at define (this repo: `master`); all plans accumulate on one branch; merge-back runs once at phase end, opening the phase's single PR. The vendored refresh leaves the phase loop entirely — the subtree gets pulled later, on demand | User's call — "just focus on master, we can pull the subtree later"; kills the mid-loop consumer merge structurally | #87 |
| 10 | Todo 17 — PR body ownership | merge-back dumps mechanical takeaways (SUMMARY-derived) as the single PR's initial body; review's ship step composes the final mattpocock-shaped body by editing that PR (instructions file lives skill-local at `review/`); the user's merge is the final review gate | User's call — judgment lives in review's LLM, not the bash script; the PR becomes the user-facing final review | #88 |
| 11 | Subtree pull | Deferred, manual, zero machinery: phase 08 builds nothing (no script, no job, no plan) — the vendored copy catches up later via a manual git chore whenever wanted; after 08's ship the copy simply stays stale until then | User's call — "we can do that later, no need to expend resources on doing it" | #89 |
| 12 | Ship-vs-merge ordering | Ship completes with the PR open: review verifies, composes the body, ticks the roadmap, runs the mirror sweep; the user merges at leisure; plan issues close via the PR's `Closes #N` keywords on merge, with the mirror's guarded closes + backfill sweeping stragglers | User's call — keeps ship non-blocking, matches disposition-pr's never-block semantics | #90 |
| 13 | Todo 15 — wizard batching | Themed blocks of ≤5 questions with a running block count; a skip-the-wizard escape writes the recommended defaults and shows the user a summary of what was applied, pointing at the README for self-serve changes | User's call — "yes have a recommended defaults and gives the user a summary" | #91 |
| 14 | Todo 16 — sweep scope | Everything the suite authors or displays: SKILL.md prose, scripts' echo/receipt/help output, personas, bootstrap templates, READMEs — home paths render `~/…`; functional internals (paths bash operates on, logs, markers) stay absolute where required | User's call — "everything" | #92 |
| 15 | Todo 19 — explanation placement | One-breath preamble above the question — per-toggle what + why one-liners, then the pure canonical ❓ block; the customize path's per-toggle questions get the same preamble treatment | User's call — step 4b's established pattern | #93 |
| 16 | Todo 18 — gate retirement | `ui_safety_gate` retires entirely: bootstrap stops writing the key, existing configs' stale keys are silently ignored with a comment/note added to their `config.json`, README documents the retirement; UI safety = the confirmation every grilling round already ends with | User's call — "make it silent and add a comment to the user's config"; supersedes #4's gate half | #94 |
| 17 | Todo lifecycle | Promote stops moving todos — they stay in `todos/pending/` for the phase's life; the phase's CONTEXT carries the `todos:` linkage (this file: 14–21); review's ship step moves them to `todos/done/` as its final sweep (accepted gaps noted; FX reopens leave them put); phase 08's own ship moves 14–21 — the inaugural run | User's call — "we'd rather have review take care of it"; done/ should mean delivered, not planned | #95 |
| 18 | Unverifiable harnesses | Ship claude/codex/omp as clearly-marked experimental entries: pi verified live; the others carry best-hypothesis invocations with a graceful failure path (spawn fails → receipt names the hand-run command, run never blocks); the README marks their status honestly | User's call — the mapping table ships complete and honest rather than cut or unverified-blocked | #96 |

## Constraints

- Two-branch dogfood architecture: canonical `master` (suite source at root) + vendored `progressEdd` (`.agents/skills/shippEdd/` copy, `.planning/`) — phases target master only now; the vendored copy catches up via the later subtree pull, accepted stale between pulls
- One landing branch per phase: the planner never splits `target:` within a phase; implement's consumer merge-point case (mid-loop merges) is removed; mixed-target plans are rejected with a visible error, not silently honored
- The phase's single PR is opened by merge-back at phase end (body = takeaway dump); review edits that PR — it never creates a second one
- `disposition: pr` semantics unchanged: nothing auto-merges; the user merges the phase PR by hand
- Default single-target repos must need no change — they already get the one-branch/one-PR shape
- Marker/log/PID dispatch contract unchanged under harness-headless dispatch (todo 21)
- PR-body template is instructions on the existing surfaces, never a new skill or vendored copy (todo 17)
- Todo lifecycle: `todos/done/` means delivered-by-a-shipped-phase — promote leaves todos in `pending/`; only review's ship sweep moves them

## Open questions

- none — frontier is clear; research ran (08-RESEARCH.md) and its open facts resolved as experimental entries per decision #18
