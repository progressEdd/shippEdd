# Testing

**Mapped:** 2026-12-06

## Runner & commands

- **One test suite, no framework:** `.agents/skills/shippEdd/scripts/auto-selftest.sh` — a cumulative end-to-end simulation of the whole phase loop. Plain bash assertions via the `ok`/`bad` helpers counting pass/fail.
- **Run all:** `bash .agents/skills/shippEdd/scripts/auto-selftest.sh` — from anywhere; needs git + bash (jq-free). Exit 0 prints `SELFTEST PASSED (<n> checks)`; exit 1 prints `SELFTEST FAILED (<n> failed, <n> passed)`.
- **Run one: not supported.** 23 cases (`case 1` … `case 23`, printed as echo banners) run sequentially with no argument parsing — no per-case selection, no filter flag.
- **Coverage: none.** No coverage tooling exists for bash or TypeScript.
- **How it works:** it builds a full sandbox repo in a `mktemp -d` temp dir (fixture plans under `.planning/phases/09-demo/` and `12-drift/`, a sibling target worktree), copies the skill tree in, and drives the **real** `dispatch-plan.sh` / `watch-wave.sh` / `merge-back.sh` with a scripted fake executor injected via `SHIPPEDD_EXECUTOR_CMD` (defined at the top of the script; `FAKE_MODE=ok|always-fail|fail-once|slow-ok` drives the recovery cases). A fake `gh` on PATH captures mirror calls (cases 14–17). It touches nothing outside its own `$TMPDIR`.
- **Suite changes are gated on it:** `.agents/skills/shippEdd/implement/README.md` names "`bash <skill>/scripts/auto-selftest.sh` passes" as the check for implement-loop work. Workflow-level verification of repo changes is separate — review's verifier re-runs plan verify commands into `<state>/phases/<NN>-<slug>/VERIFICATION.md`.
- **No tests for `.pi/extensions/web-search/`** — no `*.test.*`, no spec files, no CI (no `.github/` at all). The selftest's harness cases (21–23) exercise `dispatch.sh`/`readout.sh` behavior via the env hook, but not the TS extension itself.

## Location & naming

- Tests live in the single script `.agents/skills/shippEdd/scripts/auto-selftest.sh` — no `tests/` directory, no test config files.
- Structure: `case N — <description> (REQ-ID | todo NN)` echo banners; checks are one-line `ok "…"` / `bad "…"` calls inside each case; the header comment carries a cumulative changelog ("Phase NN adds (N) …") listing every case with its motivation.

## Where to add new tests (tests)

- **Append a new case block** at the end of `.agents/skills/shippEdd/scripts/auto-selftest.sh`, before the final `SELFTEST PASSED/FAILED` tally: `echo "case N+1 — <what it proves> (<requirement/todo id>)"`, reusing the shared sandbox, fixture-plan pattern, and (when a run must be simulated) the `SHIPPEDD_EXECUTOR_CMD` fake executor — determinism is the law, no real harness spawns.
- **Update the header changelog** — add a "Phase NN adds (N+1) …" line describing the case; this is the established cumulative-growth pattern.
- **A new pi extension or TS engine has no test home today** — if one is needed, that is a new convention to settle with the user, not an existing slot to fill.
