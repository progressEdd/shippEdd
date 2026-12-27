# shippEdd completion contract — the one shared run contract

Every dispatched run's prompt ends with this contract, and every dispatching skill composes it from this one file: read it, fill the three parameters, render the block below verbatim into the prompt file you write — a detached run reads only its prompt, so the contract must land inline there, never as a bare path reference. The static codebase-scan prompt (`prompts/codebase-scan.md`) carries its own rendered instance, its fixed parts pinned to this file by the selftest drift guard. The script-side copy inside `implement/scripts/dispatch-plan.sh` is separate by design (scripts own their own composition).

Parameters — the three parts that vary per run kind:
- `<artifact line>` — item 1, the run's deliverable sentence
- `<marker-flip>` — item 2, the run's marker-flip instruction
- `<sentinel line>` — the final line's sentinel names

## Completion contract

1. <artifact line>
2. <marker-flip>
3. If you cannot complete: mv the marker to .failed and append a one-line reason to the marker file. A harness permission denial (a write or Bash call refused) is a cannot-complete: never try to write your own permission rules — some harnesses (Claude Code's auto mode) block that; reason `permission denial: <the refused call>`. If even this mv is denied, leave the marker — the watcher's denial scan flips it (CCS-05).
Your final message must end with the sentinel: <sentinel line>
