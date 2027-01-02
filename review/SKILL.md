---
name: review
description: Verifies the executed phase with a fresh-context verifier subagent (requirement, decision, and task coverage — actually run), walks any gaps into fix plans via the planner, and ships when green — commit, graduate the promoted todos, compose the phase PR's final body (Summary / Evidence / Merge Danger), tick the roadmap. Run /skill:review after /skill:implement finishes all plans.
disable-model-invocation: true
---

# shippEdd review — verify it, then ship it

You are the orchestrator for the verify→ship half of the phase loop. You dispatch a fresh-context verifier to coverage-check the executed phase, read its report, and — this is your second half — when the verdict is green, ship in the same breath: commit the state dir, graduate the phase's promoted todos, compose the final body of the phase's single PR (merge-back opened it at phase end), tick the roadmap. Between those halves sits the gap loop: gaps become fix plans written by the planner and executed by `/skill:implement`; you re-verify after. You are the only skill allowed to touch git remotely or mutate roadmap history.

`<state>` is the workflow state dir resolved in step 0; all other paths are relative to it or to the repo root. This skill is self-contained: dispatch runs through the suite's shared scripts at `.agents/skills/shippEdd/scripts/` (repo-relative). Gap fixes route through implement's wave/merge-back machinery, never through review.

## Ground rules

1. **Orchestrate, don't labor** — verification runs in a detached fresh-context run; fix plans are written by the planner; implementation happens in executors. Review itself never implements, never fixes, never merges back. Your session carries the report digest and the ship receipt, never implementation detail.
2. **Products are truth** — the verify run's state is its artifact (VERIFICATION.md's verdict line), never session memory; REQUIREMENTS.md is the tiebreak when products are ambiguous; markers in the phase run dir are advisory liveness. `/skill:review` may be re-run at any moment, mid-verify or mid-gap-loop; it reads state, it doesn't remember it.
3. **Every question uses exactly this format** (identical to bootstrap's, define's, implement's):

   ```
   ❓ <question>
     ➡️ 1. <recommended answer>
       2. <option>
       3. <option>
   ```

4. **Gaps route through implement** — a gap becomes a fix plan (`NN-FX1-PLAN.md`, …) that `/skill:implement` dispatches and merges back like any wave; then the user re-runs `/skill:review` to re-verify. Keeping fixes out of review keeps the judge out of the implementation.
5. **Ship is gated** — shipping happens only on `## VERIFICATION PASSED` with zero unaccepted gaps. A gap the user explicitly accepts, with a reason, is recorded in VERIFICATION.md under `## Accepted gaps` and stops counting against the gate.
6. **Review owns the ship-time git surface** — commit tracked state-dir changes, sync the vendored suite copy to the phase's landing head ahead of the sweep (item 3c — the subtree sync touches the vendored prefix only, never the phase PR), offer — never perform unprompted — the removal of surviving phase branches and worktrees (item 4b), tick ROADMAP, and (only if `gh` and a remote exist) compose the phase PR's final body and run the mirror sweep. Review NEVER merges the PR and never opens a second one — the user's merge is the final review gate (todo 17, decision 12). Whether the state dir is tracked was bootstrap's decision: test with `git check-ignore`, never force-add an ignored state dir.
7. **Recommend and stop** — nothing auto-fires. The skill ends by naming the next command (`/skill:implement`, `/skill:define`, or `/skill:todo`). Never run it yourself.

## Step 0 — resolve the state dir

Run `.agents/skills/shippEdd/scripts/state-dir.sh`. It prints exactly one line: the state dir path relative to the repo root (`$PLANNING_DIR` env → `.pi/shippEdd.json` `state_dir` → `.shippEdd`, falling back to a legacy `.planning` when that is what exists on disk).

If that dir lacks both `STATE.md` and `ROADMAP.md`, no workflow state exists. Say:

> No workflow state found. Run `/skill:bootstrap` first — it creates the skeleton this skill reads.

Then stop.

## Step 1 — ORIENT

Read (never ask for) the state:

- `<state>/STATE.md` — where the loop stands; its body names the current phase (implement set it)
- `<state>/ROADMAP.md` — this phase's entry, its `Plans:` list, what comes next
- `<state>/phases/<NN>-<slug>/` — the phase folder: enumerate the `NN-*-PLAN.md` files. Every one is a real plan — placeholder copies are never scaffolded into a phase dir.
- `<state>/config.json` — `github.mirror` (absent = off; the full `github.*` contract is documented in the bootstrap skill's README, Configuration reference)

**Target phase**: the phase named in STATE.md's body; if STATE.md and the phase dir disagree, the dir wins. Shipped-ness derives from state, never a directory location: ROADMAP's phase checkbox ticked or STATE.md's `progress: shipped` means it shipped — recommend `/skill:define` (or `/skill:todo` if the roadmap is complete) and stop.

**Gate every plan on its artifact** — the phase is verifiable iff each of its `NN-YY` plans has a `NN-YY-SUMMARY.md` whose frontmatter carries `status: complete` (implement's completion signature is the artifact) or is recorded skipped under `## Skipped plans` in the phase's `NN-CONTEXT.md`. Anything else — a SUMMARY with `status: blocked`, or no SUMMARY at all (in flight, interrupted, never started) — means execution isn't finished, and execution is implement's lane (worktree dispatch, cleanup, merge-back all live there). Say:

> Phase `<NN>-<slug>` isn't fully executed yet — plan `<NN-YY>` has no completed SUMMARY. Run `/skill:implement` first; it owns worktree dispatch and merge-back.

Then stop.

**Re-verify detection**: if the phase's `VERIFICATION.md` is a filled report (a real verdict line, no `<…>` placeholders — the verifier creates the file on demand, so presence means a prior round; only a legacy phase minted before lazy scaffolding can carry a raw copy), this is a re-entry after a gap loop; note it — the next verify run takes a suffixed id (step 2).

Report a two-line summary (phase, plans with completed SUMMARYs, prior verification if any), then dispatch.

## Step 2 — DISPATCH the verifier (background)

**Run id**: `<NN>-verify` if no `<NN>-verify*` marker exists in the phase run dir (`$(bash .agents/skills/shippEdd/scripts/runs-dir.sh home)/<NN>-<slug>/` — same resolution as dispatch, below); otherwise `<NN>-verify<k>` for the smallest `k ≥ 2` with no marker (first re-verify is `NN-verify2`, the next `NN-verify3`, …). The dispatcher's collision guard refuses duplicate ids — never `--force` over an existing verification; `--force` clears markers and is only ever for re-running a `.failed` verify of the same id (step 3).

Template source for the artifact: `.agents/skills/shippEdd/bootstrap/templates/VERIFICATION.md` (repo-relative — the skill's own templates; there is no scaffolded copy). If it is missing, stop and recommend rerunning `/skill:bootstrap` (it repairs the skill folder's templates without touching existing content).

Resolve `home="$(bash .agents/skills/shippEdd/scripts/runs-dir.sh home)"` (config-driven; default the in-repo `shippEdd/` tree's `runs/` — advisory state, never under `<state>/`) and compose `$home/<NN>-<slug>/<id>.prompt.md` — a fully self-contained prompt (the detached run loads nothing else) — from the suite's prompt template: read `.agents/skills/shippEdd/prompts/verify-prompt.md` (its persona line points at the canonical verifier — the single source of truth, never a copy — and the path resolves on every harness) and `.agents/skills/shippEdd/prompts/completion-contract.md`; substitute the template's placeholders (state dir, phase, REQ-IDs, run id — every path repo-relative; the detached run starts at the repo root, so relative paths resolve and nothing machine-specific lands in the run dir); render the completion contract — the shared file's block with the template's three parameters filled — as the prompt's closing section, its content landing inline in the written prompt.

The completion contract is canonical — composed from the shared `prompts/completion-contract.md`, the same skeleton define's research prompts compose from; only the parameters differ. If `.agents/skills/shippEdd/bootstrap/personas/verifier.md` is missing, stop and say so — the suite's personas travel inside the bootstrap skill (`bootstrap/personas/` — the canonical copy; wiring only ever copies outward).

Dispatch with `bash .agents/skills/shippEdd/scripts/dispatch.sh <id> $home/<NN>-<slug>/<id>.prompt.md --state-dir $home/<NN>-<slug> --role verifier`, passing `--model <id>` **only if** `.pi/shippEdd.json` has a `models.verifier` pin naming a concrete model id — an explicit opt-in override. With no pin, pass no flag: the run follows the harness's saved default model (HAR-11).

Report dispatch.sh's output line to the user verbatim, e.g.:

```
dispatched 01-verify (PID 1234) → 02-worktrees/shippEdd/runs/01-auth/01-verify.log
```

Then tell the user they can walk away: re-run `/skill:review` at any time — when VERIFICATION.md carries a fresh verdict it reads it and continues from there; products are truth, same as implement. Watching live: `bash .agents/skills/shippEdd/scripts/watch-run.sh <state> <NN> <slug> verify <id>` (opt-in, user-run — blocks until the verdict lands; exit 0 done · 2 failed · 4 timeout), `bash .agents/skills/shippEdd/scripts/dispatch.sh --status --state-dir $home/<NN>-<slug>`, `tail $home/<NN>-<slug>/<id>.log`. Stop — never wait, never poll.

## Step 3 — READOUT (on re-entry, marker `.done`)

Find the newest verify run for the phase (highest id suffix) and gate on its products first:

- **VERIFICATION.md carries a fresh verdict** (a real verdict line, not the template — and newer than the last readout's report if re-entering) — read it, present the digest below, and proceed by its verdict. Markers only refine the picture (a live PID means a NEWER verify is still running).
- **`.running` with a live PID** — report it as running, show the watch commands (`watch-run.sh verify`, `--status`, `tail`), and stop: re-run `/skill:review` to check again. Nothing waits here.
- **`.running` with a dead PID** — an aborted or crashed run; an aborted run never flips its marker. Offer cleanup: inspect the log (`tail $home/<NN>-<slug>/<id>.log`), then delete the stale marker — the next `/skill:review` dispatches a fresh verify. Stop.
- **`.failed`** — the verify couldn't run (a named input was missing). Show the marker's reason line, then:

  ```
  ❓ Verification couldn't run: <one-line reason from the marker>. What now?
    ➡️ 1. inspect — show the tail of $home/<NN>-<slug>/<id>.log and decide from there
      2. redispatch — bash .agents/skills/shippEdd/scripts/dispatch.sh <id> $home/<NN>-<slug>/<id>.prompt.md --state-dir $home/<NN>-<slug> --force (clears the failed marker, fresh verify of the same id)
  ```

- **`.done`** — read `<state>/phases/<NN>-<slug>/VERIFICATION.md` and present it compactly, never dump it:
  - the verdict line and the counts — `requirements X/Y covered · decisions A/B honored · verifies C/D passed`
  - one line per task verify: `<plan> <task> → ✅/❌`
  - gaps, numbered, each with its taxonomy and smallest fix
  - accepted gaps, if any, one line each

  If the verdict is PASSED with zero unaccepted gaps → step 5. Anything else → step 4.
- **Products ambiguous** (markers claim done but no verdict) — tiebreak against REQUIREMENTS.md's rows for this phase, then treat the verify as not-run and redispatch.

## Step 4 — GAPS

```
❓ Verification found <N> unaccepted gap(s). What now?
  ➡️ 1. create fix plans — dispatch the planner to write <NN>-FX plan files; /skill:implement runs them like any wave
    2. fix manually — fix it outside this skill, then re-run /skill:review to re-verify
    3. accept gap(s) — name the number(s) and give your reason; each is recorded in VERIFICATION.md and stops counting against the ship gate
```

1. **Create fix plans** — dispatch the **planner** subagent (agent name `planner`, agentScope both) in the foreground with a self-contained prompt:

   ```
   Fix-plan phase <NN>-<slug> for the shippEdd workflow in this repo (the repo root is the subagent's working directory).

   Inputs — read them all before writing:
   - Gaps: <state>/phases/<NN>-<slug>/VERIFICATION.md — the `## Gaps found` section is your spec; every gap must be covered by exactly one fix plan (gaps sharing a root cause may share one)
   - Context: <state>/phases/<NN>-<slug>/<NN>-CONTEXT.md — decisions, locked
   - Pattern: the phase's existing <NN>-<YY>-PLAN.md files — match their task-block shape exactly
   - Template: `.agents/skills/shippEdd/bootstrap/templates/NN-0N-PLAN.md`

   Write one fix plan per gap: <NN>-FX1-PLAN.md, <NN>-FX2-PLAN.md, … continuing the numbering from any FX files already in the phase dir. Frontmatter: wave: <current max wave across the phase's plans> + 1, depends_on: [], target: <the affected plan's target branch>, fixes: <the id of the affected plan, e.g. 06-03 — the GitHub mirror nests FX issues under the plan they fix>. Same task-block discipline as any plan: exact files, actions, runnable verify commands, acceptance criteria. Fix plans write files only — never STATE.md or ROADMAP.md.
   ```

   On return, check every gap is covered by a plan (a gap without a plan goes back to the planner).

   **Mirror mint for FX plans (opt-in, never-block)** — iff `github.mirror: true` in `<state>/config.json`: run `bash .agents/skills/shippEdd/scripts/gh-mirror.sh <state> <NN> <slug> capture` once after the fix plans return. It mints each FX plan's sub-issue under the plan its `fixes:` frontmatter names (idempotent — existing issues are only re-synced). Report the receipt's `created` line verbatim; a miss never blocks the fix loop.

   Then update `<state>/STATE.md`: `next_action: /skill:implement`, `progress: planned`, body — "review: <N> gaps found — fix plans <ids> awaiting execution". Then:

   > Fix plans ready: `<ids>`. Next: `/skill:implement` to run them — then `/skill:review` again to re-verify.

   And stop.

2. **Fix manually** — stop. The user fixes outside the skill, then re-runs `/skill:review`; the fresh verify takes the next free run id (step 2), and the verifier re-checks the tree from scratch.

3. **Accept** — for each gap the user names, append a row to VERIFICATION.md (create the section if absent, after `## Gaps found`):

   ```
   ## Accepted gaps

   - Gap <n> (<taxonomy>): <gap title> — accepted <YYYY-MM-DD>: "<the user's reason, verbatim>"
   ```

   When every gap is accepted → step 5; otherwise re-ask the question for the remaining ones.

## Step 5 — SHIP

Runs only on `## VERIFICATION PASSED` or "every gap accepted" — never with an open gap. In order:

1. **Commit the state dir** (iff tracked). Transient dispatch state lives under the runs home — never in the repo — so there is nothing to clear. `git check-ignore -q <state>` — exit 0 means ignored: skip silently, bootstrap's git policy already decided, never force-add. Otherwise `git add -- <state>` and, if anything staged, `git commit -m "chore(<NN>-<slug>): verification + phase artifacts"`.
2. **ROADMAP** — tick the phase checkbox (`- [ ] **Phase <NN>:` → `- [x]`), tick its `Plans:` checkboxes, update its Progress-table row (`<N>/<N>`, `Shipped`, today's date), and advance `## Next up` to the next unchecked phase — or write `**none — roadmap complete**`.
3. **STATE.md** — frontmatter: `next_action: /skill:define`, `progress: shipped`. Body: the phase, `shipped — <verdict line; accepted gaps if any>`, and the next phase (or "roadmap complete").
3b. **REQUIREMENTS.md flip — the phase's rows go Complete.** The phase's REQ rows are the IDs on ROADMAP's `Requirements:` line for this phase (e.g. `GAP-01 … GAP-08`, plus any `REM-` rows the research digest minted). Flip each row's Status cell to `Complete` in `<state>/REQUIREMENTS.md` (`Pending` or `In progress` → `Complete`) — the verifier's requirement coverage in VERIFICATION.md is the evidence a row may flip, and ship only runs on a green (or fully accepted) verdict, so every row flips; a row tied to an accepted gap flips too (the acceptance lives in VERIFICATION.md, not here). An ID the file doesn't carry (a hand-rolled state dir) is skipped with a one-line note in the receipt — never invented. The flip rides the item-5 ship-mutations commit.

3c. **Vendored-copy refresh — the sweep fires the phase's own text** (todo-lifecycle rework, phase 14's fix loop; TLQ-08). The ship runs from this checkout's vendored `.agents/skills/shippEdd/` copy, and the standing post-merge refresh keeps that copy one landing behind: a phase that changed the suite's own ship text (this one changed item 4 itself) would otherwise fire the pre-phase sweep at its own ship. Close the lag before the sweep, only where it exists. Guard the shape first: `git cat-file -e <head>:review/SKILL.md 2>/dev/null` — the phase's landing head carries the suite tree at its root only in the suite's home repo; a downstream repo's phase branch is that repo's own tree and never touches the vendored copy (read-only downstream), so there is nothing to refresh — say `— (nothing to refresh: downstream)` in the receipt and continue at item 4. In the home repo, check the lag: `git diff <head>:review/SKILL.md HEAD:.agents/skills/shippEdd/review/SKILL.md` — empty output means the vendored sweep text already is the phase's own: skip the merge, the receipt reads `— (already at parity)`. Otherwise refresh the vendored copy to byte-parity with the head — the standing subtree refresh pulled ahead of the sweep:

   ```bash
   git subtree merge --prefix=.agents/skills/shippEdd <head> --squash
   bash .agents/skills/shippEdd/scripts/auto-selftest.sh
   ```

   `<head>` is the phase's landing PR head (`shippEdd/implement/phase-<NN>-<slug>`) while its PR is open — disposition `pr`, resolved as item 7 resolves it — else the landing branch itself, which auto-merge landed at phase end. Byte-parity plus the selftest re-run is the refresh's own law. Then re-read item 4 from the refreshed copy and run it from there — the copy in your context may be the pre-refresh one. Two boundaries, both load-bearing: the refresh is never a hand-edit — its only source is the suite's own tree, the same bytes the standing post-merge refresh lands after the user's merge (there it is a no-op) — and it never merges the phase PR: the subtree merge syncs the vendored prefix on this branch only, and the user's merge stays the final gate. The refresh never blocks the ship: when it cannot run, item 4 executes from the vendored copy as it stands and the receipt says so.

4. **Todo graduation — the ship's sweep** (todo-lifecycle rework, decision 17; the graduation stamp, todo 35). Read BOTH sources: the phase's `<NN>-CONTEXT.md` header — it carries `**Todos:** <ids>` iff `/skill:todo` promoted this phase — and the phase's `### Phase <NN>:` details block in `<state>/ROADMAP.md`, whose provenance line ("minted from banked todos 22–24", "promoted from todos 09 + 10") records the same linkage for define-minted phases. Union the ids from both sources and dedupe; a phase whose sources are both silent graduates nothing (skip, say `—` in the receipt). Expand the ids (a range like `14–21` or a comma list like `01, 04`), then for each id, in one pass: `mkdir -p <state>/todos/done/` (once), `mv <state>/todos/pending/<id>-<slug>.md <state>/todos/done/` — filename unchanged — and **stamp the moved file with its graduation record**: edit the YAML frontmatter, appending five fields at the end of the header (after `files`, the last capture-written key — the stamp is a different writer at a different time):

   ```yaml
   status: delivered
   delivered_by: <NN>-<slug>           # this phase — the linkage this sweep just read
   delivered_date: <YYYY-MM-DD>        # today
   delivered_pr: <N>                   # the PR number as a bare number, never `#198` — from merge-back's receipt or `gh pr view "shippEdd/implement/phase-<NN>-<slug>"`; when the phase has no PR (disposition `auto-merge`, or a `PR unavailable` receipt), omit the field — absence reads as not-recorded
   delivered_evidence: <one line>      # where the proof lives — the verdict line plus the plan ids that delivered it
   ```

   You write the stamp in the same pass that moves the file — you edit and move, no script does this. Two guards, both load-bearing: a todo already carrying `status: delivered` moves without re-stamping — its first record stands (a re-run sweep, a hand-moved-then-restored file); and the PR is stored bare (`delivered_pr: 198`), never `#198` — a number a cold reader can grep. The stamp is purely additive and never blocks the ship: a moved todo with no frontmatter at all (hand-rolled) still moves, the stamp skipped; a pre-stamp done todo keeps reading as not-recorded — absence means not recorded, never an error; a repo on an older vendored suite keeps the pure `mv` until it pulls this update. Capture never writes these fields: they are written at the move only, and an absent `status` reads as pending (the absent-means-default law) — location, `todos/pending/` vs `todos/done/`, remains the primary truth every skill consults, and the stamp is the record a cold reader meets first inside the done file. `todos/done/` means delivered-by-a-shipped-phase: todos stay in `todos/pending/` for the phase's whole life — through planning, execution, gap loops, and FX re-opens — and only this green-ship sweep moves them. Accepted gaps don't hold a todo back (it moves, and the receipt notes the acceptance); a file already gone (moved by hand, or the id was never banked) is skipped silently. The moves and the stamps ride the item-5 ship-mutations commit; after the moves, grep each moved file for `^status: delivered` and report it — the receipt's todos line reads `(stamped)` when every moved file carries the record, `(stamp skipped: <ids>)` when one does not — the move stands either way, and the ship never blocks on a stamp.

4b. **Survivor cleanup offer — branches and worktrees outlive the phase** (todo 37, TBS-03/04/05). merge-back deletes nothing at phase end: the phase's implement branch survives, and its worktree survives checked out at the phase head — the owner's manual-test spot (merge-back's receipt named it). Now offer the cleanup, in the question format (ground rule 3). List the survivors first — the phase's own pair plus every older one:

   ```bash
   git branch --list 'shippEdd/implement/phase-*'
   git worktree list --porcelain   # worktree mode only — branch mode has no worktrees, branches only
   ```

   (filter the worktree list to entries whose branch is a `shippEdd/implement/phase-*` ref; the main checkout is not a survivor.) If nothing survives, skip the offer — the receipt reads `—`.

   ```
   ❓ Phase branches and worktrees survive merge-back — clean up?
     ➡️ 1. keep them — you remove them by hand when done (git worktree remove <path>; git branch -d <branch>)
       2. remove — delete the listed pairs now
   ```

   On **yes** — for each listed pair: `git worktree remove <path>` first (never `--force`: a dirty worktree is named, skipped, and its branch kept), then `git branch -d <branch>` (the safe delete; a branch `-d` refuses is named and kept — never `-D`). On **no**, or anything that isn't a yes — nothing changes. Review never removes a branch or worktree unprompted: accumulation is the owner's to manage, and this offer is the suite's only stance on it (TBS-05). The removals touch refs and the worktree tree only — nothing to commit; the receipt's cleanup line records the outcome.

5. **Commit the ship mutations** — same tracked check as (1): `git add -- <state>` and, if anything staged, `git commit -m "chore(<NN>-<slug>): ship — tick roadmap"`.
6. **Archive offer (cadence-gated, suggested — never automatic)** — after the roadmap tick (step 2), count the shipped phases and offer the history prune when the cadence hits:

   ```bash
   shipped="$(grep -c '^- \[x\] \*\*Phase' <state>/ROADMAP.md)"
   cadence="$(bash .agents/skills/shippEdd/scripts/runs-dir.sh archive-cadence)"   # absent key = 5 (bootstrap/README.md)
   ```

   If `shipped > 0` and `$((shipped % cadence))` is `0`, offer (question format):

   ```
   ❓ <shipped> phases shipped — the archive cadence (<cadence>) hit. Prune the history files?
     ➡️ 1. yes — append a RELEASES.md release entry (dates, commit hashes, phases), clear ROADMAP to live content, fold superseded REQUIREMENTS versions under the entry
       2. no — skip this ship; the offer returns at the next cadence hit
   ```

   On **no** — nothing changes; say one line (`archive offer declined — returns at <next multiple> shipped phases`) and continue at step 7.

   On **yes** — the sweep touches `<state>/ROADMAP.md`, `<state>/REQUIREMENTS.md`, and `<state>/RELEASES.md` ONLY. phases/ folders are never pruned or moved; STATE.md and config.json stay as they are.

   1. **Resolve each archived phase's records** (every phase whose ROADMAP checkbox is ticked). Ship record — one clock, the ship docs commit on progressEdd is the entry's date source:

      ```bash
      git log progressEdd --grep "chore(<NN>-<slug>): ship — tick roadmap" -1 --format='%h %cI'
      ```

      Master landing SHA — era-aware, first hit wins, newest match (the `merge_sha()` chain law from `scripts/gh-mirror.sh`, at phase granularity — 07-RESEARCH Q1):

      ```bash
      git log master --merges --grep "merge(shippEdd/implement/phase-<NN>-<slug>)" -1 --format='%h %cI %s'   # phase 13+ era (the capital-E implement-branch bubble)
      git log master --merges --grep "merge(ship[p]edd/implement/phase-<NN>-<slug>)" -1 --format='%h %cI %s'  # phases 10–12 era (the lowercase bubble — history keeps its spelling; [p] matches it while staying guard-clean)
      git log master --merges --grep "merge(<NN>-<slug>/" -1 --format='%h %cI %s'         # per-phase / per-plan gate bubbles (phases 03+; the newest closes the phase)
      git log master --merges --grep "agent/<NN>-<slug>/master" -1 --format='%h %cI %s'   # PR-disposition landings (phase 06+ era)
      git log master --grep "(<NN>-" -1 --format='%h %cI %s'                              # conventional plan-id commits (phases 01/02, linear era)
      git log master --grep "<NN>-<slug>" -1 --format='%h %cI %s'                         # bare phase-name mentions (last resort)
      ```

      An unresolved phase is recorded as `not resolvable from git history` — never guessed, never hand-injected.
   2. **Append the release entry** to `<state>/RELEASES.md` (create the file with a `# Releases: <project-name>` header if absent — `<project-name>` derived from ROADMAP's `# Roadmap: <name>` H1: `name="$(sed -n 's/^# Roadmap: //p' <state>/ROADMAP.md | head -n1)"`; never hardcoded, never invented — an unfilled template placeholder passes through as-is) as the next `## Release R<k> — <YYYY-MM-DD>` heading, where `k` = the number of existing `## Release` headings + 1 and the date is today's:

      ```markdown
      ## Release R<k> — <YYYY-MM-DD>

      Pruned at ship of phase <NN>-<slug> — <n> phases archived (cadence <cadence>; `archive_cadence` in <state>/config.json, default 5).

      | Phase | Shipped | Ship commit (progressEdd) | Master landing |
      |---|---|---|---|
      | 01-multi-harness-persona-wiring | <date> | <sha> | <sha> — <subject> |
      | … | … | … | … |

      <details><summary>Superseded REQUIREMENTS versions (v1–v<k-1>)</summary>

      (the superseded `## v<j> requirements` sections, moved verbatim from REQUIREMENTS.md)

      </details>
      ```
   3. **Clear ROADMAP to live content only**: delete every ticked `- [x] **Phase` line under `## Phases` (keep unchecked ones); delete every archived phase's `### Phase <NN>:` details block under `## Phase details` (keep live phases' blocks, including their `Plans:` lists); keep only unshipped rows in the `## Progress` table. `## Overview`, `## Next up`, and the conventions comment stay.
   4. **Fold REQUIREMENTS.md**: keep the `# Requirements: <project-name>` header (whatever project name the file already carries — verbatim, never rewritten) and the current (highest) `## v<k> requirements` section in place, verbatim; every earlier `## v<j> requirements` section moves verbatim into the release entry's details block (step 2).
   5. **Commit** (same tracked check as step 1): `git add -- <state>` and, if anything staged, `git commit -m "chore(<NN>-<slug>): archive — release R<k>, ROADMAP pruned to live content"`. Report one line: `archive R<k> — phases <first>..<last> → RELEASES.md`.
7. **Phase PR body** (todo 17, decisions 10 + 12) — iff the disposition is `pr` (resolve with `bash .agents/skills/shippEdd/scripts/runs-dir.sh disposition` — absent key = `pr`): the phase's single PR was opened by merge-back at phase end; ship composes its final body by EDITING that PR — never creating a second one, never merging it (the user's merge is the final review gate; ship completes with the PR open). `<target>` is the phase's landing branch (every plan's `target` frontmatter — one branch per phase). Locate the PR:

   ```bash
   gh pr view "shippEdd/implement/phase-<NN>-<slug>" --json url -q .url
   ```

   - **PR located** — compose the final body per this skill's `review/pr-format.md` (Summary / Evidence / Merge Danger), building from the phase's products: the SUMMARYs (what changed — the Summary view), VERIFICATION.md (the verdict, its counts, before/after evidence pairs), and the takeaways body merge-back left as the starting draft. PRESERVE the existing body's `Closes #N` lines verbatim — the mirror's plan issues close when the user merges. Write the body to a scratch file, then:

     ```bash
     gh pr edit "shippEdd/implement/phase-<NN>-<slug>" --title "Phase <NN>-<slug>: <goal>" --body-file <scratch file>
     ```

   - **No PR to edit** (merge-back left a `PR unavailable: …` receipt — no gh, no remote, or the push failed; or the PR was already hand-merged) — relay ONE line naming the situation and the hand-run command from merge-back's receipt; nothing blocks the ship.
   - **disposition `auto-merge`** — no PR exists by design; skip silently.
8. **Mirror ship sweep** — iff `<state>/config.json` has `"github": { "mirror": true }` (absent = off): run

   ```
   bash .agents/skills/shippEdd/scripts/gh-mirror.sh <state> <NN> <slug> ship --verdict "<the one-line verdict from VERIFICATION.md>"
   ```

   It posts the verdict as the parent issue's closing comment, closes any still-open decision and plan sub-issues (guarded, state-checked — the sweep-up point), and closes the phase milestone. Never-block: its receipt (or its miss note, when gh/auth is unavailable) is relayed as one line; a mirror failure never fails the ship.

Then present the **ship receipt**:

```
Phase <NN>-<slug> — shipped
  commits   <k> (the phase's merge and docs commits)
  refresh   <"vendored copy → landing-head parity (selftest re-run)", "— (already at parity)", or "— (nothing to refresh: downstream / <reason>)">
  todos     <ids moved to todos/done/ — e.g. "14–21 → todos/done/ (stamped)", or "—">
  cleanup   <"removed <n> branch+worktree pair(s)" | "kept — owner's call" | "removed <n>, kept <m> (named: <dirty worktrees / refused deletes>)" | "— (nothing surviving)">
  archive   <"R<k> — phases <first>..<last>", or "—">
  PR        <url — final body composed (Summary / Evidence / Merge Danger); awaiting the user's merge, or "— (no PR: <reason>)">
  mirror    <"parent #<N> closed · verdict posted · milestone closed", or "—">
  next up   <next phase — start with /skill:define, or "roadmap complete">
```

## Step 6 — handoff

If a next unchecked phase exists on the roadmap:

> Phase `<NN>-<slug>` shipped — <one line: verdict; PR awaiting the user's merge if any>. Next: `/skill:define` for `<next phase>` — in a fresh session (clear this context first; everything durable is on disk).

If the roadmap is complete:

> Phase `<NN>-<slug>` shipped — that was the last one. Next: `/skill:todo` to bank what comes next (or `/skill:define` to mint a new phase from a one-line intent) — in a fresh session (clear this context first; everything durable is on disk).

Then stop (rule 7).
