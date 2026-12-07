# Testing

**Mapped:** 2026-12-06

## Runner & commands

- **Runner: `scripts/auto-selftest.sh`** — the suite's one and only test harness: a single cumulative bash script, no framework, no config file, no test dependencies beyond `git` + `bash` (jq-free, todo 13). It builds a full sandbox in `mktemp -d` (`$tmp/repo` git repo, vendored copy of this skill tree at `.agents/skills/shippEdd/`, fixture plans under `.planning/phases/09-demo/` and `12-drift/`), then drives the **real** `implement/scripts/dispatch-plan.sh` / `watch-wave.sh` / `merge-back.sh` with scripted executors injected via `SHIPPEDD_EXECUTOR_CMD` (AUTO-07) and a fake `gh` binary on `$PATH` for the mirror cases. Touches nothing outside its own `$TMPDIR`; `trap cleanup EXIT`.
- **Run all**: `bash scripts/auto-selftest.sh` (from anywhere). ~23 cases, ~71 `ok` assertions; prints one `  ok: <what>` / `FAIL: <what>` line per check and ends `SELFTEST PASSED (<pass> checks)` (exit 0) or `SELFTEST FAILED (<fail> failed, <pass> passed)` (exit 1).
- **Run one case: not supported.** There is no case-selection flag; the suite is cumulative by design — run all, read the failing case's `case N — <name>` banner. To iterate on one area, run the script and read its output; do not add a filter flag without a decision id.
- **Coverage: none.** No coverage tooling exists for the bash layer; the only quality signal is the pass/fail counters. Assertion density per script is the de-facto measure (every selftest case cites the todo/decision ids it exercises, e.g. case 21 → todo 21, case 23 → todo 16).

## Location & naming

- **All tests live in the one file** `scripts/auto-selftest.sh`, organized as sequential `echo "case N — <short name>"` sections (case 1 sequential guard → case 23 tilde display law), each asserting via the `ok()`/`bad()` helper pair (counters `pass`/`fail`; `ok` prints and increments, `bad` prints `FAIL:` to stderr and increments).
- **Case naming convention**: `case <N> — <behavior under test> (<origin ids>)`, appended in phase order — the header comment block lists what each phase added ("Phase 08 adds (21) … (22) … (23) …").
- **Determinism hooks under test**: `SHIPPEDD_EXECUTOR_CMD` (scripted executor replaces the harness; reads the prompt on stdin exactly like pi), `FAKE_MODE` (`ok` / `fail-once` / `always-fail` / `slow-ok`) driving recovery, attempt-budget, and timeout paths; fake `gh` captures its calls to a file for assertion.
- **No unit tests, no per-script test files, no CI** — `.github/` does not exist; script correctness is exercised only through the selftest's end-to-end cases.

## Where to add new code (tests)

- **New behavior** → append a new `case N — …` block at the **end** of `scripts/auto-selftest.sh`, before the final `if [ "$fail" -eq 0 ] … SELFTEST PASSED/FAILED` verdict block; reuse the existing fixtures (`$repo`, `disp()`, `fake-executor.sh`, fake `gh`) rather than building new sandboxes; bump the header comment with "Phase <NN> adds (<N>) <one-liner> (todo/decision id)".
- **New fixture plan** → a `printf`-written frontmatter file (`wave:`, `depends_on:`, `target:`) under `$repo/.planning/phases/<NN>-<slug>/`, matching the planner's plan format.
- **The law every new case keeps**: the selftest drives the real scripts in a throwaway sandbox and asserts on receipts, markers, branches, and artifacts — never on mocks of the scripts themselves.
