# Conventions

**Mapped:** 2026-12-06

## Naming

- **Scripts and directories: kebab-case** — `state-dir.sh`, `merge-back.sh`, `auto-selftest.sh`, `wire-agents.sh`; dirs `bootstrap/`, `02-worktrees/`, `bootstrap/templates/codebase/`.
- **Workflow artifacts: SCREAMING uppercase** — `ROADMAP.md`, `STATE.md`, `REQUIREMENTS.md`, `RELEASES.md`, `VERIFICATION.md`, `CONTEXT.md`, `RESEARCH.md`, `PENDING-TODO.md`; per-phase files carry zero-padded numeric prefixes: `<NN>-CONTEXT.md`, `<NN>-RESEARCH.md`, `<NN>-YY-PLAN.md` / `<NN>-YY-SUMMARY.md` (plans numbered `01`, `02`, …), fix plans `<NN>-FX1-PLAN.md`.
- **Run state: `<id>.running` / `<id>.done` / `<id>.failed`** markers (PID as first line of `.running`), `<id>.log`, `<id>.prompt.md` — written by `scripts/dispatch.sh`, flipped by the run itself.
- **Branches: `agent/<NN>-<slug>/<target>`** for executor work branches; suite development uses `agent/<NN>-<slug>/master` worktreeed under `02-worktrees/agent/<NN>-<slug>/master`.
- **State dir default `.planning/`**, runs home default `${TMPDIR:-/tmp}/shippEdd` — both overridable via config/env (`$PLANNING_DIR`, `.pi/planning.json`, `<state>/config.json`), always resolved through `scripts/state-dir.sh` / `scripts/runs-dir.sh`, never hardcoded in callers.

## Patterns

- **Script header law**: `#!/usr/bin/env bash`, then a `# shippEdd <name> (<decision-ids>)` comment block citing the authorizing planning ids — `(DISP-02)`, `(AUTO-07)`, `(MIR-06)`, `(todo 21)`, `(decision 18)` — then a `Usage:` line. Non-obvious choices carry their id inline (`grep -n "todo 1[36]" scripts/*.sh` for examples).
- **Shell strictness, two tiers**: fail-fast orchestrators use `set -euo pipefail` (`scripts/dispatch.sh`, `state-dir.sh`, `runs-dir.sh`, `implement/scripts/dispatch-plan.sh`, `merge-back.sh`, `bootstrap/scripts/wire-agents.sh`); pollers/never-block renderers use `set -uo pipefail` **without** `-e`, stated in a comment (`scripts/watch-run.sh`, `readout.sh`, `gh-mirror.sh` "NOT -e: never-block is the law", `auto-selftest.sh`).
- **Argument guards**: `usage='usage: ...'` string + `${1:?usage}` / `${2:?...}` positional checks at the top of every script.
- **Error handling**: loud refusals, never silent fallbacks — receipts prefixed `REFUSED:` / `BUDGET:` / `DRIFT:` / `error:` on stderr with exit 1, naming the fix (e.g. `dispatch-plan.sh`'s sequential-topology refusal, `runs-dir.sh harness`'s corrupt-config refusal). The mirror's opposite law: never-block — a `gh` failure prints what was created/missed plus a retry command and exits 0 (`scripts/gh-mirror.sh`). Missing run-state is never failure: "a missing state dir means state unknown — derive from artifacts" (`scripts/dispatch.sh` header).
- **Absent = default**: a missing config key/file means the documented default; config is written only for non-default choices (`bootstrap/SKILL.md` ground rule 5, `runs-dir.sh` header).
- **Products are truth**: durable artifacts (SUMMARY frontmatter, VERIFICATION verdict, RESEARCH existence) are authoritative; run markers are advisory liveness only (every skill's ground rules; `scripts/watch-run.sh` header).
- **jq-free law**: all JSON parsing is `grep -o` + `sed` + `awk` (see `scripts/runs-dir.sh`'s `runs_cfg`), never `jq` (todo 13).
- **Path display law**: receipts render repo-relative, then `~/…` for home paths, then absolute — unless `runs.absolute_paths` (`scripts/dispatch.sh`'s `disp_path`, `merge-back.sh`'s `disp`).
- **Deviation records**: when execution deviates from a plan, a `# deviation (05-05-Dn): <why>` comment lands at the site (`scripts/auto-selftest.sh` has several).
- **Skill-authoring patterns**: each `*/SKILL.md` opens with frontmatter (`name`, `description`, `disable-model-invocation: true`), numbered ground rules ending in "**Recommend and stop** — never run the next command yourself", a step 0 that resolves the state dir via `scripts/state-dir.sh`, and the exact question format `❓ …` / `➡️ 1. <recommended>` for every question. Personas (`bootstrap/personas/*.md`) declare `name`/`description`/`tools` and keep the model deliberately unpinned via a comment.
- **Output discipline**: one-line facts via `printf '%s\n'` in resolvers; human receipts via `echo`; heredocs for fixtures and templates.

## Git

- **Commits: conventional, scoped, id-referenced** — `feat(09-04): bootstrap's setup interview pauses the block on clarification replies … (GAP-08)`, `fix(09-02): … (GAP-06, GAP-07)`, `docs(readme): …`. The scope is the phase id (`09-04`) or doc target (`readme`); the trailing parenthetical names the requirement/todo ids the change serves. Executor commits inside agent worktrees follow `<type>(<NN-YY>): <subject>`, one purpose per commit, atomic per task (`bootstrap/personas/executor.md`).
- **Branching**: suite development forks `agent/<NN>-<slug>/master` branches, checked out as worktrees under `02-worktrees/agent/<NN>-<slug>/master` (see `02-worktrees/README.md` in the parent checkout; worktree dirs themselves are untracked). Executor branches `agent/<NN>-<slug>/<target>` are created by `dispatch-plan.sh`, merged by `merge-back.sh`, and deleted with safe `git branch -d` after landing (AUTO-01).
- **Merging**: suite work lands on `master` via GitHub PRs (`Merge pull request #105 from progressEdd/agent/08-suite-polish-sweep/master`); the user's PR merge is the final review gate in the workflow itself — review composes the body, never merges. `master` is the suite trunk; the `progressEdd` branch embeds `master` via `git subtree --squash` at `.agents/skills/shippEdd/` and carries the dogfood planning state.
- **No `.gitignore`, no hooks, no CI** in this repo; the state dir's tracked-or-ignored status is per-consumer-repo, decided at bootstrap and tested with `git check-ignore` (`review/SKILL.md` ground rule 6).

## Where to add new code

- **New bash script** → follow the header law, guard law, and strictness tier above; pick the home by the shared-core/skill-wrapper split: suite-shared in `scripts/`, skill-specific in `<skill>/scripts/` composing the shared dir (pattern: `implement/scripts/watch-wave.sh` execs into `scripts/watch-run.sh`).
- **New skill or persona text** → mirror an existing `SKILL.md`/persona's frontmatter and ground-rule structure exactly; every user-facing question uses the `❓`/`➡️` format; end with "Recommend and stop".
- **New config surface** → absent-means-default in code, documented in `bootstrap/README.md`, named in the script header's decision ids.
- **Commit messages** → conventional type + phase-id scope + trailing `(GAP-NN)`/`(todo NN)` references, matching `git log --oneline` here.
