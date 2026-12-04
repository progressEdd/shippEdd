---
status: complete
duration: 6min
key-files:
  created:
    - scripts/readout.sh
  modified:
    - scripts/dispatch.sh
    - wayfind/SKILL.md
    - wayfind/README.md
    - scripts/auto-selftest.sh
    - define/README.md
    - review/README.md
    - implement/README.md
requirements-completed:
  - todo 20 (decisions 6+8) — `scripts/readout.sh`, the readout engine: renders one dispatched run in the pi subagent display's shape — task line (first `You are …` line of the prompt with `## Task`/`## Assignment` and first-non-blank fallbacks, clipped to 120), rolling tool-call arrow log (last 10 shown, `… N earlier tool calls` above; bash/read/write/grep/find/edit/ls render shapes), and the `N turns ↑in ↓out R/W cache $cost ctx:model` footer — from pi's JSONL event stream (`tool_execution_start` + assistant `message_end` events); a text-mode log (no `{"type":"session"}` header) renders the universal floor: task line only, never an error
  - todo 20 (decision 8) — `dispatch.sh --status` appends the readout block under every liveness line via `bash "$here/readout.sh" "$(dirname "$marker")" "$id" 2>/dev/null || true` (guarded — a readout failure never breaks the scan; dirname serves flat phase run dirs and per-plan subdirs alike); the liveness line itself is untouched, and the marker/log/PID contract is unchanged
  - todo 20 — wayfind's SKILL step-1 item 1 and README "What it does" run-board sentence document the live readout under each `--status` run line
  - todo 20 — selftest case 22 proves the readout end-to-end through `dispatch.sh --status` (task line, `grep /harness/ in scripts/dispatch.sh` tool log, `1 turn ↑273k ↓12k R9.5M $0.1200 ctx:264k zai/glm-5.3` footer) plus the text-mode floor via `readout.sh` direct; `define`/`review`/`implement` READMEs' `--status` lines carry the readout description with the `todo 20` marker
key-decisions:
  - "Plan text applied verbatim: `scripts/readout.sh` byte-exact from the plan's code block (Task 1); the dispatch.sh readout call, header-comment lines, and both wayfind replacements byte-exact (Task 2); the case-22 block, its header-comment extension, and all three README one-liners byte-exact (Task 3, modulo the single deviation below)"
  - "Footer recipe kept exactly pi's own subagent-extension semantics per the plan note: one turn per assistant `message_end`; usage input/output/cacheRead/cacheWrite summed; cost summed from `usage.cost.total`; `ctx` = the LATEST assistant message's `usage.totalTokens` (assigned, not summed); model = the first assistant message's `model` — an approximation, pi-specific by design, other harnesses degrade to the floor"
  - "Acceptance criteria demonstrated beyond the verify greps: 12-call log renders `… 2 earlier tool calls` + last 10 (the collapse), a non-JSON line inside a JSONL log is skipped silently, a ghost marker with no log/prompt renders `task: (no prompt file)` without failing the scan (exit 0), and a per-plan subdir marker gets its task line via `$(dirname \"$marker\")`"
  - "GitHub mirror progress posted for all three tasks as the assignment's literal command from the main checkout (`bash .agents/skills/shippEdd/scripts/gh-mirror.sh .planning 08 suite-polish-sweep progress 08-07 <n>` — the path is the installed skill; the worktree holds the suite at root with no `.agents/` prefix and no `.planning`): [08-07] T1–T3 ✓ on issue #103, each exit 0, no mirror failures"
  - "Selftest gate guarded the shared machinery after all edits: `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (74 checks)`, 22 cases (was 21/70), case 22's four checks all ok"
deviations:
  - "Task 2, `wayfind/SKILL.md`: the plan's action text and its own verify block contradict — the action's replacement clause writes `the live readout under each (todo 20)`, but the verify greps (fixed-string, unadjustable) for the contiguous `live readout (todo 20)`, which the action text can never produce. Minimum deviation keeping every word of the replacement: repositioned only the marker — `the live readout (todo 20) under each: the run's task, …` — so both the action's content and the verify's literal match hold. One file, one line, no other text changed"
---

# Plan 08-07 Summary: dispatch --status prints the universal live readout

`dispatch.sh --status` now shows each dispatched run the way pi's subagent display does: the liveness line is unchanged, and under it `scripts/readout.sh` renders the task line, the rolling tool-call arrow log, and the turns/tokens/cache/$/ctx/model footer for every harness whose log can carry them — pi's JSONL stream via 08-06's `--mode json -p` spawn, and the task-line-only universal floor for everyone else.

## Accomplishments

- `scripts/readout.sh` (new, executable, pure bash/awk — the jq-free law) renders one run's live readout from pi's JSONL event stream: `tool_execution_start` events become `→ bash $ …` / `→ read …` / `→ grep /…/ in …` lines (last 10, with `… N earlier tool calls` above), assistant `message_end` events accumulate the footer — `1 turn ↑273k ↓12k R9.5M $0.1200 ctx:264k zai/glm-5.3` shape. Unreadable input, a missing log, or a text-mode log never errors: the floor (task line only) is the worst case, by design
- `dispatch.sh --status` appends the readout under every marker's liveness line, guarded with `|| true` so a readout failure can never break the scan; `$(dirname "$marker")` makes it work for flat phase run dirs and per-plan subdirs alike. The header comment names the new block
- wayfind's SKILL and README, and the define/review/implement READMEs, document the readout with the `todo 20` marker
- selftest case 22 proves the whole law end-to-end through `dispatch.sh --status` (task line, tool log, footer) plus the text-mode floor via a direct `readout.sh` call — suite at 22 cases, `SELFTEST PASSED (74 checks)`

## Task commits

1. **Task 1: create scripts/readout.sh — the readout engine** — `8c7232b` feat(08-07): scripts/readout.sh — the universal live readout engine (todo 20, decisions 6+8)
2. **Task 2: dispatch.sh --status renders the readout; wayfind names it** — `6440b5d` feat(08-07): dispatch --status appends the live readout per run; wayfind documents it (todo 20, decision 8)
3. **Task 3: selftest case 22 + the three skill READMEs' --status lines** — `65945f7` feat(08-07): selftest case 22 proves the --status live readout; skill READMEs document it (todo 20)

## Files created/modified

- `scripts/readout.sh` — (created) the readout engine: task line + rolling tool-call log + usage footer from pi's JSONL events; universal floor for text-mode logs
- `scripts/dispatch.sh` — `--status` appends the readout block per marker (guarded); header comment names it
- `wayfind/SKILL.md` — step 1 item 1 documents the live readout under each `--status` marker line
- `wayfind/README.md` — the run-board sentence names the readout (task, tool-call log, footer — todo 20)
- `scripts/auto-selftest.sh` — header comment extended with case 22; case 22 proves the readout through `--status` and the text-mode floor
- `define/README.md` / `review/README.md` / `implement/README.md` — the `--status` one-liners carry the readout description (todo 20)

## Decisions & deviations

Plan text applied verbatim throughout; the footer mirrors pi's own subagent-extension semantics exactly (per the plan's recipe note: ctx assigned from the latest assistant message's totalTokens, model from the first). Acceptance criteria were demonstrated beyond the verify greps: the 10-call collapse with the `… N earlier tool calls` line, non-JSON lines skipped inside a JSONL log, the ghost-marker (no log/prompt) floor without scan failure, and the per-plan-subdir readout via `$(dirname "$marker")`. Mirror progress for T1–T3 landed on issue #103 via the assignment's literal installed-skill path from the main checkout (the worktree has no `.agents/` prefix and no `.planning`), each exit 0.

One deviation (see frontmatter): Task 2's `wayfind/SKILL.md` clause — the plan's action text (`the live readout under each (todo 20)`) cannot satisfy the plan's own fixed-string verify (`live readout (todo 20)`); the marker was repositioned to `(todo 20)` directly after "live readout" with every other word kept, satisfying both. Nothing else differed.

## Next phase readiness

The worktree is clean with three atomic `feat(08-07)` commits on `agent/08-suite-polish-sweep/master`, ready for the orchestrator's merge-back to master. 08-08 (the tilde display law, the last wave of the phase) can fork from master after this lands — its target surface, the readout's `→ ↑ ↓ …` rendering, now exists in exactly one engine (`scripts/readout.sh`) plus the case-22 fixture pinning the current event names.
