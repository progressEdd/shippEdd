---
status: complete
duration: 5min
key-files:
  created: []
  modified:
    - bootstrap/SKILL.md
    - bootstrap/templates/config.json
    - bootstrap/templates/README.md
    - bootstrap/README.md
requirements-completed:
  - todo 15 (decision 13) — the bootstrap wizard's interview is reworked into themed blocks of ≤5 numbered questions (state dir, harness & personas, toggles, run placement & disposition, tiers & git, GitHub mirror) announced with a running `Block <k> of <K> — questions <a>–<b> of <N> (<theme>)` count; step 1 now puts the whole interview up front with a block map and the skip-the-wizard escape — skipping resolves every question to its ➡️ recommendation, still passes the confirmation gate (zero side effects before it), and ends with the applied-defaults summary pointing at the Configuration reference
  - todo 19 (decision 15) — step 4 gains a one-breath per-toggle what+why preamble above the canonical ❓ block on the combo path, and the customize path asks `research` and `ui_phase` one at a time, each with its own one-breath preamble above its own question
  - todo 18 (decision 16; decision 4 research stays ON) — `workflow.ui_safety_gate` retires entirely: the step 4 combo is `research ON · UI phase OFF`, the toggle is never written, rerun item 3 ignores stale keys and adds the top-level `retired`-array repair note (gate line `update <state>/config.json — retirement note for the ignored ui_safety_gate`, stale key left in place), `bootstrap/templates/config.json` is exactly `{"workflow": {"research": true, "ui_phase": false}}`, and both READMEs document the retirement (config-reference row deleted, Retired-key paragraph added, templates convention sentence, "It's working if" bullet)
  - todo 21 bootstrap half (decision 7) — step 3b persists the chosen harness as `"harness": "<token>"` in `<state>/config.json` for named non-pi choices only (pi = absent default, rerun back to pi removes the key, custom writes nothing); persistence-rules table row, confirmation-gate CONFIG line `[+ harness]`, rerun "a harness change re-asks step 3b's question", and the templates/README key list all name it (dispatch consumption + README row + selftest case 21 are 08-06)
key-decisions:
  - "Plan text applied verbatim throughout: ground rule 2 and step 1's ending replaced byte-exact (Task 1), the whole Step 4 section replaced byte-exact (Task 2), and all four files' Task 3 insertions byte-exact against the plan source"
  - "Task 3's verify greps for the contiguous literal `Retired key: `workflow.ui_safety_gate`` — see the single deviation for the one formatting accommodation it forced"
  - "GitHub mirror progress posted after each task commit ([08-05] T1–T3 ✓ on issue #101), invoked via the installed-skill path from the main checkout — the worktree holds the suite at root and has no `.planning`, so the worktree-relative invocation reports mirror: off (the form 08-02/08-03/08-04 established); no mirror failures"
  - "Selftest gate guarded the shared machinery after all three commits: `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (64 checks)`"
deviations:
  - "Task 3, bootstrap/README.md Retired-key paragraph: the plan's action text opens it as `**Retired key:** `workflow.ui_safety_gate`…` but the plan's own verify requires the contiguous substring `Retired key: `workflow.ui_safety_gate`` — incompatible as written (the `**` sits between colon and backtick). Minimum accommodation, verify is the binding gate: repositioned the bold to wrap label+key (`**Retired key: `workflow.ui_safety_gate`** (retired phase 08, todo 18). …`), so every other character of the paragraph is byte-exact and the verify's literal matches; markdown emphasis and meaning unchanged"
---

# Plan 08-05 Summary: Bootstrap wizard — batched blocks, skip escape, explained toggles, retired gate

The bootstrap wizard's interview is now a count-announced, themed-blocks-of-≤5 flow with a skip-the-wizard escape that applies every recommended default through the same confirmation gate; the toggles question carries one-breath what+why preambles on both the combo and customize paths; `workflow.ui_safety_gate` is retired end-to-end (never written, stale keys ignored with a rerun retirement note, template and both READMEs synced); and the bootstrap half of decision 7 lands — the chosen non-pi harness persists as `"harness"` in `<state>/config.json`.

## Accomplishments

- **Themed blocks + skip escape (todo 15, decision 13).** Ground rule 2 now mandates numbered multi-question turns of at most 5, grouped by kind, each announced `Block <k> of <K> — questions <a>–<b> of <N> (<theme>)`, with follow-ups extending the block and over-long remainders splitting into the block's next turn. Step 1 puts the whole interview up front: a block map (6 themes with per-block question ceilings, N computed from real detection facts) and `❓ Q1.0 — Run setup how?` offering "ask me" or "skip the wizard". Skip resolves every question to its ➡️ recommendation (state dir, harness, toggles, placement, disposition, tiers, git, mirror all enumerated), walks steps 2–7 silently, still shows the confirmation gate with the complete write list (ground rule 3 intact), executes, and ends with the `Setup applied (wizard skipped — every recommended default):` summary pointing at `bootstrap/README.md`'s Configuration reference and the rerun-a-single-setting escape.
- **Explained toggles, gate retired (todos 18+19, decisions 4+15+16).** Step 4's combo now reads `recommended: research ON · UI phase OFF` above a one-breath preamble explaining each toggle (what it does, why the recommendation; `ui_safety_gate` called out as retired-declared-never-consumed). The customize path asks `research` then `ui_phase` one at a time, each with its own one-breath preamble. The closing persistence clause names `research`/`ui_phase` only and never `ui_safety_gate` (retired in phase 08, todo 18; stale keys ignored, rerun repair adds the retirement note).
- **Harness key + retirement sync across the four files (todo 21 bootstrap half, decision 7; todo 18).** Step 3b gains the persistence paragraph: `"harness": "<token>"` written for named non-pi harnesses only (pi absent default; rerun back to pi removes the key; custom writes nothing; dispatch.sh consumes it — full row 08-06). The persistence-rules table gains the `harness (named, non-pi)` row; the gate's CONFIG line gains `[+ harness]`; rerun item 3 gains "a harness change re-asks step 3b's question" plus the stale-`workflow.ui_safety_gate` repair contract (top-level `retired` array, gate line `update … — retirement note for the ignored ui_safety_gate`, stale key left in place). `bootstrap/templates/config.json` is now exactly `{"workflow": {"research": true, "ui_phase": false}}`. `bootstrap/templates/README.md`'s key list names `harness` and the config convention gains the retirement sentence; `bootstrap/README.md` drops the live `ui_safety_gate` row, gains the Retired-key paragraph, and its "It's working if" bullet now asserts `harness` among documented defaults and no `ui_safety_gate`.
- **Shared machinery guarded.** `bash scripts/auto-selftest.sh` → `SELFTEST PASSED (64 checks)` after all edits — the selftest gate holds.

## Task commits

1. **bootstrap/SKILL.md — themed question blocks + the skip-the-wizard escape** — `66fed2d` feat(08-05): bootstrap wizard themed question blocks + skip-the-wizard escape (todo 15, decision 13)
2. **bootstrap/SKILL.md step 4 — one-breath per-toggle preamble; gate retired** — `9bc9978` feat(08-05): step 4 toggles — one-breath per-toggle preamble, ui_safety_gate retired (todos 18+19, decisions 4+15+16)
3. **harness key persistence + rerun retirement note + config template/README sync** — `1b3acc8` feat(08-05): harness config key + ui_safety_gate retirement across SKILL, template, READMEs (todo 21 bootstrap half, decision 7; todos 18, decisions 16)

## Files created/modified

- `bootstrap/SKILL.md` — ground rule 2 (themed blocks, running count), step 1's block map + skip escape + applied summary, step 3b's harness-persistence paragraph, step 4 reworked (preambles, gate-free combo, customize path), persistence-rules `harness` row, gate CONFIG `[+ harness]`, rerun item 3's harness re-ask + `retired`-note repair
- `bootstrap/templates/config.json` — the scaffold's workflow block reduced to `research: true, ui_phase: false` (gate key gone)
- `bootstrap/templates/README.md` — `config.json` key list gains `harness`; config-convention paragraph gains the `ui_safety_gate` retirement sentence
- `bootstrap/README.md` — config-reference `workflow.ui_safety_gate` row deleted, Retired-key paragraph added after the `github.mirror_issues` note, "It's working if" bullet gains `harness` + "no `ui_safety_gate` (retired)"

## Decisions & deviations

Followed the plan as written — all three tasks' edits applied verbatim against the plan source, each task verified (BOOTSTRAP-BLOCKS-OK, BOOTSTRAP-TOGGLES-OK, BOOTSTRAP-CONFIG-SYNC-OK) and committed atomically with the plan id.

One deviation, forced by the plan's own internal inconsistency (see frontmatter): Task 3's Retired-key paragraph in `bootstrap/README.md` could not simultaneously carry the plan's exact `**Retired key:** ` opening and satisfy the plan's verify grep for the contiguous `Retired key: `workflow.ui_safety_gate``. The verify is the binding gate; the closing `**` was repositioned to wrap label+key so every other character is byte-exact and the verify's literal matches. No other deviations.

Mirror note: the per-task mirror progress calls succeeded when invoked per the established main-checkout form (`[08-05] T1–T3 ✓` on issue #101); the worktree-relative invocation from the prompt's literal path reports `mirror: off` because the worktree holds the suite at root with no `.planning` — recorded here, never-block honored.

## Next phase readiness

Ready for 08-06 (the harness key's dispatch-side consumption): `runs-dir.sh` query, `dispatch.sh` spawn mapping, the README's Configuration-reference `harness` row, and selftest case 21. The bootstrap side of the contract is landed — `"harness"` is persisted for named non-pi choices, the retirement of `ui_safety_gate` is total on the bootstrap surface, and the wizard's interview (blocks, counts, skip escape) is in place. Selftest green (64 checks) at the final commit.
