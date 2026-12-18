---
name: claude-skills-discovery
captured: 2026-12-17
what: "Claude Code doesn't discover skills in `.agents/skills/` — host repos need a symlink hook to expose shippEdd's skills"
severity: medium
context: "shippEdd installs to the cross-harness .agents/skills/ convention, but Claude Code only loads .claude/skills/; the host repo works only because of its own link-skills.sh hook"
files:
  - bootstrap/SKILL.md
  - bootstrap/README.md
  - README.md
---

## Problem

shippEdd lives in the cross-harness `.agents/skills/` folder (bootstrap step 3b: "Skills live in the harness-shared `.agents/skills/` convention"). Claude Code doesn't read that folder. It loads skills from `.claude/skills/<name>/SKILL.md`. Without extra wiring, `/bootstrap`, `/define`, `/implement`, `/review`, `/todo` and `/wayfind` don't exist in a Claude Code session. Bootstrap wires the personas into `.claude/agents/` but never checks that the skills themselves are visible.

shippEdd is also nested (`.agents/skills/shippEdd/<skill>/SKILL.md`), so a single-level glob or a single symlink of `.agents/skills` would miss it.

## Solution

- When harness = claude, bootstrap checks whether each shippEdd skill resolves under `.claude/skills/`. If any are missing, it offers to install a link hook: a POSIX `sh` script plus a `SessionStart` entry in `.claude/settings.json`, listed in the confirmation gate.
- Ship the hook in the suite (for example `bootstrap/scripts/link-skills.sh`) and model it on the host repo's version, described below.
- Document it in README.md and bootstrap/README.md: "Claude Code: skills must be linked into `.claude/skills/`; bootstrap installs the hook".

## Research

- Banked from GitHub issue #125 (progressEdd/shippEdd) — closed 2026-12-18 at ship of phase 10: the docs-only half landed in PR #139 (README caveat + subtree-add path, CCS-07); this todo is the banked deeper half (the link hook machinery).
- The host repo's `.claude/hooks/link-skills.sh` already solves this:
- It's registered as a `SessionStart` hook in `.claude/settings.json`: `sh "$CLAUDE_PROJECT_DIR/.claude/hooks/link-skills.sh"`.
- It globs both `*/SKILL.md` and `*/*/SKILL.md` under `.agents/skills/` and creates the relative symlink `.claude/skills/<skill> → ../../.agents/skills/<rel>`. The nested shippEdd layout is flattened to `.claude/skills/{bootstrap,define,implement,review,todo,wayfind}`.
- It removes dangling links, skips (with a stderr warning) any name that already points elsewhere or is a real directory, and always exits 0 so it never breaks a session.
- The host repo gitignores `.claude/skills/`, so the links are regenerated on every session start. The links only exist for Claude Code, so tools that read `.agents/` directly (Cursor, Factory, …) never see them.
- Because the link names are flattened, a skill name must be unique across all suites in `.agents/skills/`. A shippEdd skill called `todo` or `review` would collide with a same-named skill from another suite. The hook skips the second one, which only shows up as a stderr warning.

## Decisions

none
