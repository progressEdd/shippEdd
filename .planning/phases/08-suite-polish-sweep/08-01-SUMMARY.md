---
status: complete
duration: 5min
key-files:
  created: []  # none — this plan edits existing docs/templates only
  modified:
    - bootstrap/templates/NN-0N-PLAN.md
    - bootstrap/templates/NN-CONTEXT.md
    - bootstrap/personas/planner.md
    - define/SKILL.md
    - todo/SKILL.md
    - todo/README.md
requirements-completed:
  - todo 14 (contract half) — single-landing-branch law carried by the plan/CONTEXT templates, the planner persona, and define's scaffold+dispatch
  - todo-lifecycle producer half (success criterion 9, decisions 9 + 17) — promote stops graduating todos; CONTEXT seeds the **Todos:** linkage and **Landing branch:** line
key-decisions:
  - "Plan text applied verbatim; all exact-string contracts matched first pass — no substitutions"
  - "GitHub mirror progress reported after each task commit ([08-01] T1–T3 ✓ on issue #97); no mirror failures"
deviations:
  - none
---

# Plan 08-01 Summary: Phase declares one landing branch; promote stops graduating todos

The contract half of the one-branch-one-PR phase flow is law in every authored surface: templates, planner persona, and define all carry the single-landing-branch rule, and todo --promote now leaves todos in `todos/pending/` with a CONTEXT-seeded `**Todos:**` linkage for review's future ship sweep.

## Accomplishments

- The plan template's `target:` frontmatter now declares the phase's ONE landing branch (same value on every plan), and its trailing comment states the one-branch-one-PR law (todo 14) including visible refusal of mixed-target phases — no "per-target agent worktree" phrasing remains.
- The CONTEXT template header gains `**Landing branch:**` and `**Todos:**` lines (in that order, after `**Gathered:**`) — the Todos line is the linkage review's ship sweep reads at graduation (08-04).
- The planner persona's `## Waves and dependencies` bullet is now "One landing branch per phase": same target on every plan, mixed-target plan sets refused at dispatch, no two plans share a wave.
- `define` fills the Landing branch line at scaffold (default `master`), drops the Todos line for fresh grilled phases (repair-never-overwrite for promoted ones), and its planner dispatch prompt carries the single-landing-branch rule verbatim; the "what to check" bullet now calls a target split a rewrite, never a patch.
- `todo --promote` no longer moves todos: mode B step 4.4 seeds `**Landing branch:** master` + `**Todos:** <ids>` into the CONTEXT header, step 4.5 is "Leave the todos in pending", the receipt says todos stay in `todos/pending/` (graduated by review's ship sweep), and ground rules 2/3 + mode A's NN inference + the README all name review's ship sweep as the sole graduation point (decision 17).

## Task commits

1. **Templates + planner persona carry the single-landing-branch law and the two new CONTEXT header lines** — `f8ff531` feat(08-01): single-landing-branch law in plan/CONTEXT templates + planner persona; CONTEXT header gains Landing branch and Todos lines (todo 14)
2. **define scaffolds the landing branch and hands it to the planner** — `f8d4330` feat(08-01): define scaffolds the Landing branch line, drops Todos for grilled phases, passes single-target rule to the planner (todo 14)
3. **todo promote leaves todos pending, seeds the Todos linkage** — `b6ffb41` feat(08-01): todo promote leaves todos pending with Todos+Landing-branch linkage seeded in CONTEXT; ship sweep is the graduation point (todo 14, decision 17)

## Files created/modified

- `bootstrap/templates/NN-0N-PLAN.md` — `target:` frontmatter + trailing comment restate the single-landing-branch law (one branch, one PR per phase — todo 14)
- `bootstrap/templates/NN-CONTEXT.md` — header gains `**Landing branch:**` and `**Todos:**` lines after `**Gathered:**`
- `bootstrap/personas/planner.md` — "One landing branch per phase" bullet replaces the per-plan target rule; same-wave prohibition now applies to all plans of a phase
- `define/SKILL.md` — step 2 fills Landing branch + deletes Todos for grilled phases; step 6 prompt and check list carry the single-target rule
- `todo/SKILL.md` — ground rules 2/3, mode A NN inference, mode B steps 4.4/4.5 and the receipt rework the promote lifecycle (todos stay pending)
- `todo/README.md` — What it does / promoted-todos answer / disturb answer / It's-working-if bullets describe the pending-through-phase-life lifecycle

## Decisions & deviations

None — followed plan as written. All exact-string replacements matched first pass; each task's verify printed its marker (`TEMPLATE-LAW-OK`, `DEFINE-SINGLE-TARGET-OK`, `TODO-LIFECYCLE-SEED-OK`) and the full gate ended `SELFTEST PASSED (61 checks)`. Mirror progress reported cleanly after every task. (Cosmetic observation only: the plan's task 3 prose said "five exact edits" while listing six chunks in `todo/SKILL.md`, and task 1 labeled the replaced comment paragraph "second" where the file has it first — both label oddities, the exact-match contracts were unambiguous and applied verbatim.)

## Next phase readiness

Ready for 08-02 (machinery: implement's merge-point rework + visible mixed-target refusal — the law these docs now declare) and 08-04 (review's ship sweep, which consumes the `**Todos:**` linkage and moves todos to `todos/done/` as phase 08's inaugural run). No blocking state: worktree clean, 3 atomic commits on `agent/08-suite-polish-sweep/master`, selftest green.
