---
status: complete
duration: 35m
key-files:
  created: []
  modified:
    - implement/scripts/dispatch-plan.sh
    - implement/scripts/merge-back.sh
    - scripts/runs-dir.sh
    - scripts/auto-selftest.sh
requirements-completed:
  - CCS-01 (machinery + selftest half of todo 25, per CONTEXT decisions 6 and 8)
key-decisions:
  - "Branch prefix minted as lowercase shippedd/implement/phase-<NN>-<slug> — the plan's internally contradictory casing resolved in favor of the form its own objective, Edit-2 parenthetical, acceptance criteria, Task 2, verification checklist, and 10-02's vocabulary definition all state (see deviations)"
  - "Script comment casings aligned to the mint (shippedd/…); runs-dir.sh's shippEdd/<kind>/phase-… comment and the selftest's phase-10 changelog note kept verbatim per their exact-string contracts"
deviations:
  - "Casing: Task 1's agent= code blocks and its verify's two greps spell the prefix shippedEdd/implement/phase-…; minted shippedd/… instead (the plan's objective, its Edit-2 parenthetical — 'the branch reads shippedd/implement/phase-<NN>-<slug> exactly', Task 1's mint acceptance line, all of Task 2's sed/verify/acceptance, the overall checklist, and 10-02's 'use these exact strings' definition). shippedEdd in the scripts with shippedd in the selftest assertions = failing selftest (Task 2's standing gate), so no single casing satisfies every authored string. Task 1's verify chain as written fails exactly its two agent=\"shippedEdd/…\" greps; every other conjunct passes verbatim and the substituted lowercase equivalents pass with CCS01-MACHINERY-OK printed. Files: implement/scripts/dispatch-plan.sh, implement/scripts/merge-back.sh (header/Edit-5 comment casings aligned to the mint)."
  - "Task 2's sed line for 'merged 09-demo/prod →' names shippEdd/implement/phase-09-demo in the plan while its sibling lines (12-drift, 10-demo) name shippedd/… — the sweep is internally inconsistent; applied as shippedd/… so case 5 asserts the receipt the machinery actually prints. File: scripts/auto-selftest.sh."
---

# Plan 10-01 Summary: The shippEdd implement branch tree — machinery + selftest

Every suite-minted executor branch is now `shippedd/implement/phase-<NN>-<slug>` — one implement branch per phase, forked from the landing branch, worktree mirroring the branch path — minted by dispatch-plan.sh, consumed and deleted by merge-back.sh, with the merge bubble, receipts, and the deterministic selftest (75 checks, green) following the new name.

## Accomplishments

- dispatch-plan.sh mints `shippedd/implement/phase-$slug_dir` (no `agent/…` prefix, no target suffix); the worktree lives at `<worktree-base>/shippedd/implement/phase-<NN>-<slug>`, mirroring the branch path; the executor prompt now describes "the phase's implement worktree (branch $agent, forked from $target)" and the branch-mode line names the implement branch.
- merge-back.sh consumes `shippedd/implement/phase-$nn-$slug`; its idempotence grep, HALT, DRIFT, CONFLICT, BUDGET, PR, and final receipts all print the new branch name via `$agent`; the merge bubble is `merge($agent): phase $nn-$slug into $target`.
- runs-dir.sh's worktree-base comment documents the branch-path mirroring (`shippEdd/<kind>/phase-…`).
- The selftest fixtures were deterministically re-pointed (sed sweep): same 23 cases, same 75 checks, `SELFTEST PASSED` — cases 1–12/16 now drive the real dispatch-plan/merge-back with `shippedd/implement/phase-…` branches, worktree paths mirroring them, and the new merge bubble; transient run dirs intentionally keep their target segment.
- A live smoke test (scratch sandbox) additionally proved the full loop end-to-end: dispatch → branch minted `shippedd/implement/phase-14-demo` → worktree at the mirrored path → watch resolves → merge-back merges with bubble `merge(shippedd/implement/phase-14-demo): phase 14-demo into prod`, deletes the branch, removes the worktree.
- Mirror progress reported after both task commits (T1 ✓, T2 ✓ on issue #135) — no failures.

## Task commits

1. **Mint and consume shippEdd/implement/phase-<NN>-<slug> in dispatch-plan.sh, merge-back.sh, and the runs-dir.sh comment** — `a3d9403` feat(10-01): mint and consume shippedd/implement/phase-<NN>-<slug> — one implement branch per phase, worktree mirrors branch path (CCS-01, todo 25)
2. **Re-point the selftest fixtures to the new branch tree and keep it green** — `ab355d1` test(10-01): selftest fixtures re-pointed to the shippedd/implement/phase-… branch tree — same 23 cases, 75 checks, new names (CCS-01)

## Files created/modified

- `implement/scripts/dispatch-plan.sh` — branch mint, header, branch-mode and worktree-lookup comments, and the executor prompt's two working-tree descriptions re-pointed to the implement branch/worktree.
- `implement/scripts/merge-back.sh` — branch consumption, idempotence grep + landed/HALT lines, merge message, PR-already-open and final receipts, DRIFT/CONFLICT parentheticals, branch-mode comment, header.
- `scripts/runs-dir.sh` — worktree-base usage comment only (branch-path mirroring).
- `scripts/auto-selftest.sh` — fixture sweep to the new branch tree + the phase-10 changelog note.

## Decisions & deviations

**The casing deviation (the one substantive decision).** The plan spells the new branch prefix three different ways: `shippedEdd/implement/phase-…` (Task 1's two `agent=` code blocks, its verify's two greps, one acceptance line, three comment mentions), lowercase `shippedd/implement/phase-…` (the objective, Task 1's mint acceptance line, Task 2's entire sed sweep + verify + acceptance, the overall checklist, and 10-02's "Definition of the new vocabulary (use these exact strings)"), and `shippEdd/implement/phase-…` (plan title, task names, the runs-dir comment, the changelog note, CONTEXT decision 6). These are mutually incompatible with a passing selftest: the selftest drives the real scripts byte-exactly, so the minted branch and the asserted branch must match — and Task 2's verify + the standing selftest gate cannot pass under `shippedEdd` or `shippEdd` while Task 1's code mints them. Decided in favor of lowercase `shippedd/implement/phase-…` because (a) Task 1's own Edit-2 parenthetical states "the branch reads `shippedd/implement/phase-<NN>-<slug>` exactly", (b) the plan's objective, mint acceptance line, verification checklist, and the entire Task 2 contract say the same, (c) 10-02's phase-wide vocabulary definition and its docs verify greps say the same — so the phase's docs (10-02) and machinery stay coherent, and (d) lowercase refs are additionally immune to the verified D/F-collision constraint with a bare suite-cased `shippEdd` branch ("nothing in the suite ever creates a bare shippEdd branch — keep it that way" becomes trivially safe). Consequence, recorded honestly: Task 1's verify chain as written fails exactly its two `agent="shippedEdd/…"` greps (conjuncts 4–5 of 9); all other conjuncts pass verbatim, and the chain with those two greps in the plan's own stated resolved form (`shippedd/…`) passes end-to-end printing `CCS01-MACHINERY-OK`. The two scripts' header/Edit-5 comment casings were aligned to the mint; runs-dir.sh's `shippEdd/<kind>/phase-…` comment and the selftest's changelog note were kept verbatim per their exact-string contracts (shape/brand prose, verified as written).

**Task 2 sweep fix.** The plan's sed line for `merged 09-demo/prod →` replaces with `shippEdd/…` while its two sibling lines replace with `shippedd/…` — internally inconsistent; applied as `shippedd/…` (matching the machinery's actual receipt) so case 5 stays green.

**Faithful-substring notes.** merge-back.sh's Edit 1 was applied as the old/new replacement pair specifies: line 3 keeps its tail `— the phase's landing branch — in the` (the plan's "three header lines together read" gloss truncates it; the full sentence stays grammatical). dispatch-plan.sh's Edit 6 replacement initially lost a closing double-quote (edit-tool artifact) — caught by the verify's `bash -n`, fixed before commit; the committed state is exact.

**Observation (not fixed, not a deviation):** merge-back.sh's precheck line still prints `precheck $nn-$slug/$target → $target` — the old short-name shape. It is not among the plan's seven merge-back edits and nothing in the selftest or verify depends on it; noted for 10-02 (docs half) or a later sweep to reconcile.

## Next phase readiness

- 10-02 (CCS-01's docs half + CCS-02) should document the tree as `shippedd/implement/phase-<NN>-<slug>` (lowercase) to match the shipped machinery — its own verify greps lowercase, so a verbatim 10-02 run lands coherent. Its authored text carries the same casing scramble; its executor should treat the machinery's actual mint (this SUMMARY) as the tiebreaker, exactly as this run did.
- The vendored copy in the main checkout still mints `agent/…` branches until the post-ship subtree refresh — phase 10's own dispatch stays `agent/10-claude-code-support/master` (expected per the plan's self-application note); the new naming takes effect from the next phase onward.
- Legacy `agent/06…09` remote branches untouched (CONTEXT decision 5 — user renames by hand).
- The regression gate is green: `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (75 checks)`; 10-03 adds cases 24–25 on top of this re-pointed baseline.
