---
status: complete
duration: 8min
key-files:
  created:
    - prompts/codebase-scan.md
  modified:
    - bootstrap/personas/researcher.md
    - bootstrap/personas/planner.md
    - bootstrap/templates/NN-RESEARCH.md
    - bootstrap/SKILL.md
requirements-completed:
  - GAP-02 (core + consumers) — the routine itself landed: the shared static MODE B prompt (pr-format pattern) dispatched through the unchanged dispatch.sh, bootstrap's one-time offer re-pointed (decline → define's stub net), and the stub-means-absent contract taught to both personas; define's stub-net trigger and the first live run are 09-03/09-04 work by the plan split
  - GAP-03 (flag surfaces) — the map-impact vocabulary is law in the RESEARCH template's frontmatter and the researcher persona's MODE A rule (none | drift | planned, an observed fact; define decides what fires); define's digest handling of the flag is 09-03 work by the plan split
key-decisions:
  - "Plan text applied verbatim — prompts/codebase-scan.md is byte-identical to the plan's content block (diff-proved); all exact-string contracts matched"
  - "Path mapping per the phase-08 convention (see deviations): the plan's installed `.agents/skills/shippEdd/…` file paths land worktree-root-relative on the master worktree; file content keeps the installed form verbatim"
  - "GitHub mirror progress reported after each task commit from the main checkout ([09-01] T1–T3 ✓ on issue #119); no mirror failures"
deviations:
  - "Path-prefix mapping: the plan's <files> paths carry the installed `.agents/skills/shippEdd/` prefix, but the master agent worktree holds the suite at its ROOT (no .agents/ — the cwd convention phase 08's plans state explicitly; 09-01 omits the note). All task paths landed worktree-root-relative (e.g. `prompts/codebase-scan.md`, `bootstrap/SKILL.md`), file CONTENT keeps the installed `.agents/skills/shippEdd/…` invocation paths verbatim, and each verify command was run against the mapped paths — same checks, same strings. The plan's final grep `grep -rl 'prompts/codebase-scan.md' .agents/skills/shippEdd` was run as `grep -rl --exclude-dir=.git 'prompts/codebase-scan.md' .` from the worktree root and lists exactly `bootstrap/SKILL.md` and `bootstrap/personas/researcher.md`"
  - "Task 2, map-impact bullet: the plan's verify greps researcher.md for the literal string `map-impact: none | drift | planned`, but the plan's own verbatim insert text does not carry that contiguous string (its flags are backticked singly: `none`, `drift`, `planned`). Minimum unblocking deviation: the enumeration `map-impact: none | drift | planned` was woven into the inserted bullet — 'Set the artifact's `map-impact` frontmatter — `map-impact: none | drift | planned` (the template's, default `none`):' — every other word of the plan's insert verbatim (bootstrap/personas/researcher.md). Verify never adjusted; it passes as written"
  - "Mirror invocation: the assignment's `bash .agents/skills/shippEdd/scripts/gh-mirror.sh .planning …` resolves only from the main checkout (the worktree holds the suite at root with no .agents/ prefix and no .planning); run identically from the main repo root per the 08-06…08-08 precedent — T1/T2/T3 all posted ✓ on issue #119, exit 0 each"
---

# Plan 09-01 Summary: The one shared codebase-scan routine

The suite's single codebase-scan routine is law: one static MODE B dispatch prompt (`prompts/codebase-scan.md`) launched through the unchanged `dispatch.sh`, the researcher and planner personas plus the RESEARCH template taught the stub-means-absent and map-impact contracts, and bootstrap's brownfield offer re-pointed at the one background scan.

## Accomplishments

- **The routine itself (GAP-02's core, todo 22).** `prompts/codebase-scan.md` — the suite's first shared static dispatch prompt (the pr-format pattern): one run fills all four MODE B probes in place (stack / architecture / conventions / testing under `<state>/codebase/`), follows the persona's mapper discipline, stamps today's date into each `**Mapped:**` line (dropping the `> Stub — …` note; a scan over a filled map is a remap), resolves `<state>`/`<home>` via state-dir.sh/runs-dir.sh, and flips its own marker in `<home>/codebase-scan/` matched by live PID (`kill -0`) — sentinel `## MAP COMPLETE (or ## MAP BLOCKED)`. Byte-identical to the plan's content block (diff-proved).
- **The consumers' contracts (GAP-02 + GAP-03).** The researcher persona's MODE A treats an unfilled `**Mapped:**` stub as absent ("never treat a stub as a map") and sets the artifact's `map-impact` frontmatter — `none | drift | planned`, an observed fact, define decides what fires on it; MODE B is retitled "(one probe, or all four in a scan run)" with the shared-scan paragraph (four artifacts, remap rule) and the output contract now reads "the artifact path(s)". The planner persona's read-state item 5 reads the map "if present and filled". The RESEARCH template opens with `map-impact: none   # none | drift | planned` YAML frontmatter.
- **Bootstrap's one-time offer re-pointed (GAP-02).** Step 8's brownfield block is now the ONE shared scan routine — one background dispatch (`dispatch.sh codebase-scan .agents/skills/shippEdd/prompts/codebase-scan.md --state-dir "$(bash .agents/skills/shippEdd/scripts/runs-dir.sh home)/codebase-scan"`, `--model` only for a concrete `models.researcher` id), the decline option falls to define's stub net instead of the dead wayfind pointer, and the inline-fallback note is gone — the prompt targets the suite's canonical persona, so a differing wired persona never blocks. Step 3's skeleton table row is untouched.
- **Standing regression gate.** `scripts/auto-selftest.sh` ends `SELFTEST PASSED` (23 cases, 75 checks) — the dispatch machinery this plan builds on is untouched and proven.
- **One routine, referenced, never duplicated.** `grep -rl 'prompts/codebase-scan.md'` over the suite tree lists exactly `bootstrap/SKILL.md` and `bootstrap/personas/researcher.md`.

## Task commits

1. **Create the shared static scan prompt (the routine itself)** — `1b2c6dc` feat(09-01): prompts/codebase-scan.md — the suite's one shared static MODE B dispatch prompt (todo 22, decisions 8)
2. **Teach the researcher + planner personas and the RESEARCH template the scan contracts** — `cf6705e` feat(09-01): researcher/planner personas + RESEARCH template learn the scan contracts — stub-means-absent, map-impact flag, one-run scan pointer (todo 22, decisions 8+9)
3. **Point bootstrap's one-time offer at the shared routine** — `f843a3d` feat(09-01): bootstrap's brownfield offer re-pointed at the shared codebase scan — one background dispatch, decline falls to define's stub net (todo 22, decision 8)

## Files created/modified

- `prompts/codebase-scan.md` — created — the suite's one shared static MODE B dispatch prompt (the routine)
- `bootstrap/personas/researcher.md` — MODE A stub-as-absent + the map-impact flag bullet; MODE B scan-run retitle, shared-scan paragraph, "artifact path(s)"
- `bootstrap/personas/planner.md` — read-state item 5: map read only when filled
- `bootstrap/templates/NN-RESEARCH.md` — `map-impact` YAML frontmatter above the heading
- `bootstrap/SKILL.md` — step 8 brownfield block replaced: one background dispatch, stub-net decline, no inline fallback

## Decisions & deviations

Plan text applied verbatim throughout — the scan prompt is byte-identical to the plan's block, and every exact-string old/new pair in Tasks 2 and 3 matched first pass. Three deviations, all recorded in the frontmatter: (1) the plan's file paths use the installed `.agents/skills/shippEdd/` prefix while the master worktree holds the suite at root — the phase-08 cwd convention was applied, paths landed root-relative, content kept the installed invocation paths, and verify commands ran against the mapped paths (including the final reference-uniqueness grep, which lists exactly the two expected files); (2) Task 2's verify demanded the literal string `map-impact: none | drift | planned` in researcher.md, which the plan's own insert text did not carry — the enumeration was woven into the bullet as the minimum unblocking change, all other words verbatim, verify unadjusted and passing; (3) the mirror command's installed path resolves only from the main checkout, so it ran there per the phase-08 precedent (T1–T3 ✓ on issue #119). No other departures; nothing outside the plan's boundary was touched.

## Next phase readiness

Ready for the rest of the phase: 09-02 (review-side lifecycle fixes — orthogonal to this plan), 09-03 (define-side: REQ minting, the stub net that consumes the stub-means-absent contract taught here, map-impact digest handling that fires on the flags defined here), and 09-04 (clarification pacing + the routine's first live run — the prompt exists and is dispatchable verbatim from bootstrap's step 8 command). No blocking state: worktree clean, 3 atomic commits on `agent/09-suite-gap-fixes/master`, selftest green at 23 cases / 75 checks.
