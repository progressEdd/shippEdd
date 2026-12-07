# Phase 09-suite-gap-fixes Context

**Gathered:** 2026-12-06 — via `/skill:define`; todos 22 + 23 were banked 2026-12-06 and minted into this phase at the user's call ("take the pending todos and make it into a new phase"); todo 24 was captured live during this phase's grilling and folded in by the same call — their Research and Decisions below are pre-settled input

**GitHub parent:** #106

**Landing branch:** master

**Todos:** 22–24

## Goal

Close the six audited suite-lifecycle gaps (todo 23), fix define's grilling to pause on clarification replies (todo 24), and land the one shared codebase-scan routine with its settled triggers — bootstrap's offer, define's stub net, and flag-driven remaps (todo 22).

## Decisions

| # | Question | Decision | Why | Issue |
|---|-----------------------------------|-------------------|---------------------------|
| 1 | Phase 09 scope | Both pending todos minted into one phase (22 + 23) | User's call at phase mint — the todos are intertwined by the shared scan-routine decision, so one phase carries both | #107 |
| 2 | Fix target | Current master only — stevedore's vendored suite copy is a stale pull and out of scope | Todo 23 decision — the subtree refresh is handled separately by the user | #108 |
| 3 | Scanner count | One scan routine, two triggers — this phase owns on-demand reachability + stub-detection; todo 22's release-time trigger lands on the same routine | Todo 23 decision — never two scanners; whichever executes first builds the routine the other reuses | #109 |
| 4 | Gap list | The six 2026-12-06 audit findings are the accepted, fixed scope — this phase implements them, it does not re-audit | Todo 23 decision — a fix session implements findings, it doesn't re-derive them | #110 |
| 5 | Todo 24 (define clarification pacing) | Captured live in this grilling and minted into phase 09 — extended mid-grilling: explanations must build coworker-explainable understanding of each decision's what, why, and tradeoffs, not just unblock the question | User's call — "as part of this phase", banked as a pending todo then folded in; the addendum sets the explanation bar | #111 |
| 6 | Fix 1 — REQUIREMENTS.md authorship | Mint: define mints REQ rows during grilling (REQUIREMENTS.md + ROADMAP's Requirements line); review flips statuses at ship | User's pick — every reader of the artifact already exists (verifier, review tiebreaks, archive fold); only the writer was missing | #112 |
| 7 | Fix 3 — todo graduation linkage | Review's ship sweep also reads ROADMAP phase-details provenance ("minted from banked todos …"), alongside CONTEXT's `**Todos:**` line — no new write-path | User's pick, same logic as the scan design — read what's already recorded at the lifecycle points; retroactively un-strands already-minted phases | #113 |
| 8 | Fix 2 + todo 22 — the scan routine | Researcher MODE B launched from a shared static prompt file (pr-format pattern) via the unchanged `dispatch.sh`; triggers: bootstrap's one-time offer (decline re-pointed to define's auto-fill), define's **stub net** (unfilled `**Mapped:**` → one background fill — fires at most once per repo, brownfield and greenfield alike), and flag-driven remaps — no calendar/archive cadence anywhere; run shape (one run vs 4 parallel probes) and watcher-kind are planner territory | User's picks — one routine, tokens spent only when a trigger fires | #114 |
| 9 | Fix 2 + todo 22 — remap flags | `NN-RESEARCH.md` gains frontmatter `map-impact: none \| drift \| planned`; `drift` (map wrong now) auto-fires the background scan at define's research digest; `planned` (phase will re-architect) goes grilling → minted REM REQ row → review verifies at ship; `none` costs nothing | User's frontmatter idea — machine-readable, traceable end-to-end (flag → digest/decision → REQ row → ship verify → advanced `**Mapped:**`), and token-frugal | #115 |
| 10 | Fix 6 — STATE progress value at promote | `planned` — todo's `--promote` writes the suite's existing vocabulary instead of `0%` | User's pick — vocabulary alignment; `next_action` stays the true router (the premature value is cosmetic); verified unfixed as of today (todo/SKILL.md:117 still writes `0%`) | #116 |
| 11 | Dogfooding | Mint phase 09's own REQ rows now (the first exercise of decision 6); the fixed review flips them at this phase's own ship | User's pick — end-to-end proof of the mint → verify loop; scan first-fill and todo graduation are already covered by success criterion 3 and the locked linkage | #117 |
| 12 | Todo 24 scope | The clarify-pause rule lands in define's grilling AND bootstrap's setup interview — user's formulation: all of the user's questions answered before the next question battery fires; grilling lives in define | User's pick after the tradeoff explanation — same mercy at first-run setup, ~three lines of prose | #118 |

## Constraints

- Fixes land on current master only — nothing documents old-copy (stevedore vendored) behavior
- One scan routine, one shared prompt file, unchanged dispatch machinery — a second scanner is never built (the original "two triggers" framing is superseded by decisions 8–9: bootstrap's offer, define's stub net, flag-driven remaps)
- The six findings are the accepted gap list; re-auditing is out of scope
- Remaps are flag-driven (stub / observed drift / accepted planned-impact row) — no calendar or archive-cadence rescans; the archive sweep does nothing scan-related
- Token frugality: no scan runs unless one of the three triggers fires

## Open questions

- none — frontier is clear
