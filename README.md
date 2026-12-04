# shippEdd
A series of prompts for your ai coding agent

> Repo structure is based on [project-template](https://github.com/progressEdd/project-template).

## What is shippEdd?

A phase-loop workflow for your AI coding agent: work travels an explicit, verifiable loop — **discuss → research → plan → execute → verify → ship** — one roadmap phase per lap, driven entirely by named skills. Six of them:

| Skill | Job |
|-------|-----|
| `/skill:bootstrap` | Once per repo — the onboarding wizard. Scaffolds the planning skeleton (`.planning/`: `ROADMAP.md`, `STATE.md`, `REQUIREMENTS.md`, `config.json`) and wires the subagent personas into your harness. |
| `/skill:define` | Grills the roadmap's next phase. Decisions settle into the phase's `CONTEXT.md` the moment they're made; a planner turns them into task-block plans with runnable verify commands. |
| `/skill:implement` | Executes the plans **unattended** in the phase's single agent worktree. Each plan lands a `SUMMARY`; one merge at phase end opens the phase's single PR. |
| `/skill:review` | Dispatches a **fresh-context verifier** that actually runs every verify command and writes `VERIFICATION.md`. Gaps become fix plans that loop back through implement; a green verdict ships. |
| `/skill:todo` | The intake valve — bank stray work mid-anything; promote the pile to a phase later. |
| `/skill:wayfind` | Lost? Reads the state off disk and hands you position, run board, and the one command to type. |

Two laws hold the loop together:

- **Explicit only** — phases advance only via the skills; nothing auto-fires. Every skill ends by naming the next command, and you run it in a fresh session.
- **Products are truth** — nothing load-bearing lives in the conversation. Decisions sit in the phase's `CONTEXT.md`, execution in its `SUMMARY`s, verification in `VERIFICATION.md`; `STATE.md` frontmatter is the machine-read router. A summary that says "done" proves nothing — the verify run is the artifact.

## The flow

```mermaid
flowchart TD
    BOOT["/skill:bootstrap — once per repo"] --> DEFINE
    subgraph LOOP["the phase loop — one roadmap phase per lap"]
        DEFINE["/skill:define — grill → CONTEXT.md → plans"] --> IMPL["/skill:implement — unattended execution → SUMMARYs"]
        IMPL --> REV["/skill:review — fresh-context verify → VERIFICATION.md"]
        REV -- "gaps → fix plans" --> IMPL
        REV -- "verdict green" --> SHIP["ship — PR body, todo graduation, roadmap tick"]
    end
    SHIP --> MERGE["you merge the PR — the final gate"]
    MERGE -- "next phase" --> DEFINE
    TODO["/skill:todo — bank stray work"] -. promote .-> DEFINE
    WAY["/skill:wayfind — where am I?"] -.-> LOOP
```

The same loop as a numbered sequence — every step is a fresh session, and each skill ends by naming the next command:

1. **`/skill:bootstrap`** (once) — the wizard detects what it can from the repo and asks only the real decisions (harness, state dir, git policy, the opt-in GitHub mirror), then scaffolds `.planning/` and points at define.
2. **`/skill:define`** — the interview: at most 3 questions per round, each with a recommendation; settled decisions land in `CONTEXT.md` immediately; the planner writes the plan files; you approve from a compact summary.
3. **`/skill:implement`** — the whole plan list runs unattended (the default; `manual` stops between plans); a plan counts as executed only when its `SUMMARY` carries `status: complete`; merge-back at phase end opens the phase's single PR.
4. **`/skill:review`** — the verifier, fresh-context, trusts nothing but the tree: it traces every requirement to evidence and actually runs every verify command, writing `VERIFICATION.md`. Gaps become fix plans (`NN-FX1-PLAN.md`) that ride back through implement, then re-review. A green verdict (or every gap accepted) ships: todos graduate, the roadmap ticks, and the final PR body is composed (Summary / Evidence / Merge Danger).
5. **You merge the PR** — the user's merge is the final review gate. Then `/skill:define` for the next phase; when the roadmap runs dry, review says so and `/skill:todo` banks what's next.

## Getting Started
This repo uses git submodules to embed other repos. To get started, clone the repository and initialize the submodules:

If you would like a quick one line clone, you can use this command:
```bash
git clone --recurse-submodules https://github.com/progressEdd/shippEdd.git
```

If you have already cloned the repository, you can initialize the submodules with the following commands:
```bash
git pull
git submodule update --init --recursive
```

If you only need specific submodules, you can initialize them individually:
```bash
# For just the dev-onboarding submodule
git submodule update --init 01-dev-onboarding
```

## Repo Structure
| Path | Purpose |
|------|---------|
| `00-dev-log/` | Development log entries |
| `00-supporting-files/` | Supporting data files (e.g. sample env files) |
| `01-dev-onboarding/` | Submodule: [dev-onboarding](https://github.com/progressEdd/dev-onboarding) |
| `02-worktrees/` | Git worktrees for active experiments |
| `.agents/` | Agent assets; skills subtree mirroring `master` (see [Agent Skills](#agent-skills-git-subtree)) |

## Agent Skills (git subtree)

The skill definitions from the `master` branch are embedded into `progressEdd` at `.agents/skills/shippEdd/` using `git subtree`, so they are available from a fresh clone.

After committing changes to `master` (e.g. in `02-worktrees/master`), sync the embedded copy from the main repo root:

```bash
git subtree merge --prefix=.agents/skills/shippEdd master --squash
```

> Note: `git subtree pull` expects a remote-style `<repository> <ref>` argument pair and will fail with
> `fatal: you must provide <repository> <ref>` when given just a branch name. For a local branch in
> this repo, use `subtree merge` as shown above.

## Active Experiments

Projects branched from `00-experiments`, each with its own worktree in `02-worktrees/`.

| Branch | Description | Worktree Path | Created |
|--------|-------------|---------------|---------|
| `progressEdd` | Restructure shippEdd to be based on project-template. | — | — |

To set up a worktree for an existing branch:
```bash
git worktree add 02-worktrees/<branch-name> <branch-name>
```
