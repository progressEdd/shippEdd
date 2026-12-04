---
name: batch-bootstrap-questions
captured: 2026-11-19
what: "bootstrap should group its questions into blocks by type (max 5 per block), announce the total count up front, and offer a skip-the-wizard path that points to the docs"
severity: low
context: "rework the bootstrap skill's setup wizard: batch questions, show progress against the total, and let users bail to documentation instead of answering"
files:
  - .agents/skills/shippEdd/bootstrap/SKILL.md
---

## Problem

The bootstrap setup wizard drags: questions come one at a time, the user has no idea how many are left, and there's no way to skip the interview — so setup feels longer and more opaque than it needs to be.

## Solution

Update the bootstrap skill so it:
- groups its setup questions into blocks by the type of question asked (each block themed around one kind of question)
- asks at most 5 questions per block/turn instead of one at a time
- tells the user up front how many questions the full setup will ask (and where they are in the sequence)
- offers a skip-the-wizard option that points them at the documentation to self-serve instead

## Research

none

## Decisions

none
