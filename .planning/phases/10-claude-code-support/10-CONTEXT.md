# Phase 10-claude-code-support Context

**Gathered:** 2026-12-17 — via `/skill:todo` promote — todos 25–27 were banked mid-work (26–27 from open GitHub issues #124/#125), not grilled; their Research and Decisions below are pre-settled input

**GitHub parent:** #126

**Landing branch:** master

**Todos:** 25–26

## Goal

Deliver the 2 promoted todos (25–26) — root all shippEdd work in a `shippedd/phase` branch tree and give headless `claude -p` dispatch working permissions (plus `--model` passthrough) — and close the Claude Code skills-discovery gap docs-only: the README's Claude-host install path says Anthropic doesn't support `.agents/skills/` and shows the alternative git-subtree-add command. A harness=claude host repo actually runs the suite, with the suite's work rooted in its own branch tree.

## Decisions

| # | Question | Decision | Why | Issue |
|---|-----------------------------------|-------------------|---------------------------|
| 1 | Todo 25 — shippedd-phase-branches | Root all shippEdd work in a shippEdd branch tree — phases get subbranches (shippedd/phase) instead of agent-named branches | promoted todo 25 (low), captured 2026-12-17 | #127 |
| 2 | Todo 26 — claude-headless-permissions | Headless `claude -p` dispatch runs in default permission mode, so every write and unlisted Bash call is denied — the permission fix lands in shippEdd (bootstrap and/or dispatch), not hand-patched per host repo | promoted todo 26 (high), captured 2026-12-17 | #128 |
| 3 | Todo 27 — claude-skills-discovery | Dropped from phase 10 at grilling: shippEdd ships no link-skills.sh and no SessionStart hook (the host repo's hook was copied from another project — unrelated to shippEdd); the discovery gap closes docs-only — the README states Claude Code doesn't support `.agents/skills/` and shows the alternative git-subtree-add command for Claude hosts; the surfaced bootstrap snippet carries permission rules only; todo 27 stays banked in `todos/pending/`, unlinked from this phase | User's call in grilling (Q6) — "we don't need the link skill.sh, it's unrelated, just a copied output from another"; "the readme just updates to say … run this command instead for the git subtree add" | #129 |
| 4 | Todo 26 — permission fix shape | Combine: dispatch passes per-role permission flags (the only headless-safe wiring), bootstrap surfaces a ready-to-apply allow-rules block in its confirmation gate for the user to apply by hand or via `/permissions` — never an agent-side settings write — and a detected denial flips the run's marker to `.failed` with the reason instead of orphaning `.running` | User's call in grilling (Q1: 1); the live auto-mode evidence (second occurrence, banked in todo 26) killed agent-side settings writes | #130 |
| 5 | Todo 25 — legacy agent/* branches | Leave the existing agent/06…09 remote branches as-is — the user renames/updates them by hand | User's call in grilling (Q3: 1) — "leave it as is I'll update it myself" | #131 |
| 6 | Todo 25 — shippEdd branch-tree topology | Run-kind namespaces, phase-suffixed: research dispatches work on `shippEdd/research/phase-<NN>-<slug>`; a phase's implementation steps work on `shippEdd/implement/phase-<NN>-<slug>` — forked from the landing branch, shared sequentially by the phase's plans, merged back once at phase end (todo 14's one-branch/one-PR law holds); no third `step` namespace, no target suffix; worktrees mirror their branch paths and are removed at merge-back | User's call in grilling (Q2) — identity lives in the branch tree by run kind, not in worktree folder names or agent/… prefixes; stevedore's 02-worktrees showed both dupe shapes (agent/… nesting + flat phase-named debris) | #132 |
| 7 | Todo 26 — `--model` passthrough | Folded into phase 10: the claude mapping gains pi's own mechanism — `runner=(claude -p ${model[@]+"${model[@]}"})` at dispatch.sh:110 — in the same case block decision 4 rewrites for per-role permission flags; the model chain (`.pi/planning.json` `models.<role>` → skill `--model` → runner) is repo-verified by `10-RESEARCH.md` | User's call in grilling (Q4: 1) — one-line adjacency in the same dispatch.sh rewrite, research-confirmed | #133 |
| 8 | Run-kind admission rule | Kinds exist only where actually needed: research + implement today (the only two any shippEdd project has ever needed); verifier and codebase-scan stay root-runners (no commits, no repo-source writes — isolation buys nothing); a new kind is minted only when a dispatched run demonstrates a real need for branch isolation, never speculatively for uniformity | User's call in grilling (Q5) — "only add it if it actually needs it; all the projects I've used shippEdd on only had the research and implementation" | #134 |

## Constraints

- No shippEdd headless run may rely on writing `.claude/settings.json` (or any permission-controlling file) on harness=claude — Claude Code auto mode categorically blocks agent-side writes there (live evidence 2026-12-17, second occurrence banked in todo 26); permission wiring must ride dispatch flags or user-applied rules
- All suite-minted run branches live under `shippEdd/<run-kind>/phase-<NN>-<slug>` (`research/` · `implement/`) — never `agent/…`, never a target suffix; one implement branch per phase, one PR (todo 14)

## Open questions

- none — research ran (`10-RESEARCH.md`, 2026-12-17); residual plan-time facts live in its Risks: exact claude permission-flag spelling (`--permission-mode`/`--allowedTools` — no claude CLI on this machine to pin from `--help`), codex model-flag spelling (`codex exec --help`), `Edit()` path-root semantics, omp entirely undocumented

## Banked research

Pre-settled input carried verbatim from the promoted todos — define reads it; it is not a new question battery.

### Todo 25 — shippedd-phase-branches

- Mint points: `dispatch-plan.sh:54` — `agent="agent/$slug_dir/$target"`; `merge-back.sh:22` — `agent="agent/$nn-$slug/$target"` (one executor branch per phase, forked from the landing branch).
- Today's landing branch comes from CONTEXT's `**Landing branch:**` line, default `master` — one branch, one PR per phase (todo 14 / phase 08); dispatch refuses mixed-target phases.
- Verified git constraint: a branch literally named `shippEdd` **cannot coexist** with `shippEdd/*` subbranches — `fatal: cannot lock ref 'refs/heads/shippEdd/phase-01': 'refs/heads/shippEdd' exists`. The tree needs a layout like trunk + `shippEdd/phase-…` subbranches only, or `shippEdd/<trunk>` + `shippEdd/phase-…`.
- Worktree mode keeps one worktree per target under `02-worktrees/<target>`; branch mode (DISP-04) switches the main checkout onto the agent branch — both consume the `agent/…` name.
- Existing remotes: `agent/06-github-mirror/master`, `agent/07-suite-refinements/{master,progressEdd}`, `agent/08-suite-polish-sweep/master`, `agent/09-suite-gap-fixes/master` — old naming stays readable; decide at plan time whether history is left as-is.

Decisions:
- All shippEdd work lands in a `shippEdd` branch tree, not under `agent/…` names.
- Phases (and their work) get subbranches of that tree — the `shippedd/phase` shape.

### Todo 26 — claude-headless-permissions

- Banked from open GitHub issue #124 (progressEdd/shippEdd).
- scripts/dispatch.sh:110: claude) runner=(claude -p) ;;  # experimental (decision 18): prompt on stdin — banked, unverified here.
- The scan session transcript showed permissionMode: default. There were no allow rules in the host .claude/settings.json, which only held the SessionStart hook, and no user-level ~/.claude/settings.json.
- Recovery that worked: the denied Write tool calls in the session JSONL (~/.claude/projects/<encoded-repo>/<session>.jsonl) carry the full drafted content, which can be extracted and written by hand.
- acceptEdits set as permissions.defaultMode in settings would also apply to the user's interactive sessions. Keeping it in .claude/settings.local.json limits it to one user, or pass it as a dispatch flag instead.
- The permission-rule syntax above hasn't been checked against the current Claude Code permissions docs yet.
- Update — second live occurrence (2026-12-17, an executor wave on the same host repo): a headless executor tried to remediate by writing its own allow rules and was **blocked by Claude Code auto mode** ("Blocked by auto mode · /permissions to review · Auto mode: [Unauthorized Access]" — https://code.claude.com/docs/s/claude-code-auto-mode). No headless shippEdd run can write its own permission rules — bootstrap-surfaced rules must be user-applied (or set via /permissions), and/or carried as per-run dispatch flags.
- The blocked write's drafted rule set uses current Claude Code syntax (`Bash(<cmd>:*)`, `Edit/Write(/abs-path)` — correcting the guess above): git, mv, cp, mkdir, mktemp, printf, python3, grep, test, find, ls, cat, head, tail, `Bash(bash .agents/skills/shippEdd/scripts/gh-mirror.sh:*)`, `Edit/Write` limited to `/02-worktrees/**` and `/.planning/**`.
- Root settings govern worktree runs (executor spawns from the repo root, dispatch.sh:95); committed settings bind the branch, `.claude/settings.local.json` is the gitignored per-user alternative.
- `--model` is dropped on the claude harness (dispatch.sh:110: `runner=(claude -p)`) — headless runs use the account default model, not the configured one; pi's mapping passes `${model[@]}`, the claude mapping needs the same treatment.

Decisions:
- The fix belongs in shippEdd (bootstrap and/or dispatch), not hand-patched in each host repo's vendored copy.

### Todo 27 — claude-skills-discovery

- Banked from open GitHub issue #125 (progressEdd/shippEdd).
- The host repo's `.claude/hooks/link-skills.sh` already solves this:
- It's registered as a `SessionStart` hook in `.claude/settings.json`: `sh "$CLAUDE_PROJECT_DIR/.claude/hooks/link-skills.sh"`.
- It globs both `*/SKILL.md` and `*/*/SKILL.md` under `.agents/skills/` and creates the relative symlink `.claude/skills/<skill> → ../../.agents/skills/<rel>`. The nested shippEdd layout is flattened to `.claude/skills/{bootstrap,define,implement,review,todo,wayfind}`.
- It removes dangling links, skips (with a stderr warning) any name that already points elsewhere or is a real directory, and always exits 0 so it never breaks a session.
- The host repo gitignores `.claude/skills/`, so the links are regenerated on every session start. The links only exist for Claude Code, so tools that read `.agents/` directly (Cursor, Factory, …) never see them.
- Because the link names are flattened, a skill name must be unique across all suites in `.agents/skills/`. A shippEdd skill called `todo` or `review` would collide with a same-named skill from another suite. The hook skips the second one, which only shows up as a stderr warning.

Decisions:
- none
