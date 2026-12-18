---
name: branch-tree-spelling
captured: 2026-12-18
what: "The branch tree is spelled three ways across suite surfaces — shippedd/ (code, selftest, trunk docs), shippEdd/ (define's mint commands, the REQ rows), shippedEdd/ (define's admission note) — so a host phase mints two spellings of the one tree"
severity: medium
context: "Diagnosed live in touchstone (host, suite fully current): its phase-01 research label minted shippEdd/research/phase-01-ai-use-case-corpus while implement would mint shippedd/implement/phase-01-… — two spellings of the 'one' branch tree in one repo"
files:
  - define/SKILL.md
  - scripts/runs-dir.sh
  - scripts/auto-selftest.sh
---

## Problem

The "one branch tree" of phase 10 shipped with three spellings of its prefix, because there is no naming *logic* — only a hand-typed vocabulary restated per surface, and the hand-copies came from three disagreeing upstream sources:

- **`shippedd/` (lowercase)** — the executable mint (`implement/scripts/dispatch-plan.sh:56`), `merge-back.sh:22`, the 35 selftest assertions, the trunk-side convention docs (AGENTS.md, 02-worktrees/README.md), plan 10-02's "use these exact strings" definition
- **`shippEdd/` (capital E)** — define's mint/discard commands (`define/SKILL.md:214, 217, 226, 239` — the literal `git branch` lines a model types verbatim), the REQ rows (REQUIREMENTS.md v10, CCS-01/CCS-02) and CONTEXT decision 6
- **`shippedEdd/` (third spelling)** — define's run-kind admission note (`define/SKILL.md:219`)

Plus two comment strays: `scripts/runs-dir.sh:10` ("shippEdd/<kind>/phase-…") and `scripts/auto-selftest.sh:32` (the phase-10 changelog note).

Why it shipped: plan 10-01 was internally contradictory (objective + selftest contract said lowercase, its own Task-1 code blocks said `shippedEdd/` — "no single casing satisfies every authored string", 10-01-SUMMARY's recorded deviation), the machinery executor tiebroke to lowercase (plan + selftest), the define-prose executor followed the REQ row + CONTEXT decision (capital E), and the verifier recorded every mismatch as accepted deviations (CCS-01, CCS-02, decision 6 — three of phase 10's five). A recorded deviation is a confession, not a fix. The selftest can't catch the class: its assertions guard only the executable surface; prose templates have no drift guard — and the one string a host model types verbatim (define's mint) is the one carrying the capital-E lineage.

## Solution

1. **Declare lowercase `shippedd/` canonical** — code, selftest, trunk docs, and the renamed legacy branches already agree; lowercase also keeps the tree visually distinct from the legitimate capital-E *install path* `.agents/skills/shippEdd/` (which must never be "fixed" — the 10-01/10-02 path law).
2. **Fix the seven refs**: `define/SKILL.md` lines 214, 217 (two instances), 219, 226, 239; `scripts/runs-dir.sh:10`; `scripts/auto-selftest.sh:32`.
3. **Add a selftest drift-guard case** — grep every suite surface (`*.sh`, `*.md`) for non-canonical spellings (`shippEdd/research|implement`, `shippedEdd/`, `shippEdd/<kind>`), excluding the install path; use bracket-trick patterns (`shipp[E]dd/…`) so the guard cannot match its own source. This turns the vocabulary into an enforced invariant.
4. **Propagate** after merge: subtree-refresh the shippEdd trunk (progressEdd) and every current host (touchstone's progressedd).
5. **touchstone's live label**: if its interrupted /skill:define resumes before the fix lands there, the old prompt discards the capital-E label cleanly; after re-sync, rename it (`git branch -m shippEdd/research/phase-01-ai-use-case-corpus shippedd/research/phase-01-ai-use-case-corpus`) or the resumed lowercase discard orphans it.

## Research

- Diagnosed 2026-12-18 from touchstone: vendored `define/SKILL.md` blob-identical to `master:define/SKILL.md` (4e56d66…), subtree squash `579a958..03aeb4f` (phase 10's landing range) — the host is fully current; its capital-E research label is the faithful output of the current master prompt, not staleness.
- The casing history is fully recorded in phase 10's own artifacts: 10-01-SUMMARY deviations ("the plan's internally contradictory casing resolved in favor of the form its own objective … state"; "no single casing satisfies every authored string"), VERIFICATION.md's per-REQ "casing deviated, recorded" entries, and decision 6's tiebreaker rationale.
- Survey (master, excluding `.agents/skills/shippEdd/` install paths): exactly 7 non-canonical refs — define/SKILL.md:214/217×2/219/226/239, scripts/runs-dir.sh:10, scripts/auto-selftest.sh:32. Everything else capital-E in the suite is the install path or product-name prose (e.g. "the shippEdd workflow") — legitimate.
- Constraint from 10-01 (verified): a bare branch named `shippEdd` cannot coexist with `shippedd/*` refs — nothing ever creates one; keep it that way.
- Phase 09 precedent: the scan routine was centralized for exactly this disease (duplicated logic, multiple authors). The branch tree got the rename without the single throat to choke; the drift guard is the missing half.

## Decisions

none
