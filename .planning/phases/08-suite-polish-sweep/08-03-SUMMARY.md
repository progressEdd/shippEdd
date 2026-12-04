---
status: complete
duration: 8min
key-files:
  created:
    - review/pr-format.md
  modified:
    - implement/scripts/merge-back.sh
    - scripts/auto-selftest.sh
requirements-completed:
  - todo 17 (instructions file, decision 3) — review/pr-format.md carries the Summary / Evidence / Merge Danger shape with the mattpocock → HumanLayer credit chain; no new `pr` skill, nothing vendored
  - decision 10 (mechanical half) — merge-back.sh composes the phase's single landing PR's initial body as a SUMMARY-derived takeaways dump (per-plan title, one-liner, Accomplishments bullets); the judgment half (final-body composition) stays with review's ship step in 08-04
  - selftest proof (case 16) — synthetic SUMMARYs take the real template shape and case 16 asserts the Takeaways heading, the per-plan `### Plan <id> Summary:` line, and an Accomplishments bullet in the PR body; full suite green at 64 checks
key-decisions:
  - "Plan text applied verbatim throughout (exact heredoc for pr-format.md; exact awk, header, and body blocks for merge-back.sh); the only adaptation is the grep end-of-options fix recorded under deviations"
  - "GitHub mirror progress reported after each task commit ([08-03] T1–T3 ✓ on issue #99), invoked via the installed-skill path from the main checkout (the worktree holds the suite at root and has no untracked .planning — the form 08-02 established); no mirror failures"
deviations:
  - "Task 3 edit (2): the plan's third assertion grep — pattern '- fake-09-07.txt lands on the agent branch' begins with '- ', so GNU grep parses it as an option and errors ('invalid option -- ' ''), failing the assertion on any body; fixed with the standard end-of-options marker (grep -qF -- '…') in scripts/auto-selftest.sh — the minimum change, same fixed-string substring, assertion semantics unchanged"
---

# Plan 08-03 Summary: merge-back dumps takeaways; PR-body instructions file

The mechanical half of the mattpocock PR-body work is landed: `review/pr-format.md` carries the Summary / Evidence / Merge Danger instructions (credit chain intact, nothing vendored), merge-back composes the phase's single landing PR's initial body as a mechanical SUMMARY-derived takeaways dump, and case 16 proves the extraction end-to-end — 64 checks, green.

## Accomplishments

- `review/pr-format.md` created exactly per spec: the three-section Summary / Evidence / Merge Danger shape (smallest-view Summary, paired Before/After Evidence with S/A-tier guidance, two-line Merge Danger with Door + Blast radius), composition notes for review's ship step (build from SUMMARYs + VERIFICATION.md + the takeaways draft, PRESERVE the `Closes #N` lines), and the credit chain — adapted from Matt Pocock's engineering `pr` skill (github.com/mattpocock/skills), itself adapted from HumanLayer's `show-me` skill (github.com/humanlayer/skills). No `pr/` skill directory exists anywhere (decision 3).
- `merge-back.sh`: header now declares phase-end semantics (run ONCE at phase end, no mid-loop merges — todo 14 continuity); the new `takeaways()` function sits after `checkout_of()` and, per SUMMARY file in the phase dir, extracts the `# Plan NN-YY Summary: <title>` line (re-emitted as `### …`), the one-liner after it, and every Accomplishments line (prefixed `- `); the `disposition = pr` body now opens with the single-landing-PR line and carries `## Takeaways (from the phase's SUMMARYs)` plus the dump, referencing `.agents/skills/shippEdd/review/pr-format.md` (the installed path a PR reader can follow); the mirror `Closes #N` block still appends after the takeaways; the success receipt names review's final-body composition at ship.
- `auto-selftest.sh`: the fake executor's SUMMARY heredoc takes the real template shape (`# Plan $id Summary: synthetic executor work` + one-liner + `## Accomplishments` bullet), so `takeaways()` extraction is exercised on real shape; case 16 gains the body assertions — Takeaways heading, `### Plan 09-07 Summary: synthetic executor work`, and the `- fake-09-07.txt lands on the agent branch` bullet — as its own ok/bad check before the worktree cleanup.
- Full gate re-run end-to-end: `SELFTEST PASSED (64 checks)` over 20 cases, each task's verify marker printed (`PR-FORMAT-OK`, `MERGEBACK-TAKEAWAYS-OK`, `SELFTEST-TAKEAWAYS-GREEN`).

## Task commits

1. **create review/pr-format.md — the Summary / Evidence / Merge Danger instructions** — `4a38e2c` feat(08-03): review/pr-format.md — Summary / Evidence / Merge Danger PR body instructions (todo 17, decisions 3 + 10)
2. **merge-back.sh composes the takeaways body for the phase's single PR** — `7c35b61` feat(08-03): merge-back composes the PR's initial body as a mechanical SUMMARY takeaways dump (todo 17, decision 10)
3. **auto-selftest — synthetic SUMMARYs take the template shape; case 16 asserts the takeaways body** — `609f04d` feat(08-03): auto-selftest synthetic SUMMARYs take template shape; case 16 asserts the takeaways PR body (todo 17, decision 10)

## Files created/modified

- `review/pr-format.md` — created: the PR body format instructions (three sections + composition notes + credit chain) that review's ship step consumes in 08-04
- `implement/scripts/merge-back.sh` — phase-end header comment, `takeaways()` extraction function after `checkout_of()`, single-landing-PR body with `## Takeaways (from the phase's SUMMARYs)` and the pr-format.md reference, updated success receipt
- `scripts/auto-selftest.sh` — fake-executor SUMMARY heredoc in real template shape; case 16 takeaways assertions (with the `--` grep fix) before the cleanup lines

## Decisions & deviations

One deviation, recorded in the frontmatter: the plan's case-16 assertion grep for `- fake-09-07.txt lands on the agent branch` begins with `- `, which GNU grep parses as an option (`invalid option -- ' '`) — the assertion failed on the very body it was asserting about, with the takeaways demonstrably present (the failure's embedded body showed the heading, the per-plan lines, and the bullets). Fixed with the standard end-of-options marker (`grep -qF -- '…'`), the minimum change that unblocks; the fixed string, the substring semantics, and the ok/bad wiring are unchanged. Everything else landed verbatim. Observation for 08-04 (no action, per the plan boundary): `takeaways()`'s awk prefixes `- ` to every non-empty Accomplishments line, so already-bulleted lines render as `- - fake-…` in the dumped body — the plan's assertion matches by substring and passes, and review's compose step rewrites this draft anyway, but the double-dash rendering is a known artifact of the mechanical dump. Mirror progress ran clean: T1–T3 all flipped on issue #99, no never-block receipts.

## Next phase readiness

Ready for 08-04 (review's final-body composition): `review/SKILL.md`'s ship step can consume `pr-format.md` to compose the single landing PR's final body by editing the takeaways draft merge-back now leaves (with the `Closes #N` lines preserved), plus the todo graduation sweep. No blocking state: worktree clean, 3 atomic `feat(08-03)` commits on `agent/08-suite-polish-sweep/master`, selftest green at 20 cases / 64 checks, and the judgment half of decision 10 is the only open half.
