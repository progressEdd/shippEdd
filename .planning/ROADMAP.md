# Roadmap: shippEdd

## Overview

<One paragraph describing the journey from start to finish.>

## Next up

**Phase 10: claude-code-support** — deliver the 2 promoted todos (25–26): root shippEdd work in a `shippedd/phase` branch tree and wire Claude headless permissions/`--model`, plus the README's Claude Code skills caveat

## Phases

- [x] **Phase 09: suite-gap-fixes** — close the six audited suite-lifecycle gaps, fix define's clarification pacing, and land the one shared codebase-scan routine with its flag-driven remap triggers (todos 22–24)
- [ ] **Phase 10: claude-code-support** — deliver the 2 promoted todos (25–26): root shippEdd work in a `shippedd/phase` branch tree and wire Claude headless permissions/`--model`, plus the README's Claude Code skills caveat (todos 25–26)

## Phase details

### Phase 09: suite-gap-fixes

- **Goal:** Close the six audited suite-lifecycle gaps (todo 23), fix define's grilling to pause on clarification replies (todo 24), and land the one shared codebase-scan routine with its settled triggers — bootstrap's offer, define's stub net, and flag-driven remaps (todo 22); minted from banked todos 22–24
- **Depends on:** nothing (new cycle — prior roadmap shipped as R1)
- **Requirements:** GAP-01 … GAP-08 — minted by define during this phase's own grilling, the first exercise of GAP-01's mint behavior
- **Success criteria** (what must be TRUE):
  1. The six audited gaps from todo 23 are fixed on current master (REQUIREMENTS authorship settled one way, fill path reachable, graduation linkage un-stranded, archive headers derived, README documents RELEASES.md, STATE progress vocabulary aligned)
  2. One scan routine — `.planning/codebase/*.md` fills once when missing (bootstrap offer / define's stub net) and remaps only when flagged (observed drift or an accepted planned-impact row); never two scanners, never a calendar rescan
  3. This repo's own `.planning/codebase/` map is actually filled (the routine's first live run) and its `**Mapped:**` dates advance at ship
  4. A clarification reply in grilling pauses the frontier — the question is explained in prose and re-asked, never skipped or buried under a new question battery (todo 24)

Plans:
- [x] 09-01: The one shared codebase-scan routine — static MODE B prompt via unchanged dispatch.sh, persona/template contracts, bootstrap re-pointed
- [x] 09-02: Review-side lifecycle fixes — REQ flips at ship, graduation from both sources, derived archive headers, RELEASES.md docs, progress vocabulary
- [x] 09-03: Define-side authorship and triggers — REQ minting, the stub net, map-impact digest handling
- [x] 09-04: Clarification pacing + the first live scan — clarify-pause in define + bootstrap, and the routine's live dogfood run

### Phase 10: claude-code-support

- **Goal:** Deliver the 2 promoted todos (25–26) — root all shippEdd work in a `shippedd/phase` branch tree instead of `agent/…` executor branches (todo 25) and give headless `claude -p` dispatch working permissions plus `--model` passthrough (todo 26) — and close the Claude Code skills-discovery gap with a docs-only fix: the README notes Anthropic doesn't support `.agents/skills/` and shows the alternative git-subtree-add command for Claude hosts (todo 27 dropped at grilling — stays banked in `todos/pending/`); minted from banked todos 25–26 (26 banked from open GitHub issue #124)
- **Depends on:** nothing (new cycle — prior roadmap shipped as R1 on 2026-12-08)
- **Requirements:** CCS-01 … CCS-08 — minted by define during this phase's grilling (REQUIREMENTS.md v10 rows; todo 27's drop and its docs-only replacement live in CCS-07)
- **Success criteria** (what must be TRUE):
  1. All shippEdd work roots in a shippEdd branch tree — phases get `shippedd/phase` subbranches instead of `agent/…`-named executor branches (todo 25)
  2. Headless `claude -p` dispatch completes its runs on a harness=claude host — writes and unlisted Bash calls no longer denied; markers flip, the codebase map fills; a configured model reaches the run (todo 26)
  3. The README documents the Claude Code skills caveat — Anthropic doesn't support `.agents/skills/`, with the alternative git-subtree-add command for Claude hosts (docs-only: no link-skills.sh, no SessionStart hook)

Plans:
- [x] 10-01: The shippEdd implement branch tree — machinery + selftest (CCS-01)
- [x] 10-02: Branch-tree conventions in every doc surface + research branches (CCS-01 docs + CCS-02)
- [x] 10-03: Claude headless dispatch — per-role permission flags, `--model` passthrough, denial marker flip (CCS-03/05/06)
- [x] 10-04: Bootstrap's Claude permission snippet + honest claude docs (CCS-04/07/08)

## Progress

| Phase | Plans complete | Status | Completed |
|-------|----------------|--------|-----------|
| 09 `suite-gap-fixes` | 4/4 | Shipped | 2026-12-08 |
| 10 `claude-code-support` | 0/0 | Not started | — |

<!--
Conventions:
- Integer phases (1, 2, 3) are planned work; decimal phases (2.1) are urgent insertions.
- Phase numbering never restarts; completed milestones collapse into <details> blocks.
- Only /skill:review (ship) ticks boxes or edits history here.
-->
