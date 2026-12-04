---
name: harness-headless-dispatch
captured: 2026-12-02
what: "make dispatch.sh spawn the executor headlessly for a configured harness (pi --print, claude -p, codex exec, …) instead of hardcoded pi"
severity: medium
context: "promote the SHIPPEDD_EXECUTOR_CMD stdin-prompt hook to a first-class harness key in .planning/config.json; dispatch.sh maps each harness to its headless mode, marker/log/PID contract unchanged"
files:
  - .agents/skills/shippEdd/scripts/dispatch.sh:72-81
  - .planning/config.json
---

## Problem

`dispatch.sh`'s executor is hardcoded `nohup pi --print` (dispatch.sh:81); the only alternative is the `SHIPPEDD_EXECUTOR_CMD` env hook — a selftest mechanism (AUTO-07), not config: env-only, split on spaces, `--model` ignored. So researcher/implementer runs can't target another harness headlessly as a first-class option, even though `wire-agents.sh` already lands the personas on claude/codex/cursor/opencode/etc.

## Solution

Surface a harness setting (a `harness` key in `.planning/config.json`, aligned with bootstrap's existing harness question) and map each harness to its headless invocation reading the prompt on stdin — pi `pi --print`, claude `claude -p`, codex `codex exec`, omp equivalent — generalizing the proven stdin-prompt contract of `SHIPPEDD_EXECUTOR_CMD`. Log path, PID recording, markers, and the persona completion contract stay unchanged; the env hook stays for auto-selftest.

## Research

- executor mechanics verified (dispatch.sh:72-81): `exec_cmd="${SHIPPEDD_EXECUTOR_CMD:-}"`; when set, `read -r -a runner <<< "$exec_cmd"` then `nohup "${runner[@]}" < "$prompt" > "${runs}/$id.log" 2>&1 &`; otherwise `nohup pi --print [--model <m>]` with the same redirect; PID → `<id>.running`. The stdin-prompt + log + PID contract is already harness-neutral.
- markers flip from inside the run per the personas' completion contract (executor.md / verifier.md) — honored by any harness whose agent can run bash.
- headless modes: pi → `pi --print`; claude → `claude -p` (reads stdin); codex → `codex exec` (prompt-as-arg in some versions — unverified); omp's headless mode unverified (omp = Oh My Pi, pi-lineage, most likely to align).
- personas are already wired per harness by `bootstrap/scripts/wire-agents.sh` (pi, opencode, cursor, claude, gemini, copilot, codex, custom) — only the spawn verb is pi-bound.
- banked todo 20 (status-session-readout) assumes pi's log/footer format — under multi-harness dispatch its readout needs to be harness-aware or explicitly pi-scoped.

## Decisions

- the setting is a first-class harness key in `.planning/config.json`; the env hook remains for auto-selftest
- spawn headlessly in the `claude -p` / `pi --print` style: prompt on stdin, output to `<runs>/<id>.log`, marker contract unchanged
