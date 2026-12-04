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

## The flow

```text
/skill:bootstrap ──► /skill:define ──► /skill:implement ──► /skill:review ──┐
 (once per repo)           ▲                  ▲                             │
                           │                  └────── fix plans ◄ gaps ─────┤
                           └────────────────── next phase ◄─────────────────┘

                     skills that can be run anytime:
                     /skill:todo
                     /skill:wayfind
```

The same loop as a numbered sequence — every step is a fresh session, and each skill ends by naming the next command:

1. **`/skill:bootstrap`** (once) — the wizard detects what it can from the repo and asks only the real decisions (harness, state dir, git policy, the opt-in GitHub mirror), then scaffolds `.planning/` and points at define.
2. **`/skill:define`** — the interview: at most 3 questions per round, each with a recommendation; settled decisions land in `CONTEXT.md` immediately; the planner writes the plan files; you approve from a compact summary.
3. **`/skill:implement`** — the whole plan list runs unattended (the default; `manual` stops between plans); a plan counts as executed only when its `SUMMARY` carries `status: complete`; merge-back at phase end opens the phase's single PR.
4. **`/skill:review`** — the verifier, fresh-context, trusts nothing but the tree: it traces every requirement to evidence and actually runs every verify command, writing `VERIFICATION.md`. Gaps become fix plans (`NN-FX1-PLAN.md`) that ride back through implement, then re-review. A green verdict (or every gap accepted) ships: todos graduate, the roadmap ticks, and the final PR body is composed (Summary / Evidence / Merge Danger).
5. **You merge the PR** — the user's merge is the final review gate. Then `/skill:define` for the next phase; when the roadmap runs dry, review says so and `/skill:todo` banks what's next.

## The side valves — `/skill:todo` and `/skill:wayfind`

Two skills live outside the loop. Neither advances a phase — one feeds the loop, the other orients you inside it.

### `/skill:todo` — the intake valve

A stray thought surfaces mid-anything — a bug you just saw, an idea for later. Hand todo the note in your own words; it banks it as `todos/pending/NN-slug.md` (inferring slug, area, and severity; at most one clarifying question) and answers in a single line. The file keeps what the reply can't: problem, solution, banked research, half-made decisions. `--promote` turns the whole pile into real work in one breath — a phase appended to the roadmap, its `CONTEXT.md` seeded with the consumed todos as pre-settled decisions — and hands off to `/skill:define`.

### `/skill:wayfind` — the compass

A new session, or you're lost mid-loop. Wayfind reads the state off disk and hands back three things: your **position** (the current phase with its artifact checklist — CONTEXT, RESEARCH, each plan and summary, VERIFICATION — as ✓/✗), the **run board** (every background run — done, running, dead, or failed, with live readouts), and the **roadmap line**. Then one diagnosis sentence — what's waiting on what — and the one command to type. It never dispatches anything and never edits state.

## The planning folder

Everything the skills know lives on disk, in the workflow's state dir — `.planning/` by default (the name is chosen at bootstrap; `scripts/state-dir.sh` resolves it — `$PLANNING_DIR` or `.pi/planning.json` can move it). A typical one:

```text
.planning/
├── ROADMAP.md              # the phase list — source of truth for what's next
├── STATE.md                # the router — machine-read frontmatter
├── REQUIREMENTS.md         # REQ-ID table: every requirement → its phase
├── RELEASES.md             # the archive ledger, one entry per release
├── config.json             # workflow toggles, run placement, disposition
├── codebase/               # research probes (brownfield repos)
├── todos/
│   ├── pending/            # stray work banked by /skill:todo
│   └── done/               # delivered by a shipped phase
└── phases/
    └── 06-verify-loop/     # one folder per phase
        ├── 06-CONTEXT.md        # decisions settled by the grill
        ├── 06-RESEARCH.md       # researcher output (research on)
        ├── 06-01-PLAN.md        # task blocks + runnable verify commands
        ├── 06-01-SUMMARY.md     # execution record — status: complete = executed
        ├── 06-FX1-PLAN.md       # gap-fix plan from verification
        └── VERIFICATION.md      # coverage, verify runs, the verdict
```

What each piece is for:

- **`ROADMAP.md`** — the ordered phase checklist with a "Next up" pointer. The source of truth for what's next; only review's ship step ticks a box.
- **`STATE.md`** — frontmatter `next_action` + `progress`, the only machine-read surface in the state dir, plus a one-glance status body. `/skill:wayfind` reads it; every skill updates it as the phase advances.
- **`REQUIREMENTS.md`** — the REQ-ID table mapping every requirement to the phase that delivers it; the tiebreak when products are ambiguous.
- **`RELEASES.md`** — the archive ledger. At every `archive_cadence` shipped phases (default 5), review appends a `## Release R<k>` entry — dates, commit hashes, the folded phases and superseded requirement versions — and prunes the roadmap back to live content. Phase folders are never pruned.
- **`config.json`** — the workflow toggles; an absent key always means the documented default (`runs.mode`, `disposition`, the opt-in `github.*` mirror).
- **`codebase/`** — four stub probes — stack, architecture, conventions, testing — the researcher fills in on brownfield repos.
- **`todos/`** — the bank: `pending/` parks stray-work notes from `/skill:todo`; the ship sweep moves a phase's todos to `done/` when it ships green.
- **`phases/<NN>-<slug>/`** — the phase's whole paper trail: `NN-CONTEXT.md` (decisions, settled the moment they're made), `NN-RESEARCH.md` (background, written on demand), `NN-YY-PLAN.md` (wave/depends_on frontmatter + task blocks with exact files, actions, verify commands), `NN-YY-SUMMARY.md` (the execution record — `status: complete` is the oracle that marks a plan executed), `NN-FX1-PLAN.md` (fix plans for verification gaps), `VERIFICATION.md` (the verifier's coverage tables, the verify runs, the verdict).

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
