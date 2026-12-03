---
name: status-session-readout
captured: 2026-12-02
what: "make dispatch.sh --status print a live readout of the dispatched pi session (researcher / implementer runs), like the subagent display"
severity: low
context: "dispatch --status shows only marker/pid/log-bytes per run; give it a subagent-style live readout (task, tool-call log, turns/tokens/ctx/$/model footer) of the dispatched researcher and implementer pi runs, read from each run's log"
files:
  - .agents/skills/shippEdd/scripts/dispatch.sh
---

## Problem

`dispatch.sh --status` prints only liveness per run — id, marker state, pid alive/dead, log byte count — so there's no way to see what a dispatched researcher or implementer pi session is actually doing or how far it's gone (turns, tokens, context, cost, model) without opening the raw log.

## Solution

Extend `--status` to print, per dispatched run, a live readout of the pi session modeled on the subagent display: the run's task, the rolling tool-call arrow log, and the footer stats line (turns, ↑/↓ tokens, cache, $, ctx, model).

## Research

- command to enhance: `bash .agents/skills/shippEdd/scripts/dispatch.sh --status --state-dir 02-worktrees/05-layout-fidelity`
- current `--status` output (verified, `.agents/skills/shippEdd/scripts/dispatch.sh:31-47`): `<id>  <running|done|failed>  pid <n> <alive|dead>  log <bytes> <log path>`
- reference display (from the note's subagent transcript): subagent header + Task block + arrow tool-call log (`→ read …`, `→ grep …`, `→ write …`) + footer `80 turns ↑273k ↓162k R9.5M $3.5577 ctx:264k zai/glm-5.3`
- run mechanics (verified, `.agents/skills/shippEdd/scripts/dispatch.sh:81-86`): each run is `nohup pi --print < prompt-file > <runs>/<id>.log 2>&1`; markers `<id>.running/.done/.failed`; runs home is config-driven, default `${TMPDIR:-/tmp}/shippEdd`
- `/tmp/shippEdd` held no logs at capture time (tmp cleaned), so a finished `pi --print` log's exact tail shape was not verified

## Decisions

- the readout is for the dispatched researcher and implementer runs
- the readout mirrors the subagent display (task, tool-call log, footer stats), not a bespoke status format
