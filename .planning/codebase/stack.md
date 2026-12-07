# Stack

**Mapped:** 2026-12-06

## Languages & runtimes

- **Bash** — the suite's entire automation layer: 12 scripts across `.agents/skills/shippEdd/scripts/` (shared), `.agents/skills/shippEdd/bootstrap/scripts/wire-agents.sh`, and `.agents/skills/shippEdd/implement/scripts/`. All carry `#!/usr/bin/env bash` and use bash-5 features (arrays, `read -r -a`, `pipefail`). Dev machine observed at GNU bash 5.3.20.
- **Markdown** — the product itself: skill specs (`SKILL.md` + `README.md` per skill), subagent personas (`.agents/skills/shippEdd/bootstrap/personas/*.md`), artifact templates (`.agents/skills/shippEdd/bootstrap/templates/**`), and this repo's own dogfooded planning state (`.planning/**`, git-tracked).
- **TypeScript** — one pi extension, `.pi/extensions/web-search/` (`index.ts`, `ddg.ts`, `glm.ts`, `types.ts`). Executed directly by the pi harness's Bun runtime — no build step, no package.json, no tsconfig; pi's own modules (`@earendil-works/pi-coding-agent`, `@earendil-works/pi-ai`, `@earendil-works/pi-tui`, `typebox`) are resolved by the harness at load.
- **Python 3** — runtime dependency of the `web_search` tool's DuckDuckGo engine only: `.pi/extensions/web-search/ddg.ts` bootstraps a venv with the `ddgs` lib at `~/.cache/pi-web-search/venv` on first call; `python3` must be on PATH. Dev machine observed at Python 3.11.18.
- **Host runtimes** (observed 2026-12-06): bun 1.4.4 (runs the TS extension), pi 1.8.0 (the coding-agent harness — loads `.pi/agents/*.md` and `.pi/extensions/*.ts`, and is `dispatch.sh`'s default headless executor).

## Frameworks & key dependencies

- **No dependency manifests exist** — no package.json, requirements.txt, or pyproject.toml anywhere. The suite is deliberately dependency-free; "jq-free" is an explicit law: all JSON handling is grep/sed/awk (enforced since phase 07, see `.agents/skills/shippEdd/scripts/auto-selftest.sh` header).
- **pi coding agent harness** — the host platform: auto-disc `.pi/extensions/*.ts` (project-local) for tools, `.pi/agents/*.md` for the wired personas; spawned headlessly as `pi --mode json -p` by `.agents/skills/shippEdd/scripts/dispatch.sh`.
- **git** — the substrate: worktrees (`02-worktrees/`), the `git subtree` embedding of `master` into `progressEdd` at `.agents/skills/shippEdd/`, and the per-phase agent-branch topology.
- **gh CLI** (optional) — used only by `.agents/skills/shippEdd/scripts/gh-mirror.sh` for the opt-in GitHub issues mirror; sub-issue flags gate on gh >= 2.94.0.
- **ddgs** (Python lib, self-bootstrapped venv) — the DuckDuckGo backend inside `ddg.ts`.

## Build & commands

- **No build, no dev server, no linters/formatters configured.** Markdown ships as-is; TS runs via pi; bash runs directly. The product is executed by invoking skills, not built.
- Run the self-test: `bash .agents/skills/shippEdd/scripts/auto-selftest.sh`
- Dispatch a background run: `bash .agents/skills/shippEdd/scripts/dispatch.sh <id> <prompt-file> [--state-dir <dir>] [--model <id>] [--force]`; board: `dispatch.sh --status`; watch: `.agents/skills/shippEdd/scripts/watch-run.sh`.
- Subtree sync (suite development, from root `README.md`): `git subtree pull --prefix=.agents/skills/shippEdd https://github.com/progressEdd/shippEdd.git master --squash` (and `push` to contribute back).

## Where to add new code

- **New suite skill:** a new folder `.agents/skills/shippEdd/<verb>/` with `SKILL.md` (YAML frontmatter: `name`, `description`, `disable-model-invocation: true`) + `README.md`; skill-specific scripts go in `<verb>/scripts/` only if they aren't shared.
- **New shared automation:** `.agents/skills/shippEdd/scripts/<kebab-name>.sh` — `#!/usr/bin/env bash`, a header comment citing requirement IDs (DISP-/AUTO-/MIR-/EXEC-), a usage line, then `set -euo pipefail`. Compose the existing dispatcher/watcher/resolvers; never duplicate them.
- **New pi tool/engine:** an engine module in `.pi/extensions/web-search/` wired into the `pi.registerTool` calls in `index.ts`; a whole new extension is a folder `.pi/extensions/<name>/index.ts` exporting `export default function (pi: ExtensionAPI): void`.
- **New subagent persona:** `.agents/skills/shippEdd/bootstrap/personas/<role>.md`; consumers get it via `bootstrap/scripts/wire-agents.sh` (do not hand-edit `.pi/agents/` copies).
- **New artifact template:** `.agents/skills/shippEdd/bootstrap/templates/…`, referenced from the owning SKILL.md.
