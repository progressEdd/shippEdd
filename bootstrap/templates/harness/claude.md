# shippEdd harness instructions — claude (Claude Code)

Read-and-render source for the bootstrap wizard (todo 30, HAR-01..03): when the chosen harness is `claude`, the wizard reads this file and follows it — its snippets and gate lines render verbatim into the conversation for hand-paste (CCS-04: permission rules, settings entries, and hook snippets are surfaced, never agent-written; a bare path pointer surfaces nothing). The generic wizard flow in `bootstrap/SKILL.md` (personas wiring via `scripts/wire-agents.sh`) runs first; this file is the claude-specific follow-up. It is never scaffolded into a state dir — read-on-demand family, like the phase templates and `todos/PENDING-TODO.md` (HAR-05).

## Claude Code harness — permission rules (todo 26, CCS-04; surfaced, never written)

Headless `claude -p` runs start in the default permission mode — without allow rules every write and unlisted Bash call is denied mid-run, and Claude Code auto mode blocks a run from writing its own permission rules (live evidence, todo 26 — no shippEdd headless run may ever write them). shippEdd passes per-role `--allowedTools` flags at dispatch (dispatch.sh, CCS-03); this snippet is the user-applied project layer — the union of the run scopes. Show it, and tell the user to apply it by hand into `.claude/settings.json` (committed, binds everyone on the branch) or `.claude/settings.local.json` (gitignored, per-user), or review and save it via `/permissions` — the sanctioned path. Never write it yourself. Rules follow the canonical syntax: `Bash(<cmd>:*)` prefixes; `Edit(path)` covers every file-editing tool — no `Write(...)` rows; paths repo-root-relative (dispatch spawns runs from the repo root). Resolve `<state>` to the chosen state dir and `02-worktrees` to the runs worktrees folder before showing it:

```json
{
  "permissions": {
    "allow": [
      "Bash(git:*)", "Bash(mv:*)", "Bash(cp:*)", "Bash(mkdir:*)", "Bash(mktemp:*)",
      "Bash(printf:*)", "Bash(echo:*)", "Bash(python3:*)", "Bash(grep:*)", "Bash(sed:*)",
      "Bash(awk:*)", "Bash(wc:*)", "Bash(test:*)", "Bash(find:*)", "Bash(ls:*)",
      "Bash(cat:*)", "Bash(head:*)", "Bash(tail:*)", "Bash(cd:*)", "Bash(kill -0:*)",
      "Bash(bash -n:*)",
      "Bash(bash .agents/skills/shippEdd/scripts/state-dir.sh:*)",
      "Bash(bash .agents/skills/shippEdd/scripts/runs-dir.sh:*)",
      "Bash(bash .agents/skills/shippEdd/scripts/gh-mirror.sh:*)",
      "Edit(<state>/**)",
      "Edit(02-worktrees/**)"
    ]
  }
}
```

## Claude Code harness — skills discovery (todo 27, WIZ-05/06)

Claude Code never reads the harness-shared `.agents/skills/` tree — it discovers skills only under `.claude/skills/`, so without wiring the `/skill:` verbs are invisible to a Claude Code session. Check the suite's skills resolve there: every skill folder under `.agents/skills/shippEdd/` (bootstrap, define, implement, review, todo, wayfind) must have its `.claude/skills/<name>` link present and resolving. When any is missing, close the gap with three gate lines — the script run and the gitignore are normal wizard writes, the settings entry never is:

- **Run** the suite-shipped linker once, from the repo root, so the links exist the moment setup ends — it mirrors both `.agents/skills/<skill>/` and `.agents/skills/<pack>/<skill>/` layouts into `.claude/skills/<skill>` symlinks, drops dangling links, skips name collisions with a stderr warning, and always exits 0:

  ```bash
  sh .agents/skills/shippEdd/bootstrap/scripts/link-skills.sh
  ```

- **Gitignore**: when `.claude/skills/` is inside the repo and not already gitignored, append it to `.gitignore` — the links regenerate on every session start and are never committed.
- **Surface the SessionStart entry** — the user-applied half, exactly like the permission snippet (CCS-04: Claude Code auto mode blocks agent-side settings writes; no shippEdd run may ever write them). Show it, tell the user to paste it into `.claude/settings.json` by hand and restart the session so the hook fires on every future session, and never write it yourself:

  ```json
  {
    "hooks": {
      "SessionStart": [
        {
          "type": "command",
          "command": "sh \"$CLAUDE_PROJECT_DIR/.agents/skills/shippEdd/bootstrap/scripts/link-skills.sh\""
        }
      ]
    }
  }
  ```

When all the links already resolve, the discovery wiring is live (a registered hook or an earlier wizard run) — skip all three lines; reruns stay quiet and idempotent.

## Gate lines — render into the confirmation gate, between PERSONAS and CONFIG

```text
  CLAUDE PERMISSIONS   (harness=claude only)
    surface  the permission allow-rules snippet — user-applied by hand (.claude/settings.json or .claude/settings.local.json) or via /permissions; never written by this wizard
  CLAUDE SKILLS   (harness=claude only, links missing under .claude/skills/)
    run      sh .agents/skills/shippEdd/bootstrap/scripts/link-skills.sh — the suite's skills resolve under .claude/skills/ the moment setup ends
    append   .gitignore — .claude/skills (regenerated links; only when not already ignored)
    surface  the SessionStart entry — user-applied by hand into .claude/settings.json, then restart the session; never written by this wizard
```
