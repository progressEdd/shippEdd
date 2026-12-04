---
name: toggle-explanations
captured: 2026-11-29
what: "the workflow-toggles question should explain each toggle — what it is and why the recommended default"
severity: low
context: "bootstrap step 4 offers a bare combo (research ON · UI phase OFF · UI safety gate ON) with no per-toggle explanation; the meanings live only in README's config reference"
files:
  - .agents/skills/shippEdd/bootstrap/SKILL.md:148-156
  - .agents/skills/shippEdd/bootstrap/README.md:46-48
---

## Problem

Bootstrap's step 4 TOGGLES question presents a recommended combo with zero explanation — a user at setup can't know what "research" (background research during `/skill:define`), "UI phase" (UI-spec grilling round per phase), or "UI safety gate" (confirmation gate before UI changes) actually does, or why ON/OFF is recommended for each. The one-line meanings exist only in `bootstrap/README.md`'s configuration reference — documentation the wizard never surfaces. Step 4b already explains its run-placement trade "in one breath" before asking; the toggles question is the odd one out.

## Solution

- Rework step 4 so each toggle carries a one-line "what + why" — what it does (from the README config-reference rows) and why the recommended value suits most repos (e.g. research ON: define's background research fills gaps cheaply; UI phase OFF: skip the UI-spec grilling round when the project has no UI; UI safety gate: follows the UI phase per todo 18).
- The customize path ("one toggle at a time") gets the same per-toggle explanation.
- Open for define: where the explanations sit — inside the question block or as a one-breath preamble line above it (step 4b's pattern).

## Research

- `bootstrap/SKILL.md:148-156` — the TOGGLES question as it stands: two options (recommended combo / customize), no per-toggle explanation; customize path asks one toggle at a time.
- `bootstrap/README.md:46-48` — the one-line meanings that exist today: `workflow.research` = "background research during `/skill:define`"; `workflow.ui_phase` = "UI-spec grilling round per phase"; `workflow.ui_safety_gate` = "confirmation gate before UI changes".
- Suite style precedent: step 4b explains its trade in one breath before asking — the pattern the toggles question lacks.
- Sibling todo: `todos/pending/18-bootstrap-toggle-defaults.md` — same question, same files (default values: research ON; UI safety gate follows UI phase); the two belong to one rework of step 4.

## Decisions

- The toggles question includes explanations — what each toggle is and why the recommended default — not bare values.
