---
name: claude-headless-permissions
captured: 2026-12-17
what: "Headless `claude -p` dispatch runs in default permission mode, so every write and unlisted Bash call is denied"
severity: high
context: "First codebase-scan on a harness=claude repo finished exploring but wrote nothing — all four .planning/codebase/*.md writes denied"
files:
  - scripts/dispatch.sh:95-110
  - bootstrap/SKILL.md
  - bootstrap/README.md
---

## Problem

`dispatch.sh` maps `harness: claude` to `runner=(claude -p)` with no permission flags. The run starts in `permissionMode: default`. A headless session can't show an approval prompt, so any tool call not already allowed is denied. Bootstrap wires the personas and writes `"harness": "claude"` but does nothing about permissions, so a fresh repo has no allow rules at all.

What the first codebase-scan run hit (taken from its session transcript):

- `Write` to `.planning/codebase/{stack,architecture,conventions,testing}.md` was denied twice per file ("Claude requested permissions to write to … but you haven't granted it yet"). The map stayed empty and the run ended `## MAP BLOCKED`.
- `bash scripts/state-dir.sh` and `bash scripts/runs-dir.sh home` were denied, so it couldn't resolve its own paths through the suite's helpers.
- `kill -0 <pid>` and `mv <runs>/codebase-scan.running …failed` were denied, so it couldn't flip its own marker. The `.running` marker was orphaned and had to be renamed by hand.
- `cd … && git …` and commands containing `$VAR` were blocked by Claude Code's checks on compound commands. The scan worked around these, so they didn't matter.

Executor runs (`/skill:implement`) will hit this harder: they edit files across their worktree and run `git add` and `git commit`.

## Solution

Pick one of these, or combine them:

1. **Bootstrap writes allow rules** when harness = claude. It adds a `permissions.allow` block to the host's `.claude/settings.json` (merged, repair-never-overwrite) and lists it in the confirmation gate. Minimum set for researcher, planner and scan runs:
   ```json
   "permissions": {
     "allow": [
       "Edit(/.planning/**)",
       "Bash(bash .agents/skills/shippEdd/scripts/*)",
       "Bash(kill -0 *)",
       "Bash(mv 02-worktrees/**)"
     ]
   }
   ```
   (Edit rules also cover Write. A leading / is relative to the project root. Use the resolved state dir and runs dir, not these literal paths.)
2. dispatch.sh passes flags per role, for example claude -p --permission-mode acceptEdits and/or --allowedTools "<list>". Scan and researcher runs get only state-dir writes; executors get worktree edits plus git add/git commit and the plan's verify commands.
3. Fail loudly. dispatch, or the run's own prompt, detects a permission denial and flips the marker to .failed with the reason, instead of orphaning .running.

Also document the claude row in bootstrap/README.md's Configuration reference: "experimental — requires permission rules, see …".

## Research

- Banked from open GitHub issue #124 (progressEdd/shippEdd).
- scripts/dispatch.sh:110: claude) runner=(claude -p) ;;  # experimental (decision 18): prompt on stdin — banked, unverified here.
- The scan session transcript showed permissionMode: default. There were no allow rules in the host .claude/settings.json, which only held the SessionStart hook, and no user-level ~/.claude/settings.json.
- Recovery that worked: the denied Write tool calls in the session JSONL (~/.claude/projects/<encoded-repo>/<session>.jsonl) carry the full drafted content, which can be extracted and written by hand.
- acceptEdits set as permissions.defaultMode in settings would also apply to the user's interactive sessions. Keeping it in .claude/settings.local.json limits it to one user, or pass it as a dispatch flag instead.
- The permission-rule syntax above hasn't been checked against the current Claude Code permissions docs yet.

Update — second live occurrence (2026-12-17, an executor wave on the same host repo): the run tried to remediate by writing its own allow rules, and hit a new layer — auto mode.

- A headless executor (`claude -p`, spawned from the repo root by dispatch.sh's `cd "$root"` — dispatch.sh:95) enumerated the commands its plans' verify steps need and attempted `Write(.claude/settings.json)` to add the allow rules itself: **blocked by Claude Code auto mode** — "Blocked by auto mode · /permissions to review · Auto mode: [Unauthorized Access]" (https://code.claude.com/docs/s/claude-code-auto-mode). An agent run cannot grant itself permissions: headless writes to permission-controlling files are categorically denied, and the sanctioned path is the user reviewing rules via `/permissions`.
- Consequence for the fix's shape: no shippEdd headless run (researcher, planner, executor, verifier, scan) can write its own permission rules — rules must be surfaced by bootstrap for the user to apply (or set via /permissions), and/or carried as per-run dispatch flags; "bootstrap writes allow rules" as an agent-side write is dead on harness=claude.
- The blocked write's drafted rule set (its syntax is current Claude Code — `Bash(<cmd>:*)` prefixes, `Edit/Write(/abs-path)` — correcting the `Bash(bash …/*)` guess above): git, mv, cp, mkdir, mktemp, printf, python3, grep, test, find, ls, cat, head, tail, `Bash(bash .agents/skills/shippEdd/scripts/gh-mirror.sh:*)`, with `Edit/Write` limited to `/02-worktrees/**` and `/.planning/**` — the commands the plans' verify steps actually run, plus git, mv (marker flips), and gh-mirror.sh.
- Root settings govern worktree runs: the executor runs `claude -p` from the main repo root, so the root `.claude/settings.json` applies even when the work happens under `02-worktrees/`; a committed settings file binds everyone on the branch, while `.claude/settings.local.json` (gitignored) is the per-user alternative.
- `--model` is dropped on the claude harness: `runner=(claude -p)` (dispatch.sh:110) passes no model, so headless runs use the account's default model, not the configured one (pi's mapping passes `${model[@]}`; the claude mapping needs the same treatment).
- Auto-mode context from the 2026-12 web (secondary sources, not yet checked against official docs): auto mode is a Claude Code permission mode (`claude --enable-auto-mode`, Shift+Tab to cycle; org setting on desktop); `"auto"` in a project's `.claude/settings.json` is ignored on purpose — a downloaded repo cannot switch auto mode on for the user; in headless auto mode the classifier still runs but cannot prompt without a TTY, and unattended guidance is an explicit allow list — https://claude.com/resources/articles/auto-mode, https://joeyyu23.github.io/claude-code-handbook/en/book1-getting-started/06-auto-mode-and-permissions, https://gautamkhorana.com/blog/claude-code-permissions-auto-mode-guide/

## Decisions

- The fix belongs in shippEdd (bootstrap and/or dispatch), not hand-patched in each host repo's vendored copy.
