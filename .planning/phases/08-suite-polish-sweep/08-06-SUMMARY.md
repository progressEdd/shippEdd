---
status: complete
duration: 25min
key-files:
  created: []
  modified:
    - scripts/runs-dir.sh
    - scripts/dispatch.sh
    - bootstrap/README.md
    - scripts/auto-selftest.sh
requirements-completed:
  - todo 21 (decision 7) — `runs-dir.sh` grows a `harness` query: absent key = documented default `pi`; a present-but-corrupt config (no braces, or brace imbalance) fails LOUD on this query only (`refuses to guess`, exit 1), while every other query keeps its documented absent-means-default silence
  - todo 21 (decision 7) — `dispatch.sh` resolves the harness via `runs-dir.sh harness` and maps each to a headless invocation keeping the one contract: prompt on stdin, log at `<runs>/<id>.log`, PID in `<id>.running`, markers flipped by the run itself; pi is verified live and spawns as `pi --mode json -p` (JSONL event stream on stdout — the groundwork for 08-07's `--status` live readout), with `--model` threading to pi only
  - todo 21 (decision 18) — claude (`claude -p`), codex (`codex exec -`), omp (`omp -p`) ship as clearly-marked EXPERIMENTAL best-hypothesis invocations: a missing binary is a loud receipt (exit 1) naming the hand-run command and the marker flip — never a silent pi fallback; opencode/hermes/cursor/gemini/github-copilot/custom have no headless verb and are refused loudly; unknown harness values are refused loudly
  - todo 21 — `SHIPPEDD_EXECUTOR_CMD` stays and WINS over the config harness (split on spaces; `--model` ignored in this mode); the `--status` path is untouched (markers only, never resolves the harness)
  - todo 21 — `bootstrap/README.md`'s Configuration reference gains the `harness` row (default `pi`; pi/claude/codex/omp statuses marked honestly, experimental unverified); selftest case 21 proves the whole law
key-decisions:
  - "Plan text applied verbatim throughout: the runs-dir.sh usage line, `harness_cfg()`, and the `harness)` case arm byte-exact (Task 1); the dispatch.sh header rewrite and the full spawn-block replacement byte-exact (Task 2); the README row byte-exact and the case-21 block plus its header-comment extension byte-exact (Task 3)"
  - "The pipefail deviation (see deviations) was committed as its own atomic `fix(08-06)` commit (861ed52) rather than folded into Task 3's files — the git contract commits exactly a task's files, and the fix lives in Task 1's file"
  - "GitHub mirror progress posted for all three tasks ([08-06] T1–T3 ✓ on issue #102) via the installed-skill path from the main checkout — the worktree holds the suite at root and has no `.planning`, so worktree-relative invocations report mirror: off (the form 08-02…08-05 established); no mirror failures"
  - "Selftest gate guarded the shared machinery after all edits: `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (70 checks)`, 21 cases, case 21's six checks all ok"
deviations:
  - "Task 1, scripts/runs-dir.sh corrupt-config guard: the plan's verbatim brace-count pipelines (`o=\"$(grep -o '{' … | wc -l)\"`) die silently under `set -euo pipefail` — grep exits 1 on a brace-less file, pipefail propagates it through wc, and set -e kills the script at the assignment, before the loud message prints (exit 1, empty output). Discovered by case 21's corrupt-config check (out empty, message absent). Minimum fix, everything else verbatim: `|| true` on each count pipeline so the guard reaches its own loud `refuses to guess` exit; verified loud for both corrupt shapes (brace-less and brace-imbalanced)"
  - "Mirror hook path: the assignment's `bash .agents/skills/shippEdd/scripts/gh-mirror.sh …` resolves to nothing inside the worktree (suite at root, no `.agents/` prefix) — invoked as `scripts/gh-mirror.sh` from the worktree (mirror: off, no .planning there) and then, matching the 08-02…08-05 form, via the installed-skill path from the main checkout where the mirror is on; T1/T2 posts landed after T3's (all three on issue #102, each labeled) — cosmetic ordering only"
---

# Plan 08-06 Summary: Harness-headless dispatch

The executor spawn is now a first-class `harness` key: `runs-dir.sh harness` resolves it (absent = pi, corrupt config = loud), and `dispatch.sh` maps every harness to one unchanged headless contract — pi verified live in JSON mode (`--mode json -p`, the JSONL stream 08-07's `--status` will read), claude/codex/omp as honest experimental best-hypotheses whose failure is a loud hand-run receipt, and every unmapped or unknown token refused by name.

## Accomplishments

- **The harness query (todo 21, decision 7).** `scripts/runs-dir.sh` grows `harness_cfg()` (top-level flat key, the phase-07 jq-free reader shape) and a `harness)` case arm: absent key prints the documented default `pi`; a present-but-corrupt config makes this one query fail loud (`runs-dir: <state>/config.json exists but is unreadable or not JSON — the harness query refuses to guess`, exit 1) — the gh-mirror law, guarding only this query, leaving the other queries' absent-means-default silence untouched. The usage header and the `*)` want-list name the new query.
- **Harness resolution + JSON-mode pi spawn in dispatch (todo 21, decisions 7+18).** `scripts/dispatch.sh`'s spawn block now resolves `harness="$(runs-dir.sh harness)"` and maps: **pi** → `pi --mode json -p` (+ `--model` when passed) — verified live, JSON events for 08-07's live readout; **claude** → `claude -p`, **codex** → `codex exec -`, **omp** → `omp -p` — experimental banked hypotheses; opencode/hermes/cursor/gemini/github-copilot/custom → `error: … has no headless dispatch mapping`, exit 1; unknown values → `error: unknown harness '<v>'`, exit 1. A non-pi runner missing from PATH is a loud receipt (exit 1) naming the exact hand-run command and marker flip — never a hang, never a silent pi fallback. Every spawn keeps the contract: prompt on stdin, log at `<runs>/<id>.log`, PID in `<id>.running`, markers flipped by the run; `nohup pi --print` is gone. `SHIPPEDD_EXECUTOR_CMD` still wholly replaces the executor and WINS over the config (selftest determinism; `--model` ignored there); the `--status` path never resolves the harness and is unchanged. The header documents the whole law, including the honest experimental markers.
- **README row + selftest case 21 (todo 21).** `bootstrap/README.md`'s Configuration reference gains the `harness` row directly after `disposition`: default `pi`, pi verified live in JSON mode, claude/codex/omp experimental with their exact invocations and the missing-binary receipt contract, the six no-headless-verb tokens refused at dispatch, written by bootstrap only for a named non-pi choice. `scripts/auto-selftest.sh` case 21 proves the law end-to-end in the sandbox: absent → pi; a fake `pi` on PATH (no env hook, no real model) intercepts the spawn and shows `--mode json -p` in the call log with `dispatched 21-test`; codex missing → loud receipt + exit 1; opencode → no-mapping refusal; bogus → unknown-harness error; corrupt config → the loud `refuses to guess` query. Case 21 starts and ends with no config (cases 22–23 inherit that), and the header comment gains the Phase 08 (21) line.
- **Shared machinery guarded.** `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (70 checks)`, 21 cases — the cumulative suite stays green with the new law inside it.

## Task commits

1. **runs-dir.sh — the harness query (absent = pi; corrupt = loud)** — `c56ed50` feat(08-06): runs-dir.sh harness query — absent=pi default, corrupt-config loud refusal (todo 21, decision 7)
2. **dispatch.sh — harness resolution, JSON-mode pi spawn, loud refusals** — `cd5706c` feat(08-06): dispatch.sh harness resolution — JSON-mode pi spawn, experimental claude/codex/omp, loud refusals, env hook wins (todo 21, decision 18)
3. **bootstrap/README.md harness row + selftest case 21** — `510bb4e` feat(08-06): bootstrap README harness row + selftest case 21 proves the harness-dispatch law (todo 21)
4. **(deviation fix, Task 1's file)** — `861ed52` fix(08-06): guard brace-count pipelines with || true — pipefail killed the loud corrupt-config message before it printed (todo 21)

## Files created/modified

- `scripts/runs-dir.sh` — usage line + `harness_cfg()` reader + `harness)` case arm: absent = pi, corrupt config = loud `refuses to guess` exit 1 (with the pipefail `|| true` guard so the message actually prints)
- `scripts/dispatch.sh` — header law rewrite; spawn block resolves the config harness and maps pi (`--mode json -p` + `--model`) / claude / codex / omp, refuses no-mapping and unknown tokens loudly, missing experimental binaries get the hand-run receipt; env hook still wins; log/PID/marker contract untouched
- `bootstrap/README.md` — Configuration reference `harness` row (honest verified/experimental statuses)
- `scripts/auto-selftest.sh` — Phase 08 (21) header line + case 21 (absent→pi, JSON-mode spawn interception, codex receipt, opencode refusal, unknown error, corrupt-config loud query)

## Decisions & deviations

Decisions: plan text applied verbatim everywhere except the one unblocking deviation below; the deviation fix was committed as its own atomic `fix(08-06)` commit on Task 1's file (the per-task git contract keeps Task 3's commit to its own files); mirror progress for T1–T3 posted to issue #102 via the installed-skill path from the main checkout (worktree-relative invocations report mirror: off — the 08-02…08-05 form); the full selftest re-run green after every commit batch.

Deviations: (1) the runs-dir.sh brace-count guard needed `|| true` on its two pipelines — under `set -euo pipefail` the plan's verbatim lines exit the script at the assignment before the loud message prints (empty output, exit 1), caught by case 21's corrupt-config check; both corrupt shapes (brace-less, brace-imbalanced) now fail loud as specified. (2) mirror-hook path/ordering cosmetics, detailed in the frontmatter.

## Next phase readiness

- 08-07 can read the dispatch log: pi runs now emit a JSONL event stream at `<runs>/<id>.log` (`--mode json -p`, diagnostics on stderr) — the exact groundwork its `--status` live readout needs; the `--status` marker walk is untouched and still working.
- Case 21 leaves the sandbox config absent — cases 22–23 (later plans) inherit the clean state they assume.
- The bootstrap half (08-05) and the dispatch half (this plan) of todo 21 now meet: a named non-pi harness in `<state>/config.json` is consumed by dispatch exactly as the README row documents.
