# Architecture

**Mapped:** 2026-12-06

## Shape

A single-repo **skill/document suite**, not an application — no services, no runtime process of its own. The shippable product is the `.agents/skills/shippEdd/` tree (markdown skill specs + bash automation), embedded into consumer repos via `git subtree`. This repo **dogfoods** the suite: its own development runs the same phase loop, with the workflow state living in the git-tracked `.planning/`. The only executable code beyond bash is one pi extension (`.pi/extensions/web-search/`) loaded by the pi harness.

## Key directories

- `.agents/skills/shippEdd/` — the product. Six skills, each a folder with `SKILL.md` (the orchestration prompt — behavior lives in prose) + `README.md`:
  - `scripts/` — suite-root **shared** infrastructure: `dispatch.sh` (the one dispatcher), `runs-dir.sh`/`state-dir.sh` (config resolvers), `watch-run.sh` (the one watcher engine), `readout.sh` (live run display), `gh-mirror.sh` (opt-in GitHub issues mirror), `auto-selftest.sh` (the self-test).
  - `bootstrap/` — onboarding wizard: `personas/` (researcher, planner, executor, verifier), `templates/` (every artifact template, incl. `templates/codebase/`), `scripts/wire-agents.sh`.
  - `define/`, `implement/`, `review/`, `todo/`, `wayfind/` — the loop skills; `implement/` alone carries scripts (`dispatch-plan.sh`, `watch-wave.sh`, `merge-back.sh`) that compose the shared core.
- `.pi/` — this repo's harness wiring: `agents/` (persona copies wired by `wire-agents.sh`; they drift from source until re-wiring — `.pi/agents/researcher.md` currently differs from `bootstrap/personas/researcher.md`), `extensions/web-search/` (TypeScript), `planning.json` (state dir + per-role model tiers).
- `.planning/` — dogfooded workflow state, tracked in git: `ROADMAP.md`, `REQUIREMENTS.md`, `STATE.md`, `RELEASES.md`, `config.json`, `codebase/` (this map), `todos/{pending,done}/`, `phases/<NN>-<slug>/` (full per-phase record).
- `00-dev-log/`, `00-supporting-files/`, `01-dev-onboarding/` (git submodule) — supporting docs; `02-worktrees/` — git worktrees, contents untracked (`master`, `agent/09-suite-gap-fixes/master`, `empty-master`).

## Data flow

One transaction traced: **`/skill:implement` executing one plan** — the loop's core:

1. **Entry:** the orchestrator session runs the skill at `.agents/skills/shippEdd/implement/SKILL.md`; step 0 resolves `<state>` via `bash .agents/skills/shippEdd/scripts/state-dir.sh` (→ `.planning`) and the runs home via `bash .agents/skills/shippEdd/scripts/runs-dir.sh home` (→ `${TMPDIR:-/tmp}/shippEdd`).
2. **Dispatch:** `bash .agents/skills/shippEdd/implement/scripts/dispatch-plan.sh <NN-YY> <plan> <target>` validates plan frontmatter (wave/target, one landing branch per phase), enforces the 3-attempt budget, refuses a live sibling executor in the same target worktree (PID-checked markers), composes the executor prompt (persona + plan + SUMMARY destination), and calls the shared dispatcher.
3. **Spawn:** `.agents/skills/shippEdd/scripts/dispatch.sh` runs `pi --mode json -p` detached (`nohup`) with the prompt on stdin; stdout → `<id>.log`, PID → `<id>.running` under the runs home.
4. **Execute:** the executor persona (fresh context) works in the per-target agent worktree forked from the target HEAD — edits files, commits each task with a conventional message carrying the plan id, writes `<state>/phases/<NN>-<slug>/<NN>-YY-SUMMARY.md` (frontmatter `status: complete` = executed), then flips its own marker `mv <id>.running <id>.done`.
5. **Watch:** `implement/scripts/watch-wave.sh` maps onto the shared engine `scripts/watch-run.sh`, which polls every 10s, resolves each run via the SUMMARY artifact oracle (markers are advisory liveness only), and exits 0/2/3/4 — the loop's recovery signal (fix instructions → re-dispatch; exhausted budget → hand the dossier to the human).
6. **Exit:** at phase end `implement/scripts/merge-back.sh` merges the phase's one agent branch into the target branch (fork-base validated, drift halts), removes the worktree, deletes the branch with safe `-d`, and opens the phase's single PR. Review's verifier then re-runs every plan verify command into `VERIFICATION.md`; the ship step ticks `ROADMAP.md` and the user merges.

## Where to add new code

- **New behavior in the loop:** edit the owning skill's `SKILL.md` (`.agents/skills/shippEdd/<verb>/SKILL.md`) — skills are prompts; behavior is prose, not code.
- **New shared automation:** `.agents/skills/shippEdd/scripts/` — one dispatcher, one watcher, one mirror; new capabilities compose them (see `watch-wave.sh` for the wrapper-over-engine pattern).
- **New implement-loop step:** `implement/scripts/` only if it is plan-execution-specific; anything another skill could use belongs at suite root.
- **New durable artifact type:** a template in `bootstrap/templates/` plus the writing instruction in the owning SKILL.md or persona — never an ad-hoc file convention.
- **Workflow state changes:** only through the skills — never hand-edit `.planning/STATE.md`/`ROADMAP.md` outside the loop (the skills own those files).
