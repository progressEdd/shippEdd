---
name: audit-suite-gaps
captured: 2026-12-06
what: "Apply the six suite fixes found by the stevedore .planning audit — REQUIREMENTS authorship, codebase fill path, todo graduation linkage, archive-sweep project name, state-dir README, STATE progress value"
severity: medium
context: "Six verified gaps in the shippEdd suite itself (found by auditing stevedore's .planning, the first consumer); fixes go to current master only — stevedore's vendored copy is a stale pull and out of scope; full evidence in Research below"
files:
  - .agents/skills/shippEdd/review/SKILL.md
  - .agents/skills/shippEdd/define/SKILL.md
  - .agents/skills/shippEdd/bootstrap/SKILL.md
  - .agents/skills/shippEdd/todo/SKILL.md
  - .agents/skills/shippEdd/README.md
  - .agents/skills/shippEdd/bootstrap/templates/README.md
  - .agents/skills/shippEdd/bootstrap/templates/REQUIREMENTS.md
  - .planning/todos/pending/22-release-codebase-scan.md
---

## Problem

The suite's planning-state lifecycle has six gaps, all verified in current master. The headline: REQUIREMENTS.md is consumed by the verifier, review's tiebreaks, and the archive sweep but authored by no skill — the first consumer repo (stevedore, 6 shipped phases) still carries the raw template while its verifications permanently report "none recorded", and dogfooding masked the gap because shippEdd's own copy was hand-fed. Alongside it: a codebase-map fill path that dead-ends at a read-only skill, a todo-graduation linkage only one minting path writes (define-minted phases strand their banked todos), hardcoded project headers in review's archive sweep (a consumer's RELEASES.md literally opens `# Releases: shippEdd`), a state-dir README that omits RELEASES.md, and a stale STATE progress value written by todo's promote.

## Solution

Six fixes, current master — each independent:

1. **REQUIREMENTS.md authorship** — either define mints REQ-IDs during grilling (REQ rows in REQUIREMENTS.md + the ROADMAP `Requirements:` line; review flips statuses at ship) or demote the artifact: drop the promise from the suite README and templates and let the verifier treat "none recorded" as normal. Pick one; the current half-state is the bug.
2. **codebase/ fill path** — replace bootstrap step 8's "fill them via `/skill:wayfind` anytime" pointer (wayfind is read-only, never dispatches) by making the researcher's MODE B probes dispatchable on demand — the one shared scan routine; teach consumers (define step 1, researcher prompt, planner) to treat an unfilled `**Mapped:**` stub as absent. Cadence split with todo 22: this owns anytime-reachability and stub-detection, 22 owns the automatic release-time trigger — both must land on the same scan routine, never two scanners.
3. **Todo graduation linkage** — review's ship sweep (step 5.4) reads only CONTEXT's `**Todos:**` line, which only `/skill:todo --promote` writes; either the sweep also reads ROADMAP phase-details todo mentions or define's mint-from-intent path offers to link banked todos.
4. **Archive sweep project name** — review steps 6.2/6.4 hardcode `# Releases: shippEdd` / `# Requirements: shippEdd`; derive from ROADMAP's `# Roadmap: <name>` instead.
5. **State-dir README** — add the missing RELEASES.md row to `bootstrap/templates/README.md` (it claims to document every file).
6. **STATE progress vocabulary** — todo's promote (mode B step 4.6) writes `progress: 0%`; align with the planned/executed/shipped vocabulary every other skill writes.

## Research

Findings verified 2026-12-06 against current master, evidenced in stevedore's `.planning` (`~/Documents/development_projects/progressEdd_projects/stevedore/.planning`) and shippEdd's own:

1. **REQUIREMENTS.md authored by nobody.** bootstrap/SKILL.md step 3's skeleton table copies the template with no placeholder fill (REQUIREMENTS row note `—`, vs ROADMAP's "fill `<project-name>`"); define/SKILL.md never writes it (only the step-4 ambiguity tiebreak and the planner's read-only "REQ-IDs from ROADMAP's phase details"); review's ship step never flips REQ statuses though templates/REQUIREMENTS.md's comment promises "/skill:review verifies each requirement and flips its status to Complete". Consumer proof: stevedore's REQUIREMENTS.md is the raw template after 6 shipped phases; its phase-05 VERIFICATION.md records "0 requirements mapped (none recorded)… REQUIREMENTS.md is an unfilled template"; its RELEASES.md R1 notes "no REQ-IDs were ever mapped… Nothing was folded". shippEdd's own copy is filled (v6, MIR-01…10) — hand-fed during its own phase history. The suite README oversells it: "Review checks the finished work against this list before anything ships."
2. **Codebase fill path dead-ends.** bootstrap/SKILL.md step 8's decline option: "later — stubs stay; fill them via /skill:wayfind anytime" — wayfind/SKILL.md is read-only ("never dispatch, never edit"); the researcher's MODE B codebase probe (personas/researcher.md) is reachable only from bootstrap's one-time offer. All 8 codebase files across both repos carry the unfilled `**Mapped:** <YYYY-MM-DD>` placeholder (verified by grep) — the probes never ran anywhere. define step 1 reads the map "if present" with no stub check; the researcher prompt says "read it before grepping the repo".
3. **Graduation linkage is CONTEXT-only.** review/SKILL.md step 5.4 graduates todos iff `NN-CONTEXT.md` carries `**Todos:** <ids>`; only todo/SKILL.md mode B step 4.4 writes that line; define/SKILL.md step 2 explicitly drops it ("Drop the template's `**Todos:**` line"). Counterexample: stevedore phase 06 — ROADMAP says "minted from banked todos 09 + 10" but 06-CONTEXT has no `**Todos:**` line, so todos 09/10 will not graduate at ship under current master either; the ROADMAP prose recording the minting is never read by the sweep.
4. **Hardcoded project name.** review/SKILL.md step 6.2: "create the file with a `# Releases: shippEdd` header if absent"; step 6.4: "keep the `# Requirements: shippEdd` header". Stevedore's RELEASES.md line 1 is literally `# Releases: shippEdd` — wrong project, baked into shipped history.
5. **RELEASES.md undocumented in the state-dir README.** `grep -c RELEASES` → 0 in bootstrap/templates/README.md, stevedore's state README copy, and shippEdd's own — none documents the file review creates at archive cadence, though the template claims to "document every file". Stevedore's copy is also behind the current template (missing the `harness` key doc and the `ui_safety_gate` retirement note) — repair is bootstrap-rerun-only, nothing detects drift.
6. **Stale progress value.** todo/SKILL.md mode B step 4.6 writes `progress: 0%`; define writes `planned` (step 7), implement `executed` (step 6), review `shipped` (step 5).

## Decisions

- Fixes target current master only — stevedore's vendored suite is a stale copy (subtree pull handled separately by the user); nothing here documents old-copy behavior
- codebase scanning is one routine with two triggers: this todo owns on-demand reachability (the initial fill — the probes never ran in either repo) and todo 22 (`.planning/todos/pending/22-release-codebase-scan.md`) owns the automatic release-time refresh (drift after fill) — whichever executes first builds the routine the other reuses; a second scanner never gets built
- The six findings above are the accepted gap list from the 2026-12-06 audit — a fix session implements them, it does not re-audit
