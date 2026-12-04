# Phase 08-suite-polish-sweep Verification

**Verified:** 2026-12-03 — fresh-context verifier run 08-verify

**Verification basis:** the phase's landed tree is `agent/08-suite-polish-sweep/master` @ `626bc96` — the head of the phase's single PR #105 (`gh pr view 105` → base `master`, state `OPEN`, head SHA `626bc967…` == the branch tip). The work is not in the main checkout: per CONTEXT decision 11 the vendored `.agents/skills/shippEdd/` copy stays stale through this ship, and per decision 12 the PR stays open until the user merges. Every verify command below was run verbatim from its plan's `<verify>` block with cwd = a detached worktree of that landed tree (created inside this run's state dir and removed after verification); file:line citations are root-relative in that tree.

## Verdict

PASSED — ready to ship

## Requirement coverage

No REQ-IDs are mapped to this phase — `.planning/REQUIREMENTS.md` has no phase-08 rows, and ROADMAP's phase 08 entry records "Requirements: none recorded — promoted from todos". The goal surface is the roadmap's nine success criteria; each traces to implementation evidence:

| Roadmap criterion | Status | Evidence |
|-------------------|--------|----------|
| 1 — one branch, one PR, no mid-loop merges, subtree pull out of the loop, mixed-target refused visibly | ✅ covered | `bootstrap/templates/NN-0N-PLAN.md:4` (target = the phase's ONE landing branch), `bootstrap/personas/planner.md:64`, `define/SKILL.md:76`, `implement/SKILL.md:72` (single phase-end merge, vendored-refresh retired), `implement/scripts/dispatch-plan.sh:60-68` (REFUSED guard, before the attempt ledger at :84 and before the branch check at :73); the live run: all 23 task commits on one branch, PR #105 open, no per-plan merges (`git log --all --merges --grep "merge(08"` → empty); vendored copy untouched by phase 08 (`grep -c takeaways .agents/skills/shippEdd/implement/scripts/merge-back.sh` → 0) |
| 2 — wizard batches themed blocks ≤5 with running count + skip escape with applied summary | ✅ covered | `bootstrap/SKILL.md:16` (ground rule 2: `Block <k> of <K> — questions <a>–<b> of <N>`), `:56` (skip option), `:62` (`Setup applied (wizard skipped …)` pointing at the README) |
| 3 — home paths render `~/…` in all authored/displayed text | ✅ covered | `scripts/dispatch.sh:48`, `scripts/watch-run.sh:50`, `implement/scripts/dispatch-plan.sh:254`, `implement/scripts/merge-back.sh:27` (the `disp` collapse); authored sweep `grep -rn -- '/home/' bootstrap/ define/ implement/ review/ scripts/ todo/ wayfind/ README.md` → no matches (run in the 08-08 T2 verify) |
| 4 — mattpocock PR body via `review/`-local instructions; merge-back takeaways; review edits the PR; no `pr` skill | ✅ covered | `review/pr-format.md:1` (three sections, credit chain, Closes-preservation), `implement/scripts/merge-back.sh:38` + `:153-155` (`takeaways()`, `## Takeaways (from the phase's SUMMARYs)`), `review/SKILL.md:238` (item 7: `gh pr edit`, never create/merge); `find . -type d -name pr` in the landed tree → no matches |
| 5 — `workflow.ui_safety_gate` retires; research stays ON | ✅ covered | `bootstrap/templates/config.json` is exactly `{"workflow": {"research": true, "ui_phase": false}}` (read), `bootstrap/SKILL.md:201` (never `ui_safety_gate`), `:358` (rerun `retired`-note repair), `bootstrap/README.md:63` (Retired-key paragraph) |
| 6 — one-breath per-toggle preamble on combo and customize paths | ✅ covered | `bootstrap/SKILL.md:175` (preamble above the ❓ block, both toggles explained) + the customize path's per-toggle preambles (BOOTSTRAP-TOGGLES-OK) |
| 7 — `--status` universal live readout (task, tool log, footer) for every harness | ✅ covered | `scripts/readout.sh` (engine; `:73` `tool_execution_start`, `:105` last-10 collapse) + `scripts/dispatch.sh:68` (per-marker call, guarded); selftest case 22 ok lines (task line, tool log, `1 turn ↑273k ↓12k R9.5M $0.1200 ctx:264k zai/glm-5.3` footer) |
| 8 — harness-headless dispatch per config key; contract unchanged; env hook stays | ✅ covered | `scripts/runs-dir.sh:46` + `:105` (harness query, absent = pi), `scripts/dispatch.sh:109-114` (mapping: pi `--mode json -p`, claude/codex/omp), `:125` (missing-binary loud receipt), `:33` + `:97-104` (env hook stays and wins); selftest case 21 ok lines |
| 9 — todos stay pending through the phase; CONTEXT carries the linkage; review's ship moves them | ✅ covered | `todo/SKILL.md:115` (seed linkage) + `:116` (leave in pending) + `:123` (receipt), `review/SKILL.md:180` (item 4 graduation sweep), `08-CONTEXT.md:7` (`**Todos:** 14–21`), and `ls .planning/todos/pending/` → todos 14–21 present, awaiting this review's ship (the inaugural run) |

## Decision coverage

| Decision (CONTEXT #) | Honored? | Evidence |
|----------------------|----------|----------|
| 1: all 8 banked todos (14–21) promoted | ✅ | `08-CONTEXT.md:7` (`**Todos:** 14–21`); ROADMAP phase-08 `Plans:` list shows 08-01…08-08 all `[x]`; todos 14–21 in `.planning/todos/pending/` |
| 2: `~` shorthand in all prompts, never spelled-out home paths | ✅ | `scripts/dispatch.sh:48` (`printf '~%s'`); authored-text sweep `grep -rn -- '/home/' …` → no matches (08-08 T2 verify) |
| 3: no `pr` skill, nothing vendored; instructions land on existing PR surfaces | ✅ | `review/pr-format.md` is a plain instructions file in `review/`; `find . -type d -name pr` → no matches; `merge-back.sh:153` references it on the PR-submission surface |
| 4: research stays ON; gate half superseded by #16 | ✅ | `bootstrap/templates/config.json` (`"research": true`, no gate key); `bootstrap/SKILL.md:175` combo reads `research ON · UI phase OFF` |
| 5: toggles question carries what+why per toggle, combo and customize paths | ✅ | `bootstrap/SKILL.md:175` (one-breath preamble above the canonical block); customize path preambles proven by BOOTSTRAP-TOGGLES-OK |
| 6: readout covers dispatched runs, mirrors the subagent display (task, tool log, footer) | ✅ | `scripts/readout.sh:5-9` (exactly those three parts); `scripts/dispatch.sh:68` renders it under every `--status` marker |
| 7: harness key first-class in config; `SHIPPEDD_EXECUTOR_CMD` stays | ✅ | `bootstrap/SKILL.md:158` (write `"harness"` for named non-pi); `scripts/runs-dir.sh:46`; `scripts/dispatch.sh:33` (env hook stays) and `:97-104` (env branch precedes harness resolution — env wins) |
| 8: one universal readout in the pi display shape for every harness | ✅ | `scripts/readout.sh:7-10` (pi JSONL → tool log + footer; text-mode → universal floor); wired per-marker at `dispatch.sh:68` |
| 9: single-target phases — one landing branch, one PR at phase end, vendored refresh out of the loop | ✅ | `planner.md:64`, `NN-0N-PLAN.md:4`, `define/SKILL.md:76`, `implement/SKILL.md:72`, `dispatch-plan.sh:60-68`; live run: 23 commits on `agent/08-suite-polish-sweep/master`, single PR #105 open, head == branch tip |
| 10: merge-back dumps takeaways as the PR's initial body; review composes the final body by editing it | ✅ | `merge-back.sh:38` (`takeaways()`), `:153-155` (body with `## Takeaways …` + pr-format reference); selftest case 16 ok ("PR body carries the mechanical takeaways dump"); `review/SKILL.md:238` composes the final body. Runtime note: PR #105's initial body is the pre-08 format because it was opened by the vendored merge-back that is stale per decision 11 — the landed code composes takeaways (case 16 green) and review's ship step builds the final body from the SUMMARYs/VERIFICATION.md, so no step of this phase's flow depends on the old body |
| 11: subtree pull deferred, manual, zero machinery; vendored copy stays stale | ✅ | No phase-08 changes in the vendored copy: `grep -c takeaways .agents/skills/shippEdd/implement/scripts/merge-back.sh` → 0, `grep -c readout .agents/skills/shippEdd/scripts/dispatch.sh` → 0; no pull script/job anywhere in the landed tree's `scripts/` |
| 12: ship completes with the PR open; the user's merge is the final gate | ✅ | `review/SKILL.md:238` ("never merging it … ship completes with the PR open"); live: `gh pr view 105` → state OPEN while review runs |
| 13: wizard batching — themed blocks ≤5, running count, skip escape with defaults + summary | ✅ | `bootstrap/SKILL.md:16`, `:56`, `:62` (summary points at `bootstrap/README.md` for self-serve changes) |
| 14: sweep scope — everything the suite authors or displays | ✅ | The four display scripts (`dispatch.sh:48`, `watch-run.sh:50`, `dispatch-plan.sh:254`, `merge-back.sh:27`), the docs (`README.md:32`, `bootstrap/README.md` runs.absolute_paths row), and the authored sweep clean across all suite dirs |
| 15: preamble placement — one breath above the question, both paths | ✅ | `bootstrap/SKILL.md:175` (combo); customize per-toggle preambles (BOOTSTRAP-TOGGLES-OK) |
| 16: gate retirement — silent ignore, rerun note, README documents, never re-add | ✅ | `bootstrap/SKILL.md:201`, `:358` (`retired` array, stale key left in place), `bootstrap/templates/config.json` (no key), `bootstrap/README.md:63` ("Never re-add the key") |
| 17: todo lifecycle — promote leaves pending; review's ship graduates; phase 08's own ship moves 14–21 | ✅ | `todo/SKILL.md:116` ("Leave the todos in pending"), `review/SKILL.md:180` (item 4); `ls .planning/todos/pending/` → 14–21 present pre-ship (the graduation is this review's next step, by design) |
| 18: claude/codex/omp experimental entries; pi verified live; graceful failure; README honest | ✅ | `dispatch.sh:109-114` (marked experimental), `:125` (hand-run receipt, exit 1, never silent pi fallback); `bootstrap/README.md:52` (harness row with honest statuses); selftest case 21 ok lines |

## Task verification

Every verify command was run verbatim from its plan's `<verify>` block (full text in each `08-<YY>-PLAN.md`) in the landed tree; the cell names the chain's shape and its printed marker. Plan-level selftest gates (08-01, 08-04, 08-05: "auto-selftest still ends SELFTEST PASSED") are covered by the full-suite run at the final tree state: `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (75 checks)`, 23 cases.

| Plan | Task | Verify command | Outcome |
|------|------|----------------|---------|
| 08-01 | Templates + planner persona carry the single-landing-branch law | 6 fixed-string greps over `NN-0N-PLAN.md` / `NN-CONTEXT.md` / `planner.md` → `echo TEMPLATE-LAW-OK` | ✅ printed `TEMPLATE-LAW-OK` |
| 08-01 | define scaffolds the landing branch | 4 fixed-string greps over `define/SKILL.md` → `DEFINE-SINGLE-TARGET-OK` | ✅ printed `DEFINE-SINGLE-TARGET-OK` |
| 08-01 | todo promote leaves todos pending | 7 fixed-string greps (incl. 2 negated) over `todo/SKILL.md` / `todo/README.md` → `TODO-LIFECYCLE-SEED-OK` | ✅ printed `TODO-LIFECYCLE-SEED-OK` |
| 08-02 | dispatch-plan refuses mixed-target phases | `bash -n` + 2 greps on `implement/scripts/dispatch-plan.sh` → `MIXED-GUARD-OK` | ✅ printed `MIXED-GUARD-OK` |
| 08-02 | implement SKILL/README — one merge at phase end | 8 greps (incl. 4 negated) over `implement/SKILL.md` / `implement/README.md` → `IMPLEMENT-SINGLE-MERGE-OK` | ✅ printed `IMPLEMENT-SINGLE-MERGE-OK` |
| 08-02 | selftest single-target fixtures + case 20 | `bash -n` + greps + full `bash scripts/auto-selftest.sh` → `SELFTEST-SINGLE-BRANCH-GREEN` | ✅ printed `SELFTEST-SINGLE-BRANCH-GREEN` (selftest `SELFTEST PASSED`, case 20 ok) |
| 08-03 | create review/pr-format.md | 6 greps + `! test -d review/pr` → `PR-FORMAT-OK` | ✅ printed `PR-FORMAT-OK` |
| 08-03 | merge-back composes the takeaways body | `bash -n` + 5 greps on `merge-back.sh` → `MERGEBACK-TAKEAWAYS-OK` | ✅ printed `MERGEBACK-TAKEAWAYS-OK` |
| 08-03 | selftest case 16 takeaways assertions | `bash -n` + greps + full selftest → `SELFTEST-TAKEAWAYS-GREEN` | ✅ printed `SELFTEST-TAKEAWAYS-GREEN` (ok: "PR body carries the mechanical takeaways dump") |
| 08-04 | review/SKILL.md ship rework | 8 greps (incl. 2 negated) on `review/SKILL.md` → `REVIEW-SHIP-REWORK-OK` | ✅ printed `REVIEW-SHIP-REWORK-OK` |
| 08-04 | review/README.md new ship flow | 5 greps (incl. 1 negated) on `review/README.md` → `REVIEW-README-SHIP-OK` | ✅ printed `REVIEW-README-SHIP-OK` |
| 08-05 | themed blocks + skip escape | 5 greps (incl. 1 negated) on `bootstrap/SKILL.md` → `BOOTSTRAP-BLOCKS-OK` | ✅ printed `BOOTSTRAP-BLOCKS-OK` |
| 08-05 | toggles preamble + gate retired | 7 greps (incl. 2 negated) on `bootstrap/SKILL.md` → `BOOTSTRAP-TOGGLES-OK` | ✅ printed `BOOTSTRAP-TOGGLES-OK` |
| 08-05 | harness key + retirement sync | 8 greps (incl. 2 negated) over SKILL/templates/README → `BOOTSTRAP-CONFIG-SYNC-OK` | ✅ printed `BOOTSTRAP-CONFIG-SYNC-OK` |
| 08-06 | runs-dir.sh harness query | `bash -n` + `[ "$(bash scripts/runs-dir.sh harness)" = pi ]` + greps → `RUNSDIR-HARNESS-OK` | ✅ printed `RUNSDIR-HARNESS-OK` (query output `pi`) |
| 08-06 | dispatch.sh harness resolution | `bash -n` + 7 greps (incl. 1 negated: no `nohup pi --print`) → `DISPATCH-HARNESS-OK` | ✅ printed `DISPATCH-HARNESS-OK` |
| 08-06 | README harness row + case 21 | greps + full selftest → `SELFTEST-HARNESS-GREEN` | ✅ printed `SELFTEST-HARNESS-GREEN` (ok: JSON-mode spawn, missing-binary receipt) |
| 08-07 | readout.sh engine | `bash -n` + synthetic JSONL fixture + text-mode floor → `READOUT-ENGINE-OK` | ✅ printed `READOUT-ENGINE-OK` (task line, `grep /harness/ in scripts/dispatch.sh`, footer `1 turn ↑273k ↓12k R9.5M $0.1200 ctx:264k zai/glm-5.3`; floor renders task only) |
| 08-07 | --status renders readout; wayfind names it | `bash -n` + grep for the guarded readout call + wayfind greps → `STATUS-READOUT-WIRED-OK` | ✅ printed `STATUS-READOUT-WIRED-OK` |
| 08-07 | selftest case 22 + README one-liners | `bash -n` + greps over 3 READMEs + full selftest → `SELFTEST-READOUT-GREEN` | ✅ printed `SELFTEST-READOUT-GREEN` (ok: "--status renders the footer stats") |
| 08-08 | the ~/ collapse in four scripts | 4× `bash -n` + 6 greps → `TILDE-DISPLAY-LAW-OK` | ✅ printed `TILDE-DISPLAY-LAW-OK` |
| 08-08 | path law docs + sweep + case 23 | 2 greps + `! grep -rn -- '/home/' …` + full selftest → `SELFTEST-TILDE-GREEN` | ✅ printed `SELFTEST-TILDE-GREEN` (sweep clean; ok: "a runs home under $HOME renders ~/ in the dispatch receipt") |

**Commit cross-check (bookkeeping contract).** All 23 task commits recorded in the SUMMARYs exist on the phase's one branch (`git log agent/08-suite-polish-sweep/master`): per-plan counts `git log --grep "(08-YY):"` → 08-01: 3, 08-02: 3, 08-03: 3, 08-04: 2, 08-05: 3, 08-06: 4 (3 tasks + the recorded deviation fix `861ed52 fix(08-06)`), 08-07: 3, 08-08: 2 — exactly the SUMMARY task-commit lists. `git show --stat` on every commit: each commit's file set matches its task's `<files>` contract (23/23). No `merge(08-YY):` merge commits exist anywhere — the expected single-landing-PR shape: merge-back ran once at phase end, pushed the agent branch, and opened the phase's single PR #105 (state OPEN, head = branch tip `626bc96`); the user's merge lands it per decision 12. The docs-side chore commits (`chore(08-suite-polish-sweep): …` — one per plan plus the phase-executed commit `defb562`) sit on the planning branch `progressEdd` per the EXEC-05 contract.

## Gaps found

none

## Accepted gaps

none — no prior verification round exists; this report is the first.
