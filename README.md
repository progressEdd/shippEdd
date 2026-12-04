# shippEdd
A series of prompts for your ai coding agent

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

## Use shippEdd in your project

Embed these skills into any repo with `git subtree`. They'll live under `.agents/skills/shippEdd/`, where agent harnesses can discover them.

### Add
```bash
git subtree add --prefix=.agents/skills/shippEdd https://github.com/progressEdd/shippEdd.git master --squash
```

### Pull updates
```bash
git subtree pull --prefix=.agents/skills/shippEdd https://github.com/progressEdd/shippEdd.git master --squash
```

### Contribute changes back
Edits made in your embedded copy can be pushed back as a branch for review:
```bash
git subtree push --prefix=.agents/skills/shippEdd https://github.com/progressEdd/shippEdd.git my-changes
```

> Tip: `git subtree` commands accept any prefix path — `.agents/skills/shippEdd` just matches the
> convention used by this repo's agent harness. To see this subtree setup in action, look at this
> repo's [`progressEdd`](https://github.com/progressEdd/shippEdd/tree/progressEdd/.agents/skills/shippEdd)
> branch, which embeds `master` at that path and keeps it synced with:
> `git subtree merge --prefix=.agents/skills/shippEdd master --squash`.

## Configuration reference

Every shippEdd config key — workflow toggles, run placement, merge-back disposition, and the opt-in GitHub mirror (`github.*`) — is documented in one place: [`bootstrap/README.md`](bootstrap/README.md#configuration-reference). Absent keys mean documented defaults; two exceptions are noted there (`workflow.ui_phase` is always written at setup, and `github.mirror` is opt-in — absent means off). Path display in receipts and `--status`: repo-relative inside the repo, `~/…` for paths under your home directory, absolute elsewhere — `runs.absolute_paths` opts into absolute (todo 16).

## Fresh sessions at every handoff

Every skill ends by naming the next command — run it in a fresh session (clear the current context first). That is always safe: nothing load-bearing lives in the conversation. Grilled decisions sit in `.planning/phases/<NN>-<slug>/NN-CONTEXT.md`, execution records in the `NN-YY-SUMMARY.md` files, run state in transient markers under the config-driven runs home (advisory; artifacts are the truth), and `STATE.md` frontmatter (`next_action`, `progress`) is the machine-read router — the next session rebuilds its position from disk alone. Research, verification, and execution already run detached in fresh contexts by design; clearing between skill invocations gives your orchestrating session the same clean start.
