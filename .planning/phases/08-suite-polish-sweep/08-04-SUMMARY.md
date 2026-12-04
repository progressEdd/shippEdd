---
status: complete
duration: 8min
key-files:
  created: []
  modified:
    - review/SKILL.md
    - review/README.md
requirements-completed:
  - todo 17 review half (decisions 10 + 12) — review's ship step composes the phase PR's final mattpocock-shaped body (Summary / Evidence / Merge Danger per this skill's `review/pr-format.md`) by EDITING the PR merge-back opened at phase end: `gh pr view` locates `agent/<NN>-<slug>/<target>`, `gh pr edit --title … --body-file` writes the final body built from the SUMMARYs + VERIFICATION.md + the takeaways draft, preserving the body's `Closes #N` lines verbatim; a `PR unavailable` receipt is relayed as one line, `auto-merge` skips silently — never a second PR, never a merge, ship completes with the PR open (the user's merge is the final review gate)
  - decision 12 — the old Push/PR block is gone wholesale: the ❓ "Push and open a PR for this phase?" question, its `base=…` / `git diff --name-only` change-scope computation, the "phase digest" body description, and the docs-only/auto-merge push fallback are all deleted from the ship sequence; ground rule 6, the intro, the frontmatter description, the ship receipt's PR line ("awaiting the user's merge"), and the step-6 handoff clause all speak the new edit-not-create flow
  - decision 17 (todo-lifecycle consumer half) — ship item 4 "Todo graduation — the ship's sweep" reads the CONTEXT header's `**Todos:** <ids>` linkage, expands ranges/comma lists, and moves `<state>/todos/pending/<id>-<slug>.md` → `<state>/todos/done/` (filename unchanged, `mkdir -p` once, already-gone files skipped silently, accepted gaps don't hold a todo back), riding the item-5 ship-mutations commit; grilled phases carry no Todos line and read `—`; the ship receipt gains the `todos` line
  - review/README.md documents the new ship flow — graduation (pending → done, the ship's final sweep), PR edit-not-create per `pr-format.md` (credit chain: Matt Pocock's engineering `pr` skill ← HumanLayer's `show-me`), the user-merge final gate, and an "It's working if" bullet asserting todos in `todos/done/` and the composed PR body with `Closes #N` intact and open for the user's merge; the "offering a PR only per policy" disposition+scope phrasing is gone
key-decisions:
  - "Plan text applied verbatim throughout — all six SKILL.md edits and all three README.md edits byte-exact against the plan (inserted items 4 and 7, the renumbered sequence, the receipt, and every replaced clause diff-verified against the plan source); the only adaptation is the archive-offer cross-reference fix recorded under deviations"
  - "Ship sequence renumbered 1–8 exactly per the plan: Todo graduation as item 4, the ship-mutations commit as item 5 (the moves ride it), archive offer as item 6, Phase PR body as item 7 replacing the old Push/PR block wholesale, mirror ship sweep as item 8; SKILL-level Step 4/5/6 references and the archive offer's 'step 2' / 'step 1' references were checked and remain correct"
  - "GitHub mirror progress reported after each task commit ([08-04] T1–T2 ✓ on issue #100), invoked via the installed-skill path from the main checkout (the worktree holds the suite at root and has no `.planning` — the form 08-02/08-03 established); no mirror failures"
deviations:
  - "Task 1 renumber side-effect: the plan says the archive offer becomes item 6 'content unchanged', but its decline branch ended 'and continue at step 6' — a cross-reference to the old item-6 Push/PR block the plan itself deletes; left verbatim it would point at the archive offer itself after the renumbering, so the minimum fix was applied ('continue at step 7' — the new Phase PR body item) in review/SKILL.md: one word, no other content changed"
---

# Plan 08-04 Summary: review ships by composing the PR body and graduating the todos

The judgment half of the PR-body work and the todo-lifecycle handoff's consumer half are landed: review's ship no longer offers to create a PR — it composes the final Summary / Evidence / Merge Danger body of the phase's single PR by editing it (the user's merge is the final review gate), and its final sweep graduates the phase's promoted todos `todos/pending/` → `todos/done/`, driven by the CONTEXT `**Todos:**` linkage 08-01 seeded.

## Accomplishments

- `review/SKILL.md` ship sequence reworked to 1–8: item 4 **Todo graduation** reads the phase's `<NN>-CONTEXT.md` header (`**Todos:** <ids>` iff promoted from banked todos; grilled phases read `—`), expands ranges like `14–21` or comma lists, and moves each `todos/pending/<id>-<slug>.md` to `todos/done/` unchanged — todos stay pending through planning, execution, gap loops, and FX re-opens, and only this green-ship sweep moves them; the moves ride the item-5 ship-mutations commit.
- Item 7 **Phase PR body** replaces the old Push/PR block wholesale: iff disposition `pr` (via `runs-dir.sh disposition`, absent = `pr`), locate `agent/<NN>-<slug>/<target>` with `gh pr view --json url`, then compose the final body per this skill's `review/pr-format.md` from the SUMMARYs, VERIFICATION.md, and merge-back's takeaways draft — PRESERVING `Closes #N` lines verbatim — and write it with `gh pr edit --title "Phase <NN>-<slug>: <goal>" --body-file <scratch>`. No PR to edit → relay merge-back's receipt line; `auto-merge` → skip silently. The ❓ push/PR question, the `base=…`/`git diff --name-only` scope computation, and the "phase digest" paragraph are gone (verify asserts their absence).
- Ground rule 6, the intro, the frontmatter description, the ship receipt (new `todos` line; PR line now "awaiting the user's merge"), and the step-6 handoff clause all speak the new flow: review NEVER merges the PR and never opens a second one — the user's merge is the final review gate (todo 17, decision 12).
- `review/README.md` documents the new ship flow in "What it does", "What does review do to git?", and the closing "It's working if" bullet — graduation, edit-not-create per `pr-format.md` (with the mattpocock → HumanLayer credit chain), and the user-merge final gate; no "offering a PR only per policy" phrasing remains.
- Full gate re-run end-to-end: `SELFTEST PASSED (64 checks)` over 20 cases, both task verify markers printed (`REVIEW-SHIP-REWORK-OK`, `REVIEW-README-SHIP-OK`).

## Task commits

1. **review/SKILL.md — ship sequence rework (graduation + PR-body composition, no PR question)** — `22a130b` feat(08-04): review ship sequence rework — todo graduation item 4, phase PR body via gh pr edit replaces the push/PR question (todos 14+17, decisions 10+12+17)
2. **review/README.md — document the new ship flow** — `40b75a2` feat(08-04): review README documents the new ship flow — todo graduation, PR body edit-not-create, user-merge gate (todo 17, decisions 10+12+17)

## Files created/modified

- `review/SKILL.md` — ship step 5 renumbered 1–8 (todo graduation as item 4, Phase PR body as item 7 replacing Push/PR, mirror sweep as item 8), receipt gains the `todos` line, ground rule 6 / intro / description / handoff reworked to the edit-not-create flow
- `review/README.md` — "What it does", "What does review do to git?", and "It's working if" updated to the graduation + PR-body ship flow

## Decisions & deviations

Plan text applied verbatim throughout — every inserted block (items 4 and 7, the receipt) and every replaced clause was diff-verified byte-exact against the plan source; the one deviation is recorded in the frontmatter: the archive offer's decline branch said "continue at step 6", which the plan's own renumbering turned into a self-reference (item 6 is now the archive offer itself), so it was corrected to "step 7" (the new Phase PR body item) — one word, the minimum change that keeps the renumbered sequence's cross-references coherent.

Observed, untouched (outside the plan's three edits, recorded for the next docs sweep, not worked): `review/README.md`'s Prerequisites bullet still says "`gh` plus a git remote are needed only for the optional PR path and mirror-ship steps (a plain push needs only the remote)" — mildly stale against the new no-push ship flow.

## Next phase readiness

Wave 4 of 8 is complete on `agent/08-suite-polish-sweep/master` (commits `22a130b`, `40b75a2` await merge-back with the phase's other waves). The review skill is now ready for phase 08's own ship as the inaugural run of both halves: todos 14–21 graduate from `todos/pending/` to `todos/done/` (the CONTEXT header carries `**Todos:** 14–21`), and the phase PR `agent/08-suite-polish-sweep/master` gets its final Summary / Evidence / Merge Danger body composed over merge-back's takeaways draft, staying open for the user's merge. Remaining waves: 08-05 (bootstrap), 08-06 (dispatch), 08-07 (readout), 08-08 (tilde).
