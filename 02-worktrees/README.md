# Git Worktrees

This directory contains git worktrees for parallel development workflows.

## What are git worktrees?

Git worktrees allow you to work on multiple branches simultaneously without switching back and forth. Each worktree is a separate working directory linked to the same repository.

## Usage

### Create a new worktree
```bash
# For existing branch
git worktree add 02-worktrees/branch-name branch-name

# For new branch
git worktree add 02-worktrees/new-feature -b new-feature
```

### Create a new branch based on an existing worktree
```bash
# Creates a new worktree with a new branch forked from an existing branch
# git worktree add 02-worktrees/<worktree-dir> -b <new-branch-name> <source-branch>
git worktree add 02-worktrees/experiments-petri-dish -b experiments-petri-dish 00-experiments
```

### List all worktrees
```bash
git worktree list
```

### Remove a worktree
```bash
git worktree remove 02-worktrees/branch-name
```

## shippEdd run branches and worktrees

shippEdd's dispatched work lives in its own branch tree — run-kind namespaced, phase-suffixed:

- `shippedd/research/phase-<NN>-<slug>` — background research dispatches (a label; discarded once the phase's RESEARCH.md lands)
- `shippedd/implement/phase-<NN>-<slug>` — a phase's implementation steps: forked from the landing branch, shared sequentially by the phase's plans, merged back once at phase end, then deleted

Worktrees mirror the branch path: `02-worktrees/shippedd/implement/phase-<NN>-<slug>` is the phase's implement worktree, removed at merge-back. No `agent/…` prefixes, no target suffixes. The legacy `agent/06…09` branches were renamed into this tree on 2026-12-18 (merged trunk-side twins removed — no slot); no `agent/…` refs remain.

## Quick Setup

To set up the experiments worktree after cloning:

```bash
git worktree add 02-worktrees/00-experiments 00-experiments
```

## Available Worktrees

- **00-experiments**: Sandbox environment with `sandbox.ipynb` for LLM exploration and testing
  ```bash
  git worktree add 02-worktrees/experiments experiments
  ```

## Notes

- Worktree directories are not tracked in git (only this README is)
- Each worktree has its own working directory but shares the same git history
- You can have multiple worktrees checked out at once for different branches
