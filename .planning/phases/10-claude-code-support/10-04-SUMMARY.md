---
status: complete
duration: 8m
key-files:
  created: []
  modified:
    - bootstrap/SKILL.md
    - bootstrap/README.md
    - README.md
requirements-completed:
  - CCS-04
  - CCS-07
  - CCS-08
key-decisions:
  - "The surfaced snippet is permission allow rules ONLY — dispatch.sh's claude_rules Bash prefixes (byte-identical: diff of sorted `grep -o \"Bash([^)]*)\"` output is empty) plus the union Edit scope (Edit(<state>/**), Edit(02-worktrees/**)); surfaced, never written — the user applies it by hand (.claude/settings.json / .claude/settings.local.json) or via /permissions (CONTEXT decision 3/4, no SessionStart hook, no link-skills — grep-verified absent)."
  - "Claude-host install is documented as a docs-only alternative subtree prefix (.claude/skills) — the one prefix where the six skills land at the depth Claude Code reads; no discovery machinery shipped (CCS-07, todo 27's banked replacement)."
  - "Final checklist's git-status item read as 'the plan's full change set is exactly the three named files': after the mandated per-task atomic commits the porcelain is empty (clean), and `git diff --name-only 9acd4d9..HEAD` lists exactly bootstrap/SKILL.md, bootstrap/README.md, README.md — no strays."
deviations:
  - "GitHub mirror invocation cwd: the assignment's literal command (`bash .agents/skills/shippEdd/scripts/gh-mirror.sh .planning 10 claude-code-support progress 10-04 <task>`) does not resolve inside the worktree — the worktree is the suite at root (branch agent/10-claude-code-support/master, forked off master), while `.agents/skills/shippEdd/` and `.planning/` exist only in the main checkout (branch progressEdd). The first attempt from the worktree root exited 127 (script not found); the exact command was then run from the main checkout, where it resolves against the shared mirror config — both task progress flips landed on issue #138 (T1 ✓, T2 ✓). Never blocked a task; no files changed by this."
---

# Plan 10-04 Summary: Bootstrap's Claude permission snippet and the honest claude docs

Bootstrap's step 3b now surfaces the Claude permission allow-rules snippet (user-applied by hand or via `/permissions`, never written by any agent), the confirmation gate lists it as a surface line, step 8's scan dispatch passes `--role scan`, bootstrap/README.md's `harness` row documents claude honestly, and the suite README tells Claude Code hosts the `.claude/skills` subtree-install truth — CCS-04/07/08 closed, prose only, 81 selftest checks still green.

## Accomplishments

- **CCS-04 (todo 26):** bootstrap step 3b gained the Claude Code permission paragraph — the full allow-rules snippet with the exact `claude_rules` Bash prefix list (byte-identical to `scripts/dispatch.sh`) plus the union Edit scope (`Edit(<state>/**)`, `Edit(02-worktrees/**)`), canonical syntax (no `Write(...)` rows, repo-root-relative paths), and the hand-apply paths (`.claude/settings.json` committed / `.claude/settings.local.json` gitignored / `/permissions` the sanctioned path) with the never-write law (auto mode blocks agent-side settings writes). The confirmation gate lists it as a `CLAUDE PERMISSIONS   (harness=claude only)` surface line — never a wizard write. Step 8's codebase-scan dispatch now passes `--role scan`, riding 10-03's per-role flags.
- **CCS-08:** bootstrap/README.md's `harness` row now documents claude honestly — prompt-on-stdin verified live on a harness=claude host, `--model` passthrough, per-role `--allowedTools` flags (CCS-03/06), headless runs still needing the user-applied allow rules the gate surfaces, and auto mode blocking agent-side writes; the "Does bootstrap work outside pi?" answer names the surfaced snippet and the hand-apply paths.
- **CCS-07 (todo 27's docs-only replacement):** the suite README's install section states the caveat — Anthropic doesn't support `.agents/skills/`, Claude Code discovers skills only under `.claude/skills/` — and adds the alternative `git subtree add --prefix=.claude/skills …` command, the path-mapping note (read `.claude/skills/…` wherever a skill references `.agents/skills/shippEdd/…`), and the permission-rules pointer. Docs only: no link scripts, no hooks, no discovery machinery.
- Both task verify chains green (`CCS04-OK`, `CCS07-08-OK`), the Bash-rule byte-comparison against `claude_rules` is empty, `bash scripts/auto-selftest.sh` ends `SELFTEST PASSED (81 checks)`, and the full change set is exactly the plan's three files.

## Task commits

1. **Surface the Claude permission snippet in bootstrap's step 3b, confirmation gate, and step 8 scan dispatch** — `84da99a` feat(10-04): bootstrap step 3b surfaces the Claude permission allow-rules snippet, gate lists it as surface, step 8 scan gains --role scan (CCS-04, todo 26)
2. **Document the claude row honestly in bootstrap/README.md and the Claude-host install path in the suite README** — `8bc70b3` docs(10-04): honest claude row in bootstrap/README.md's config reference and the Claude-host .claude/skills subtree install path in the suite README (CCS-08/07, todos 26-27)

## Files created/modified

- `bootstrap/SKILL.md` — step 3b's Claude Code permission paragraph with the snippet (json fence), the confirmation gate's CLAUDE PERMISSIONS surface block, step 8's `--role scan` on the scan dispatch
- `bootstrap/README.md` — the `harness` row's honest claude segment, plus the surfaced-snippet sentence appended to the "Does bootstrap work outside pi?" answer
- `README.md` — the Claude Code caveat and per-harness install sentence, the `### Add (Claude Code hosts)` subtree command with its mapping-and-permissions note

## Decisions & deviations

Decisions are the plan's own, locked by CONTEXT: the snippet carries permission allow rules only (decision 3 — no SessionStart hook, no link-skills.sh, no discovery machinery; grep-verified absent from all three files), its rule list is exactly `claude_rules`' prefixes plus the union Edit scope with repo-root-relative specifiers, and the Claude-host subtree prefix is `.claude/skills` — the only depth Claude Code reads. One deviation, recorded in the frontmatter: the mirror command's cwd — it doesn't resolve inside the worktree (suite at root; `.agents/skills/shippEdd/` and `.planning` live only in the main checkout on branch progressEdd), so the exact command was run from the main checkout; both progress flips landed on issue #138 and nothing was blocked. No task deviated from its spec.

## Next phase readiness

Phase 10's full plan set (10-01..10-04, waves 1–3) is now executed on `agent/10-claude-code-support/master`: the shippedd branch-tree rooting (CCS-01/02), the per-role claude dispatch permissions and denial recovery (CCS-03/05/06), and this plan's user-facing half (CCS-04/07/08) — the phase's 3 GitHub requirements rows all delivered, prose-only changes riding the standing `SELFTEST PASSED (81 checks)` gate. Ready for the orchestrator's merge-back of the agent branch into `master` and review's independent verification pass; todo 26 can graduate at review's ship sweep and todo 27 stays banked (its docs-only replacement shipped as CCS-07).
