---
name: define-clarification-pacing
captured: 2026-12-06
what: "When a grilling reply is a follow-up (asks for explanation, says 'I don't follow'), define explains in plain prose and re-asks the same question — the next question battery never fires over an unresolved one"
severity: medium
context: "Hit live in phase 09 grilling: three option-formatted questions met with 'what explain mint' / 'leaning towards 1, but I don't understand' / 'I don't follow' — the rigid question format assumes the user already understands the choice, and the frontier logic treats every reply as an answer that settles something"
files:
  - .agents/skills/shippEdd/define/SKILL.md
  - .agents/skills/shippEdd/bootstrap/SKILL.md
---

## Problem

Define's grilling treats every user reply as an answer. When the reply is actually a clarification request — the user asks what a term means, says they don't understand, or wants more detail before deciding — the skill defines no behavior: the orchestrator either re-fires the full option menu (options for a choice not yet understood — overwhelming) or advances the frontier (silently dropping the unresolved question). Ground rule 2's rigid question format makes it worse: it mandates numbered options even immediately after the user has said they don't follow the question.

## Solution

Amend define's grilling law with a clarification-pause rule: a reply that asks for explanation (rather than deciding) pauses the frontier. The round's questions stay open (ledger unchanged, nothing carried forward), the orchestrator explains the confused question(s) in plain prose — no options, no new questions — then re-asks the same questions in the standard format. Only a real answer (by number, or free text that decides) settles a question and lets the frontier advance. Ground rule 2 gains the exception: prose explanation between rounds, options only on actual questions.

The explanation's bar (user's addendum, minted into phase 09 grilling): the goal is full understanding — each decision's what, why, and tradeoffs — such that the user could explain it to a coworker, off the top of their mind. A clarification is not done when the question becomes answerable; it is done when the choice is understood.

## Research

<none>

## Decisions

- Minted into phase 09 at capture (user's call: "as part of this phase")
- Scope: define's grilling + bootstrap's setup interview (user's call at phase 09 grilling, after the tradeoff explanation) — the user's formulation: all of the user's questions answered before the next set of questions comes up; grilling lives in define
