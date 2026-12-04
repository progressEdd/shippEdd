---
status: complete
duration: 12min
key-files:
  created: []  # none — this plan edits existing scripts/docs only
  modified:
    - implement/scripts/dispatch-plan.sh
    - implement/SKILL.md
    - implement/README.md
    - scripts/auto-selftest.sh
requirements-completed:
  - todo 14 (machinery half) — dispatch-plan.sh mechanically refuses a mixed-target phase: visible REFUSED line, exit 1, before the attempt ledger and before any worktree/branch is forked
  - implement-side rework of the phase flow (decision 9) — one agent worktree, one phase-end merge on the landing branch (single PR disposition pr / local auto-merge); consumer merge-point case and the vendored-refresh pattern removed from the phase loop
  - selftest lockstep (decision 9) — 09-demo fixtures single-target (all prod), the trunk DRIFT drill relocated to phase 12-drift, case 20 proves the mixed-target refusal
key-decisions:
  - "Plan text applied verbatim; the guard's new variables stay within the plan's named set (phase_target, pf, t)"
  - "GitHub mirror progress reported after each task commit ([08-02] T1–T3 ✓ on issue #98); no mirror failures after resolving the invocation path (see deviations)"
deviations:
  - "Task 2 edit (1): the plan quoted the frontmatter old-string with the intro paragraph's prefix ('each a detached executor inside') while the file's frontmatter reads 'one executor at a time in' — anchored on the file's actual span and landed the plan's new string verbatim (implement/SKILL.md frontmatter description)"
  - "Mirror invocation: '.agents/skills/shippEdd/scripts/gh-mirror.sh .planning …' resolves only from the main checkout (the worktree holds the suite at root and no untracked .planning); first attempt from the worktree printed 'No such file or directory', re-run from the main checkout reported all three task flips cleanly"
---

# Plan 08-02 Summary: implement runs the phase on one branch; mixed-target refused

The one-landing-branch law is now mechanical on the implement side: dispatch-plan refuses a mixed-target phase visibly (burning no attempt, forking no worktree), the implement skill merges once at phase end on the single landing branch, and the selftest proves both — 20 cases, 63 checks, green.

## Accomplishments

- `dispatch-plan.sh` gains the mixed-target guard between the plan-existence check and the target-branch check: it scans every `[0-9]*-PLAN.md` of the phase dir (a plan without `target:` frontmatter counts as `master`), and on disagreement prints `REFUSED: phase <slug> is mixed-target — …` and exits 1 — before `mkdir` of any run/target dir, before the worktree fork, before the attempt ledger append. Verified functionally in a scratch repo (rc=1, REFUSED, no run state) and mechanically by selftest case 20.
- `implement/SKILL.md` loses the consumer merge-point case entirely: frontmatter, intro, ground rules 2/3/4, step 1's Landed oracle, step 2 (now "PLAN ORDER AND THE SINGLE MERGE" — the one-landing-branch law, the visible mixed-target stop, the single phase-end merge, the retired vendored-refresh pattern), step 3 (the "Merge point due?" item deleted, remaining items renumbered 1/2/3), step 4's last-plan bullet (single merge-back), and step 6's body status + handoff line all speak one worktree, one branch, one merge.
- `implement/README.md` matches: "What it does" describes the single agent worktree and the once-at-phase-end merge, "Who merges, and when?" the single merge, "Why sequential now?" the one-branch-one-merge shape, "It's working if" the one merge per phase on the landing branch's log.
- `scripts/auto-selftest.sh`: the 09-demo fixture loop is all-prod (09-05's plan file stays but is never dispatched), the new 12-drift phase carries the trunk-targeted DRIFT drill (case 6 now dispatches 12-01 directly and proves halt → recover → merge within the 2-retry/3-attempt budget), case 20 asserts the mixed-target REFUSED line with nonzero exit and no run dir, and the header documents the phase-08 additions.
- Full gate re-run end-to-end: `SELFTEST PASSED (63 checks)` over 20 cases, with each task's verify marker printed (`MIXED-GUARD-OK`, `IMPLEMENT-SINGLE-MERGE-OK`, `SELFTEST-SINGLE-BRANCH-GREEN`).

## Task commits

1. **dispatch-plan.sh refuses a mixed-target phase** — `73efee0` feat(08-02): dispatch-plan refuses mixed-target phases visibly — no attempt burned, no worktree forked (todo 14)
2. **implement SKILL.md + README.md — one merge, at phase end** — `90f8ada` feat(08-02): implement SKILL/README — one agent worktree, one phase-end merge, consumer merge-point case removed (todo 14)
3. **auto-selftest — single-target fixtures, relocated DRIFT drill, case 20 mixed-target refusal** — `5758f57` feat(08-02): selftest — 09-demo single-target, DRIFT drill on 12-drift, case 20 mixed-target refusal (todo 14)

## Files created/modified

- `implement/scripts/dispatch-plan.sh` — mixed-target guard (header comment + the phase_target scan between plan-existence and branch-existence checks)
- `implement/SKILL.md` — single-landing-branch rework across frontmatter, intro, ground rules, steps 1–4, and step 6's status/handoff
- `implement/README.md` — four prose edits carrying the one-merge-at-phase-end flow and the retired vendored-refresh pattern
- `scripts/auto-selftest.sh` — all-prod 09-demo fixtures, 12-drift fixture phase, case 6 relocation to 12-drift, case 20 mixed-target refusal, phase-08 header block

## Decisions & deviations

Two deviations, both recorded in the frontmatter: (1) the plan's task 2 edit (1) misquoted the SKILL.md frontmatter's old string (it carried the intro paragraph's prefix "each a detached executor inside" where the frontmatter reads "one executor at a time in") — the replacement was anchored on the file's actual span and the plan's new string landed verbatim; the verify and acceptance greps all pass either way. (2) The gh-mirror invocation path is the installed-skill form and resolves only from the main checkout (the agent worktree has the suite at root and no untracked `.planning`); the first worktree-rooted attempt failed with "No such file or directory" (never-block), the re-run from the main checkout reported T1–T3 cleanly. Cosmetic observations, no action per the plan boundary: ground rule 1 still says "per-target worktree" and the H1 still says "merge per target" — neither is the flagged "per-target agent worktree" phrasing and no plan edit covers them.

## Next phase readiness

Ready for 08-03 (PR-body work: merge-back takeaways, pr-format.md) and 08-04 (review's ship side, including the ship sweep that graduates the `**Todos:**` linkage 08-01 seeded). No blocking state: worktree clean, 3 atomic commits on `agent/08-suite-polish-sweep/master`, selftest green at 20 cases / 63 checks, cases 21–23 expected from later plans in this chain.
