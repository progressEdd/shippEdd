---
name: pr-submission-instructions
captured: 2026-11-29
what: "add the mattpocock pr-body template as additional instructions for how a PR is submitted — no new pr skill"
severity: low
context: "PRs are submitted by review's ship step (phase-digest body) and implement's merge-back (one-liner body); the Summary/Evidence/Merge Danger shape becomes additional instructions on those existing surfaces"
files:
  - .agents/skills/shippEdd/review/SKILL.md:237-256
  - .agents/skills/shippEdd/implement/scripts/merge-back.sh:135-155
---

## Problem

PRs submitted from this repo should follow the mattpocock engineering/pr body shape — visual Summary, before/after Evidence, Merge Danger. That shape is to land as **additional instructions on the existing PR-submission flow** — no new `pr` skill is created, nothing is vendored. Today PR submission is instructed only mechanically: review's ship step builds a prose "phase digest" body, merge-back writes a generated one-line body, the README's contribute-back section says only "pushes a branch for review" — and no human-facing PR guide exists at all (no CONTRIBUTING.md, no `.github/`, no PR template; working tree and master both checked). No surface carries body-shape instructions: no visual summary, no evidence pairing, no merge-danger call.

## Solution

- A dedicated instructions file (working name `pr-format`) carries the template; the PR-submitting surfaces refer to it when a PR is needed instead of inlining the content — keeps review's skill text lean (proposed 2026-11-29 as the leading shape; matches the suite's refer-to-a-file pattern — todo reads `bootstrap/templates/todos/PENDING-TODO.md`, implement keeps `merge-back.sh` skill-local, all skills share `scripts/state-dir.sh`).
- Likely shape: one reference line in review's ship step ("PR body per `<path>/pr-format.md`") — review composes the body from the phase's evidence at ship time; merge-back's fallback message and the README's contribute-back section can point at the same file.
- File content per the source: Summary (smallest view that makes the point — pseudocode, call tree, component tree, shallow file tree, Mermaid, or diffs matched to the topic), Evidence (Before/After — screenshots S-tier, failing→passing test runs A-tier), Merge Danger (Door: one-way/two-way; Blast Radius: one word + optional ramifications).
- Placement still open for define: skill-local (`review/pr-format.md`) vs suite-shared — decided by whether merge-back also reads it.
- Wrinkle to grill: merge-back.sh composes its body in bash and can't exercise the template's judgment (smallest view, evidence pairing); either the orchestrating session passes a composed body file or merge-back stays mechanical.

## Research

- Source (fetched 2026-11-29, verbatim in hand): https://github.com/mattpocock/skills/blob/main/skills/engineering/pr/SKILL.md — itself credited to HumanLayer's `show-me` skill (https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md).
- Its guidance: skip preambles, keep prose brief, use the user's domain language (from a GLOSSARY.md); place each visual next to the short text it supports; keep only the calls, files, props, states, and boundaries that answer the current point.
- PR-submission surfaces as they exist (checked 2026-11-29): (1) `implement/scripts/merge-back.sh:135-155` — the mechanical opener for disposition `pr`: push `agent/<NN>-<slug>/<target>`, then `gh pr create --base <target> --head <agent> --title "Phase <NN>-<slug>: merge into <target>"` with body = one line ("shippEdd merge-back opened this PR (disposition: pr). Agent branch `<agent>`, forked from `<target>` at `<sha>`) plus optional `Closes #N` mirror lines; guards: already-open PR → no-op, gh missing/unauthenticated/no remote → receipt fallback naming the hand-run command (line 105). (2) review's ship step (`review/SKILL.md:237-256`) — PR question iff disposition `pr` and non-empty scope; body = phase digest (SUMMARY frontmatter `provides` + Accomplishments + verification verdict); title `Phase <NN>-<slug>: <goal>`. (3) `README.md` "Contribute changes back" — subtree push of a branch for review, no body guidance.
- Live PRs confirm the mechanical shape: 60, 61, 76, 77 — all `Phase <NN>-<slug>: merge into <target>` from agent branches; PR 77's body is exactly the merge-back one-liner (`gh pr view 77`).
- No `pr` skill exists anywhere today — checked `master`, `main`, `progressEdd`, `agent/*` branches, `02-worktrees/`, `~/.pi/agent/skills/` (empty), `~/.pi/agent/prompts/` (empty).
- License note: the source repo carries no explicit license text on the skill; it credits HumanLayer's show-me — carry the credit chain wherever the adapted instructions land.

## Decisions

- No new skill — nothing is created at `.agents/skills/shippEdd/pr/`; the template is not vendored as a third-party skill (settled by the user's corrections).
- The work is additional instructions attached to the repo's existing PR-submission flow, not a new capability.
- The instruction content is the mattpocock three-section template — Summary / Evidence / Merge Danger.
