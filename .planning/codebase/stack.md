# Stack

**Mapped:** 2026-12-06

## Languages & runtimes

- **Bash** — the only code in the repo. Every executable lives in a `*.sh` script: suite-shared tools at `scripts/` (`state-dir.sh`, `runs-dir.sh`, `dispatch.sh`, `watch-run.sh`, `readout.sh`, `gh-mirror.sh`, `auto-selftest.sh`), skill-owned tools at `implement/scripts/` (`dispatch-plan.sh`, `merge-back.sh`, `watch-wave.sh`) and `bootstrap/scripts/wire-agents.sh`. Uses arrays, parameter-expansion slicing (`${@:4}`), and pattern substitution — bash 4+; development machine runs bash 5.3.20. No pinned version requirement beyond "needs git + bash" (`scripts/auto-selftest.sh` header).
- **Markdown** — the product itself: skill definitions (`*/SKILL.md`), persona prompts (`bootstrap/personas/*.md`), templates (`bootstrap/templates/`), the shared dispatch prompt (`prompts/codebase-scan.md`), and docs (`README.md`, per-skill `README.md`, `review/pr-format.md`, `wayfind/MAP.md`).
- **Runtimes relied on at consumer sites**: `git` (worktrees, subtree, merge-back), the harness binary dispatched headlessly — `pi` by default (`scripts/dispatch.sh` spawns `pi --mode json -p`); `claude`/`codex`/`omp` are experimental mappings (decision 18); `gh` ≥ 2.94.0 is the version floor for the GitHub-mirror sub-issue flags, gated loudly when below (`scripts/gh-mirror.sh`, selftest case 13).
- **jq: deliberately absent** — the suite is jq-free by law (todo 13); all JSON handling is `grep`/`sed`/`awk` (see `scripts/runs-dir.sh`, `scripts/readout.sh`).

## Frameworks & key dependencies

- **No frameworks, no package manager, no lockfiles.** Repo-wide file inventory: `.sh`, `.md`, `bootstrap/templates/config.json` (a shipped template, not a manifest), `LICENSE` (GPLv2). No `package.json`/`Makefile`/CI config — `.github/` does not exist.
- **shippEdd's own "framework" is its conventions**: numbered-skill folders consumed by agent harnesses as `/skill:<name>` prompts, with subagent personas (`bootstrap/personas/{researcher,planner,executor,verifier}.md`) dispatched fresh-context by the shared scripts.
- **Distribution**: consumers embed the tree via `git subtree` at `.agents/skills/shippEdd/` (add/pull/push commands documented in `README.md`). This repo's `progressEdd` branch dogfoods the embed the same way.

## Build & commands

- **No build step.** Markdown and bash are used as authored.
- **Test**: `bash scripts/auto-selftest.sh` — the cumulative selftest (23 cases), sandboxed in `$TMPDIR`, ends `SELFTEST PASSED`/`SELFTEST FAILED` with exit 0/1. See `testing.md`.
- **Run the tools directly**: `bash scripts/dispatch.sh <id> <prompt-file> [--status]`, `bash scripts/state-dir.sh`, `bash scripts/runs-dir.sh <query>`, `bash implement/scripts/dispatch-plan.sh ...`, `bash implement/scripts/merge-back.sh ...`, `bash implement/scripts/watch-wave.sh ...`, `bash scripts/watch-run.sh ...`, `bash scripts/readout.sh <run-dir> <id>`, `bash scripts/gh-mirror.sh <state-dir> <NN> <slug> <command>`, `bash bootstrap/scripts/wire-agents.sh ...` — each Usage line is in the script's header comment.
- **Dev loop**: edit the `.md`/`.sh` in place, run `bash scripts/auto-selftest.sh` before shipping a phase; skills are validated by the selftest's scripted-executor cases, not by hand.

## Where to add new code

- **New suite-shared script** → `scripts/<kebab-case-name>.sh`, shebang + `# shippEdd <name> (<decision-ids>)` header + `Usage:` line, `set -euo pipefail` (fail-fast) or `set -uo pipefail` (poller/never-block). Resolve the state dir via `scripts/state-dir.sh` and placement via `scripts/runs-dir.sh` — never hardcode.
- **New skill-specific script** → `<skill>/scripts/<kebab-case-name>.sh`, composing the shared `scripts/` dir (see `implement/scripts/watch-wave.sh` as the wrapper pattern).
- **New skill** → new top-level `<skill>/` folder: `SKILL.md` (frontmatter: `name`, `description`, `disable-model-invocation: true`), `README.md`, its own `scripts/` and templates; register in `README.md`'s skills table and `wayfind/MAP.md`.
- **New persona** → `bootstrap/personas/<name>.md` with `name`/`description`/`tools` frontmatter (model deliberately unpinned — commented, not set); wiring to harnesses is `bootstrap/scripts/wire-agents.sh`'s matrix.
- **New template** → `bootstrap/templates/`, mirroring the naming of the artifact it scaffolds.
