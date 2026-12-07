# Architecture

**Mapped:** 2026-12-06

## Shape

A single-repo **skill suite**, not a service and not a package monorepo: six markdown-defined skills (`bootstrap`, `define`, `implement`, `review`, `todo`, `wayfind`) plus bash tooling, distributed read-only into consumer repos via `git subtree` at `.agents/skills/shippEdd/`. The suite has no server, no runtime of its own, and no install step — its "process model" is agent sessions: orchestrator skills run interactively in the user's harness, while research/planning/execution/verification run as detached fresh-context subagent dispatches. All durable state lives in the *consumer repo's* `<state>/` dir (default `.planning/`); all transient run state lives in a config-driven runs home (default `${TMPDIR:-/tmp}/shippEdd`), never under the state dir (DISP-02). This repo's own dogfood planning state lives on the `progressEdd` branch checkout; suite development happens on `agent/<NN>-<slug>/master` branches in `02-worktrees/`.

## Key directories

- `bootstrap/` — the once-per-repo setup wizard: `SKILL.md` (the interview), `README.md` (the full configuration reference), `personas/` (the four subagent prompts), `scripts/wire-agents.sh` (writes personas into each harness's agent dir), `templates/` (the planning skeleton: `ROADMAP.md`, `STATE.md`, `REQUIREMENTS.md`, `config.json`, per-phase and codebase-map templates, `todos/PENDING-TODO.md`).
- `define/` — phase planning orchestrator: `SKILL.md` (grill → research dispatch → planner → approval), `README.md`.
- `implement/` — unattended execution: `SKILL.md`, plus skill-owned scripts in `implement/scripts/` — `dispatch-plan.sh` (one detached executor per plan in a per-target agent worktree, 3-attempt budget), `watch-wave.sh` (thin wrapper onto the shared watcher), `merge-back.sh` (phase-end merge of the one agent branch → PR or auto-merge, DRIFT/BUDGET halts).
- `review/` — verification + ship: `SKILL.md` (fresh-context verifier, gap loop, ship gate), `pr-format.md` (the PR body template), `README.md`.
- `todo/` — stray-work intake: `SKILL.md` (capture + `--promote`), `README.md`.
- `wayfind/` — the read-only router: `SKILL.md`, `MAP.md` (the hand-written situation→command table), `README.md`.
- `prompts/` — `codebase-scan.md`, the one shared static dispatch prompt for the four MODE B codebase-map probes.
- `scripts/` — suite-shared machinery, one copy serving every skill: `state-dir.sh` (resolve `<state>`), `runs-dir.sh` (resolve runs home/mode/disposition/harness from `<state>/config.json`, absent = documented defaults), `dispatch.sh` (generic background dispatcher: prompt file + markers + log; `--status` live readout), `watch-run.sh` (one polling engine for plan/research/verify runs; exit 0/2/3/4), `readout.sh` (render a run's JSONL log), `gh-mirror.sh` (opt-in GitHub issues mirror, never-block), `auto-selftest.sh` (the cumulative selftest).
- `.planning/` (consumer repos only; absent in this branch's checkout) — the state skeleton written by bootstrap.

## Data flow

One background dispatch, entry → exit (the suite's core transaction):

1. **Entry** — an orchestrator skill (e.g. `define/SKILL.md` step for research) composes a prompt file at `<home>/<run-id>/<id>.prompt.md` and calls `bash scripts/dispatch.sh <id> <prompt-file> [--state-dir <dir>]`.
2. **Dispatch** — `scripts/dispatch.sh` resolves the runs home via `scripts/runs-dir.sh home`, refuses if `<id>.running|.done|.failed` already exists (unless `--force`), then spawns the configured harness (`pi --mode json -p`, or `SHIPPEDD_EXECUTOR_CMD` in tests) detached under `nohup`, recording the PID as the first line of `<home>/<dir>/<id>.running` and redirecting stdout/stderr to `<id>.log`. It never waits on or post-processes the run.
3. **Run** — the spawned agent (persona + prompt, zero conversation history) does its work and writes its **artifact into the consumer's `<state>/`** — e.g. the researcher writes `<state>/phases/<NN>-<slug>/<NN>-RESEARCH.md`, the executor commits inside its per-target agent worktree `agent/<NN>-<slug>/<target>` and writes `<state>/phases/<NN>-<slug>/<NN>-YY-SUMMARY.md`.
4. **Marker flip** — the run itself renames its marker `<id>.running` → `<id>.done` (or `<id>.failed` + reason line). A `.running` marker whose PID is dead means aborted/crashed — failed, never forgiven.
5. **Exit** — the orchestrator (or user) blocks on `bash scripts/watch-run.sh <state-dir> <NN> <slug> <kind> <ids>` (`implement/scripts/watch-wave.sh` for plans), which polls every 10s against the **artifact oracle** per kind (RESEARCH.md exists / SUMMARY `status: complete` / VERIFICATION.md filled) and exits 0 (all resolved), 2 (failed/blocked — recovery allowed), 3 (plan exhausted 3 attempts — stop), 4 (timeout). `bash scripts/dispatch.sh --status` renders any run live via `scripts/readout.sh`. For plan runs the flow continues past watch: `implement/scripts/merge-back.sh` lands the agent branch into the target at phase end (PR via `gh` when disposition is `pr` — the default — or a local merge when `auto-merge`).

## Where to add new code

- **A new background-run kind** → extend `scripts/watch-run.sh` (one engine; add the kind's artifact oracle to its header contract) and spawn via the existing `scripts/dispatch.sh` — never a bespoke spawner.
- **A new orchestrator step that dispatches** → compose a prompt file under the runs home and call `scripts/dispatch.sh`; keep the role in the prompt file (persona in `bootstrap/personas/` or inline skill text), never in a script.
- **A new consumer-visible artifact** → template in `bootstrap/templates/`, writer rules in the owning persona (`bootstrap/personas/*.md`), oracle/reader in the owning skill (`*/SKILL.md`).
- **A new config key** → document it in `bootstrap/README.md` (Configuration reference), resolve it in `scripts/runs-dir.sh` (absent = documented default), exercise it in `scripts/auto-selftest.sh`.
