# Conventions

**Mapped:** 2026-12-06

## Naming

- **Files and directories: kebab-case everywhere** — `gh-mirror.sh`, `watch-run.sh`, `00-dev-log/`, `09-suite-gap-fixes/`.
- **Numbered artifacts use a fixed two-digit vocabulary** — phase folders `<NN>-<slug>/`; within them `NN-CONTEXT.md`, `NN-RESEARCH.md`, `NN-YY-PLAN.md` / `NN-YY-SUMMARY.md` (YY = plan ordinal 01, 02…), fix plans `NN-FX1-PLAN.md`, `VERIFICATION.md`; todos are `todos/{pending,done}/NN-slug.md`.
- **Bash:** snake_case functions (`runs_cfg`, `disp_path`), UPPER_SNAKE constants (`DDG_FAILURE_THRESHOLD`, `SHIPPEDD_EXECUTOR_CMD`), one script = one job.
- **TypeScript:** camelCase functions/vars, PascalCase types (`SearchResult`, `CacheEntry`), one `export default function (pi: ExtensionAPI)` per extension entry.
- **Requirement IDs are load-bearing in comments:** scripts and cases cite the requirement, decision, todo, or deviation a behavior implements — `DISP-01`, `AUTO-07`, `MIR-02`, `EXEC-01`, `todo 16`, `decision 18`, `08-06 deviation`. When changing behavior under an ID, keep the citation current.

## Patterns

- **Bash skeleton:** `#!/usr/bin/env bash` → header comment (what, requirement IDs, usage line) → `set -euo pipefail`. The no-`-e` variant `set -uo pipefail` is deliberate where a never-fail law applies: `gh-mirror.sh` ("never-block"), `readout.sh` ("never fails"), `watch-run.sh`, and `auto-selftest.sh` (counts failures instead of aborting).
- **Config via the two resolvers only:** every consumer resolves state and runs placement through `scripts/state-dir.sh` and `scripts/runs-dir.sh`; **absent key = documented default, never a guess** (e.g. disposition `pr`, archive cadence 5, harness `pi`). Where guessing is banned the resolver refuses loudly (`runs-dir.sh harness` on corrupt config.json).
- **Run-state contract:** markers `<id>.running` (first line = PID) are written by `dispatch.sh` and flipped **by the run itself** to `.done` / `.failed` (failure appends a one-line reason). Markers are advisory; artifacts are truth; a `.running` with a dead PID means aborted. Nothing per-run ever lands under the state dir.
- **Loud refusals name the fix:** a missing experimental harness prints the exact hand-run command; a mixed-target phase names the offending plan; a budget exhaustion says "hand the failure dossier to the human".
- **Path display law:** receipts print repo-relative first, then `~/` for home paths, then absolute (see `disp_path` in `dispatch.sh`; `runs-dir.sh display`).
- **jq-free text processing:** grep/sed/awk only, everywhere.
- **TypeScript:** engines split from registration (`ddg.ts`/`glm.ts` vs `index.ts`), shared cache/types in `types.ts`; `execute` throws on empty input; TUI rendering via pi-tui `Text`/`Markdown`; module-level mutable state (caches, session ids) with plain explanatory comments.
- **Markdown artifacts:** YAML frontmatter on skills and personas (`name`, `description`, `tools`, `disable-model-invocation`); date stamps in headers (`**Mapped:**`, `**Researched:**`); absolute file paths in backticks in all agent-written artifacts.

**State:** git is the only durable store — workflow state lives in the tracked `.planning/`, everything per-run is transient markers and logs under the runs home, attempt counters live only under `$TMPDIR`.

## Git

- **Branches:** `master` (the suite's product branch), `progressEdd` (the dogfooding trunk, checked out at the repo root), plus per-phase agent branches named `agent/<NN>-<slug>/<target-branch>` created inside the worktree loop.
- **Worktrees under `02-worktrees/`** (per root `AGENTS.md` and `02-worktrees/README.md`); contents gitignored, only the README tracked.
- **Subtree sync commits appear as pairs** on `progressEdd`: `Squashed '.agents/skills/shippEdd/' changes from <a>..<b>` followed by `Merge commit '<hash>' into progressEdd` — the embedded copy at `.agents/skills/shippEdd/` is synced from `master`, never edited directly on the trunk.
- **Commit messages: conventional-commit prefixes, lowercase subjects, em-dash elaborations** — `docs(readme): …`, `chore(<NN-slug>): <NN-YY> executed — summary recorded`, `fix: …`. Executors commit each task atomically with a conventional message carrying the plan id.
- **PRs: one per phase**, opened by `merge-back.sh`; review's ship step rewrites the body from `.agents/skills/shippEdd/review/pr-format.md` (Summary / Evidence / Merge Danger); the user's merge is the final gate — review never merges.

## Where to add new code

- **Name it kebab-case**; if it belongs to a phase's record, use the numbered vocabulary above — no other numbering scheme exists.
- **Bash:** the skeleton trio (shebang + citing header + `set` line), a usage line in the header, resolution through `state-dir.sh`/`runs-dir.sh`, markers per the run-state contract.
- **Where behavior implements an audited requirement (REQ-/DISP-/AUTO-/MIR-/EXEC-):** cite the ID in the comment and extend the matching selftest case (see `.planning/codebase/testing.md`).
- **Docs:** mirror the existing README pattern — a skill gets `SKILL.md` + `README.md` with the same frontmatter keys as its siblings.
