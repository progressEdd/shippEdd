---
name: bootstrap-toggle-defaults
captured: 2026-11-29
what: "bootstrap defaults — research ON; UI safety gate only if UI phase is ON"
severity: low
context: "ui_safety_gate defaults true unconditionally today (the recommended preset runs it alongside UI phase OFF); make it follow workflow.ui_phase — research ON is already the absent=true default, restated as the desired combo"
files:
  - .agents/skills/shippEdd/bootstrap/SKILL.md:150-156
  - .agents/skills/shippEdd/bootstrap/README.md:46-48
---

## Problem

The bootstrap toggle defaults pair the UI safety gate ON with UI phase OFF — a confirmation gate before UI changes, enabled by default in repos whose phases never run the UI-spec grilling round. The desired default combo is: research ON, UI safety gate only when the UI phase is on. The research half is already satisfied (wizard preset and absent-law both say ON) — the real delta is the gate. Noted in passing: `ui_safety_gate` is declared-only today — no skill outside bootstrap reads it.

## Solution

- Change the default of `workflow.ui_safety_gate` from unconditional `true` to **enabled iff `workflow.ui_phase`** — the gate follows the UI phase toggle.
- Touch points: `bootstrap/SKILL.md` step 4 (recommended preset: research ON · UI phase OFF · UI safety gate follows UI phase) and the convention line (the absent-equals-enabled law gains a gate exception, or the gate is written explicitly at setup like `ui_phase`); `bootstrap/README.md` config reference row (Default when absent: `follows workflow.ui_phase`).
- Open for define: the absent-law mechanics (third documented exception vs always-written key), and whether a consumer should start reading the gate (today none does).

## Research

- `bootstrap/README.md:46-48` (configuration reference): `workflow.research` absent = `true` (enabled); `workflow.ui_phase` absent = `false`, always written explicitly at setup (exception #1); `workflow.ui_safety_gate` absent = `true` (enabled).
- `bootstrap/SKILL.md:150-156` (step 4 — TOGGLES): recommended preset = "research ON · UI phase OFF · UI safety gate ON"; convention: any key absent from config means enabled, except `ui_phase` which is always written explicitly.
- `ui_safety_gate` / "safety" appears nowhere outside bootstrap's SKILL.md + README.md (grepped the whole suite, `.md` and `.sh`) — the gate is declared, never consumed.
- Research ON is already the default on both surfaces (README absent=true; wizard recommended preset) — the note's research half is a confirm, not a change.

## Decisions

- research stays ON as the bootstrap default (restated by the note; already true — verify only).
- The UI safety gate is enabled only when the UI phase is on — the gate's default follows `workflow.ui_phase`.
