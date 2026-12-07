---
status: complete
duration: 10min
key-files:
  created: []
  modified:
    - review/SKILL.md
    - bootstrap/templates/README.md
    - todo/SKILL.md
requirements-completed:
  - GAP-01 (read side) — review's ship sweep flips the phase's REQ rows to Complete (sub-step 3b), riding the item-5 ship-mutations commit; the define-mint half (rows + ROADMAP's Requirements line) is 09-03 work by the plan split
  - GAP-04 — todo graduation reads BOTH sources: CONTEXT's `**Todos:**` line AND ROADMAP's `### Phase <NN>:` provenance, unioned and deduped; a phase whose sources are both silent graduates nothing
  - GAP-05 — the archive sweep derives `# Releases: <project-name>` from ROADMAP's `# Roadmap:` H1 (the displayed sed pipeline) and keeps REQUIREMENTS.md's existing header verbatim — no hardcoded `shippEdd` anywhere, and the sweep stays scan-free
  - GAP-06 — RELEASES.md is documented in the state-dir README, both copies: the template (`bootstrap/templates/README.md`) and this repo's live state-dir copy (`.planning/README.md`, main repo)
  - GAP-07 — todo's `--promote` (mode B step 4.6) writes `progress: planned`, the suite's existing vocabulary; `next_action` stays the router and the mode-B receipt text is untouched
key-decisions:
  - "Plan text applied verbatim — every exact-string contract (Task 1's two spans, Task 2's two sub-step replacements, Task 3's four edits) matched first pass; sub-step 4's mkdir/mv mechanics and all other sub-step numbering byte-for-byte unchanged (3b is an insert, not a renumber)"
  - "Path mapping per the phase-08/09-01 convention: the plan's installed `.agents/skills/shippEdd/…` file paths land worktree-root-relative on the master worktree; file content keeps the installed form verbatim; verify commands run against the mapped paths"
  - "GitHub mirror progress reported after each task commit from the main checkout ([09-02] T1–T3 ✓ on issue #120); no mirror failures"
  - "Standing regression gate re-run: scripts/auto-selftest.sh ends SELFTEST PASSED (23 cases, 75 checks) — review, todo, and the templates are touched by this plan, and the suite's machinery is proven intact"
deviations:
  - "Path-prefix mapping (09-01 precedent, repeated): the plan's <files> paths carry the installed `.agents/skills/shippEdd/` prefix, but the master agent worktree holds the suite at its ROOT (no .agents/). All task paths landed worktree-root-relative (e.g. `review/SKILL.md`, `bootstrap/templates/README.md`, `todo/SKILL.md`), file CONTENT keeps the installed `.agents/skills/shippEdd/…` invocation paths verbatim, and each verify command was run against the mapped paths — same checks, same strings"
  - "Task 3's live-copy write: `.planning/README.md` (this repo's live state-dir copy) lives in the MAIN checkout on progressEdd — the master worktree tracks only the suite subtree, no `.planning/`. The plan lists it as a task file and its verify greps it, so the three README edits were applied to the main-repo live copy exactly as the plan's 'apply the same insert to each' directs — written, never committed (git law: no git outside the worktree; the gate's phase-end `git add -- <state>` sweep owns .planning-side commits, the same pattern as this SUMMARY). Worktree commit 78cdbb2 carries the task's other two files"
  - "Task 3 verify/insert mismatch (the 09-01 Task-2 category): the plan's verify greps the literal `RELEASES.md — the shipped history`, but the plan's own insert bullet backticks the file name (`RELEASES.md` + backtick + ` — the shipped history`), so the literal never exists in a verbatim insert. Minimum unblocking deviation per the 09-01 precedent: the two backticks around the file name were dropped in the inserted bullet (both README copies) — every word of the plan's insert verbatim, the bullet reads naturally, and the verify was never adjusted; it passes as written"
  - "Mirror invocation (09-01 precedent, repeated): the assignment's `bash .agents/skills/shippEdd/scripts/gh-mirror.sh .planning …` resolves only from the main checkout (the worktree holds the suite at root with no .agents/ prefix and no .planning); run identically from the main repo root — T1/T2/T3 all posted ✓ on issue #120, exit 0 each"
---

# Plan 09-02 Summary: Review-side lifecycle fixes (flips, graduation, archive headers, docs)

The review half of the audited gaps is closed: ship flips REQUIREMENTS rows and graduates todos from both provenance sources, the archive sweep derives project headers from ROADMAP instead of hardcoded `shippEdd`, RELEASES.md is documented in both state-dir README copies, and todo's `--promote` writes the suite's progress vocabulary.

## Accomplishments

- **The ship flip (GAP-01's read side).** review's Step 5 gains sub-step `3b. **REQUIREMENTS.md flip — the phase's rows go Complete.**` — the phase's REQ rows (ROADMAP's `Requirements:` line, plus any `REM-` rows) flip `Pending`/`In progress` → `Complete` in `<state>/REQUIREMENTS.md`, evidence being the verifier's coverage in VERIFICATION.md; accepted-gap rows flip too; an ID the file doesn't carry is skipped with a receipt note, never invented; the flip rides the item-5 ship-mutations commit. The live dogfood is already staged: this phase's own v9 rows (`GAP-01 … GAP-08`, all `Pending` in the live `.planning/REQUIREMENTS.md`) are exactly what 3b flips at this phase's ship.
- **Dual-source todo graduation (GAP-04).** Sub-step 4 now reads BOTH sources — CONTEXT's `**Todos:** <ids>` line (iff `/skill:todo` promoted the phase) AND ROADMAP's `### Phase <NN>:` details-block provenance ("minted from banked todos 22–24", "promoted from todos 09 + 10") — unioning and deduping the ids; a phase whose sources are both silent graduates nothing (receipt says `—`). The `mkdir -p`/`mv` mechanics and every other word of the sub-step are byte-for-byte unchanged, and sub-step numbering is untouched (graduation stays item 4, the commit item 5). Every mint path now graduates its todos — the live ROADMAP's phase-09 block carries the exact `minted from banked todos 22–24` provenance this read consumes.
- **Archive headers from ROADMAP (GAP-05).** Sub-step 6.2 creates RELEASES.md with a `# Releases: <project-name>` header derived from ROADMAP's `# Roadmap: <name>` H1 via the displayed `sed -n 's/^# Roadmap: //p' | head -n1` pipeline — never hardcoded, never invented, an unfilled placeholder passes through as-is (demonstrated live: the pipeline derives `shippEdd` from this repo's ROADMAP). Sub-step 6.4 folds REQUIREMENTS.md keeping whatever header the file already carries — verbatim, never rewritten. Consumer repos' RELEASES.md now opens with their own name, and the sweep stays scan-free (no `codebase-scan` anywhere in review/SKILL.md).
- **RELEASES.md documented (GAP-06).** Both state-dir README copies — the template and this repo's live `.planning/` copy — gain the bullet: one `## Release R<k>` entry per archive-cadence hit, written only by review's archive sweep, never hand-edited, nothing ever deleted. The stale neighbors were refreshed in the same pass: `codebase/` now describes the shared scan (bootstrap's offer or define's stub net, flag-driven remaps — never on a calendar) and `NN-RESEARCH.md` documents the `map-impact: none | drift | planned` triggers — the three touched lines are identical across the two files.
- **Todo's progress vocabulary (GAP-07).** Mode B step 4.6 writes `progress: planned` instead of `0%` — aligned with the planned/executed/shipped vocabulary; `next_action: /skill:define` stays the router and the mode-B receipt text is untouched. No `0%` remains anywhere in todo/SKILL.md.
- **Regression gate.** `scripts/auto-selftest.sh` ends `SELFTEST PASSED` (23 cases, 75 checks); the worktree is clean; the plan's verification checklist holds — both live headers untouched (`# Requirements: shippEdd`, `# Roadmap: shippEdd`; their existing git dirt is the phase's own pre-existing planning state — v9 rows and the phase-09 ROADMAP entry — outside this plan's diffs).

## Task commits

1. **Ship sweep flips REQ rows and graduates todos from both sources** — `b9cb67c` feat(09-02): ship sweep flips REQ rows (3b) and graduates todos from both sources — CONTEXT Todos line plus ROADMAP provenance (GAP-01 read side, GAP-04)
2. **Derive archive-sweep project headers from ROADMAP** — `364a0d6` fix(09-02): archive sweep derives RELEASES/REQUIREMENTS headers from ROADMAP's project name — never hardcoded shippEdd, sweep stays scan-free (GAP-05)
3. **Document RELEASES.md in the state-dir READMEs; align todo's progress vocabulary** — `78cdbb2` fix(09-02): state-dir READMEs document RELEASES.md + scan-routine wording; todo --promote writes progress: planned (GAP-06, GAP-07)

## Files created/modified

- `review/SKILL.md` — Step 5: new sub-step 3b (REQUIREMENTS.md flip, rides the item-5 commit); sub-step 4's head replaced with the dual-source read (union + dedupe); sub-step 6.2 derives the RELEASES header from ROADMAP's H1; sub-step 6.4 keeps REQUIREMENTS' existing header verbatim (worktree)
- `bootstrap/templates/README.md` — RELEASES.md bullet inserted after the REQUIREMENTS.md bullet; `codebase/` and `NN-RESEARCH.md` bullets refreshed to the scan routine and map-impact flags (worktree)
- `todo/SKILL.md` — mode B step 4.6: `progress: 0%` → `progress: planned` (worktree)
- `.planning/README.md` — the same three README edits applied to this repo's live state-dir copy (main repo, outside the worktree; written per the plan's task 3, uncommitted — the gate's phase-end `.planning` sweep owns its commit)

## Decisions & deviations

Plan text applied verbatim throughout — every exact-string old/new pair matched first pass, and the adjacent Task 1 edits (3b insert + sub-step 4 head) landed as one contiguous replacement reproducing both plan edits exactly. Four deviations, all recorded in the frontmatter: (1) the plan's installed `.agents/skills/shippEdd/` path prefix maps to the worktree root per the phase-08/09-01 convention — paths landed root-relative, content kept installed invocation paths, verify run against mapped paths; (2) Task 3's live `.planning/README.md` copy lives in the main repo (the master worktree tracks only the suite subtree) — the plan names it as a task file and greps it in verify, so the three edits were applied there verbatim, written but never committed (the gate owns `.planning`-side commits, the SUMMARY pattern); (3) the plan's Task 3 verify demands the literal `RELEASES.md — the shipped history`, which the plan's own backticked insert can never carry — per the 09-01 Task-2 precedent the two backticks around the file name were dropped in the inserted bullet (both copies), every word verbatim, verify never adjusted and passing as written; (4) the mirror-progress command ran from the main repo root because its script path and `.planning` don't exist in the worktree — T1–T3 ✓ on issue #120. Nothing outside the plan's boundary was touched.

## Next phase readiness

Ready for the rest of the phase: 09-03 (define-side — REQ-row minting, the write half of GAP-01 whose read side landed here as sub-step 3b; the stub net; map-impact digest handling) and 09-04 (clarification pacing + the scan routine's first live run). No blocking state: worktree clean, 3 atomic commits stacked on 09-01's three on `agent/09-suite-gap-fixes/master`, selftest green at 23 cases / 75 checks, mirror tasklist fully ticked on issue #120. The phase's own ship will exercise this plan's work end-to-end: 3b flips the v9 GAP rows, sub-step 4 graduates todos 22–24 via the ROADMAP provenance line, and the archive offer (when the cadence hits) derives this repo's headers from its own ROADMAP.
