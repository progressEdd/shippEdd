---
name: <slug>
captured: <YYYY-MM-DD>
what: "<the stray work, one line>"
severity: <low | medium | high>
context: "<one line so future-you understands without re-deriving>"
files:
  - <file/path it touches — optional :line or :start-end suffix>
---

## Problem

<the symptom restated so a future session sees it without the conversation — what's broken, where it shows, the named artifacts (paths, commands, the user's words); `not stated` when nothing says>

## Solution

<the fix as currently imagined, short — a settled choice named here is also a Decisions row below, never Solution-only; `not stated` when unknown>

## Research

<findings already in hand from the conversation that produced this todo — discrete bullets, one standalone fact per bullet: a path with its `:line`/`:start-end` span, a command with its output, a dated verified fact, a source link; every code claim carries the `file:line` it was verified at; an unknown is one bullet flagged as unknown; one dense paragraph is a failed capture; `none` when it came with none>

## Decisions

<choices already settled in that conversation, one per line, that a future session must not reopen — a choice is settled the moment the conversation stopped weighing it, and it lands here even when it also shapes Solution; `none` when nothing was settled>

<!--
/skill:todo copies this template to todos/pending/<NN-slug>.md, filling the
frontmatter (files list last) and whichever of the four sections the
conversation already carries — never inventing content; absent sections keep
their placeholder, and every carried section meets the shape its placeholder
demands (the capture bar — todo/SKILL.md mode A spells the same bar; keep the
two in lockstep when either changes). Promote accumulated todos into a real
phase via
/skill:todo --promote — which then runs the define flow on the
phase it just minted, in the same session; the promote receipt is not a
stopping point.
-->
