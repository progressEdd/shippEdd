---
name: shippedd-phase-branches
captured: 2026-12-17
what: "root all shippEdd work in a shippEdd branch tree — phases get subbranches (shippedd/phase) instead of agent-named branches"
severity: low
context: "executor branches are minted as agent/<NN>-<slug>/<target> in dispatch-plan.sh and merge-back.sh — re-root the suite's branch naming under shippEdd"
files:
  - .agents/skills/shippEdd/implement/scripts/dispatch-plan.sh:54
  - .agents/skills/shippEdd/implement/scripts/merge-back.sh:22
  - .agents/skills/shippEdd/implement/SKILL.md
  - AGENTS.md
  - 02-worktrees/README.md
---

## Problem

shippEdd's executor branches are named for agents, not the suite: dispatch mints one branch per (phase, target) as `agent/<NN>-<slug>/<target>`, so phase work lands scattered under agent-prefixed namespaces (remotes show `agent/06-github-mirror/master`, `agent/07-suite-refinements/progressEdd`, …) and the branch tree carries no shippEdd identity.

## Solution

- Root all shippEdd work in a `shippEdd` branch tree: phases (and their work) become subbranches in the `shippedd/phase` shape, replacing `agent/<NN>-<slug>/<target>`.
- Rename where the pattern is minted and consumed: `dispatch-plan.sh`, `merge-back.sh`, the implement SKILL.md docs (rules, recovery, receipt), and the worktree/branch conventions in AGENTS.md / 02-worktrees/README.md.
- Exact subbranch layout (how the phase number, slug, and landing-branch target encode into it) to settle at plan time.

## Research

- Mint points: `dispatch-plan.sh:54` — `agent="agent/$slug_dir/$target"`; `merge-back.sh:22` — `agent="agent/$nn-$slug/$target"` (one executor branch per phase, forked from the landing branch).
- Today's landing branch comes from CONTEXT's `**Landing branch:**` line, default `master` — one branch, one PR per phase (todo 14 / phase 08); dispatch refuses mixed-target phases.
- Verified git constraint: a branch literally named `shippEdd` **cannot coexist** with `shippEdd/*` subbranches — `fatal: cannot lock ref 'refs/heads/shippEdd/phase-01': 'refs/heads/shippEdd' exists`. The tree needs a layout like trunk + `shippEdd/phase-…` subbranches only, or `shippEdd/<trunk>` + `shippEdd/phase-…`.
- Worktree mode keeps one worktree per target under `02-worktrees/<target>`; branch mode (DISP-04) switches the main checkout onto the agent branch — both consume the `agent/…` name.
- Existing remotes: `agent/06-github-mirror/master`, `agent/07-suite-refinements/{master,progressEdd}`, `agent/08-suite-polish-sweep/master`, `agent/09-suite-gap-fixes/master` — old naming stays readable; decide at plan time whether history is left as-is.

## Decisions

- All shippEdd work lands in a `shippEdd` branch tree, not under `agent/…` names.
- Phases (and their work) get subbranches of that tree — the `shippedd/phase` shape.
