---
name: tilde-path-shorthand
captured: 2026-11-23
what: "Once the worktree flow is working, use ~ as the home-dir shorthand in all our prompts instead of full /home/username/... paths"
severity: low
context: "Convention: every home-directory path in our prompts/outputs is written ~/…, never /home/<user>/… — applied everywhere once worktree branching works."
files: none
---

## Problem

Full home paths (`/home/username/...`) are machine-specific and verbose, and they get worse in worktree sessions where paths run even deeper — every prompt that carries one becomes less portable and harder to read.

## Solution

Once the worktree is working, write all home-directory paths as `~/…` (never `/home/<username>/…`) across all our prompts.

## Research

- AGENTS.md already carries this as rule 1 ("Use relative directories — Always use ~/ instead of absolute paths like /home/user/..."), so the convention exists; this note adds the worktree-scoped commitment.
- `02-worktrees/` exists at the repo root with `02-worktrees/README.md` (worktree conventions doc AGENTS.md points to).

## Decisions

- `~` is the shorthand for the home directory in all prompts — not full `/home/username/...` paths — once the worktree is working.
