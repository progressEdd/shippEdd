# Requirements: shippEdd

**Defined:** 2026-11-16

## v6 requirements (phase 06: github-mirror)

| ID | Requirement | Phase | Status |
|-------|-------------------------------------------|---------|---------|
| MIR-01 | Opt-in config contract: `<state>/config.json` `github.*` keys — `mirror` (absent = OFF — the one opt-in exception to the absent-means-enabled law), `host` (default `github.com`), `account`, `repo` (`OWNER/REPO`, required when on; the helper never infers it from git remotes at runtime), `labels` (default `["shippedd"]`), `token_env` (headless escape hatch naming an env var — never a secret value in the repo); no secrets stored in the repo; bootstrap owns writing the keys | 06-github-mirror | Pending |
| MIR-02 | Suite-root helper `.agents/skills/shippEdd/scripts/gh-mirror.sh` (thin prose + helper — no gh incantation walls inside SKILL.md bodies): per-call account chain (`token_env` if set → `gh auth token --user <account>` → stored active creds; `GH_TOKEN` for github.com/`*.ghe.com`, `GH_ENTERPRISE_TOKEN` for GHES hosts — global gh state never switched), explicit `-R OWNER/REPO` on every repo-scoped call (never remote inference), a `gh --version` floor gate at 2.94.0 routing older installs to the never-block receipt, and never-block receipts (created/updated/closed/missed + retry command, exit 0) on every path — the local-markdown workflow functions fully with the mirror off or `gh` absent | 06-github-mirror | Pending |
| MIR-03 | Capture sweep at define approval (and every later define touch): one phase parent issue (body = goal + constraints + UI spec + open questions as they stand), one sub-issue per decision row and per plan, plan-issue bodies carrying markdown tasklists keyed `[NN-YY] T<k>`; issue identity = stable title lookup keys (`[NN] phase <slug>`, `[NN] D<n>`, `[NN] plan <NN-YY>`) with GitHub owning the numbers — re-derived from GitHub every run — while local caches (CONTEXT `issue` column, plan frontmatter `issue:`, parent # in the CONTEXT header) are refreshed but never load-bearing; the sweep is idempotent (a re-run repairs a partial mirror) | 06-github-mirror | Pending |
| MIR-04 | Drift re-sync at every define touch: an edited decision/plan → issue body rewritten (preserving already-checked tasklist lines); a dropped or superseded row/plan → issue closed with an explanatory comment; new rows/plans → issues created; FX plans → sub-issues of the plan they fix (via the plan's `fixes:` frontmatter), minted when the FX plan is created | 06-github-mirror | Pending |
| MIR-05 | Progress during implement: each completed task flips its tasklist line on the plan's issue (body fetch → line flip → `gh issue edit --body-file`); an update failure never fails the task — the executor notes it and moves on | 06-github-mirror | Pending |
| MIR-06 | Merge-back mirror path: PR bodies append `Closes #N` for the target's open plan issues (closing keywords fire on default-branch merges); the merged (auto-merge) path performs a guarded, state-checked, idempotent explicit `gh issue close` for any plan issue still open — correct for any target branch; when `gh` fails but `git push` works, the agent branch is pushed anyway with a receipt showing the compare URL; all of it never-block | 06-github-mirror | Pending |
| MIR-07 | Review's ship sweep replaces the v1 audit issue: posts the VERIFICATION.md one-line verdict as the parent issue's closing comment (`gh issue close --comment`), closes any still-open decision and plan sub-issues (guarded, state-checked), and closes the phase milestone (`gh api` PATCH — there is no `gh milestone` command); the `shippedd` label is auto-created per repo via list-then-create, never `--force` against a configured user label; one milestone per phase; ship is the sweep-up point | 06-github-mirror | Pending |
| MIR-08 | Bootstrap setup question + docs: step 7 checks `gh auth status` (and command presence), asks whether to document to GitHub (default local markdown — "primary" is a documentation-surface preference, never a GitHub→markdown write path), links https://docs.github.com/en/github-cli/github-cli/quickstart when gh is absent, and writes the `github.*` config keys on enable; a full config reference lands as a subheading in `bootstrap/README.md` (every key, default, the absent-means-default law and its exceptions, GitHub account binding) with a suite-README cross-link; the old `github.mirror_issues` key is superseded by `github.mirror` and swept from all skills | 06-github-mirror | Pending |
| MIR-09 | Proof, per decision 16: live runs on this repo are primary (gh v2.103.3, account `progressEdd` — the inaugural capture mirrors phase 06's own decisions and plans as real issues, and a re-run proves idempotence) plus minimal fake-gh cases in `auto-selftest.sh` (mirror-off no-op, version-floor gate, capture sweep, tasklist flip, guarded explicit close, pr-body keywords, ship sweep) so offline refresh gates catch regressions. **Amended by decision 20:** the live proof also backfills shipped phases 01–05 — one parent issue per phase plus its plan sub-issues (27 plans), all created closed with each plan's merge-commit SHA resolved from git history (the `merge(<NN>-<slug>/<target>):` gate commits and the earlier per-plan/replay-era formats), per-phase milestones created closed, no decision sub-issues for past phases — proving create-closed and bulk-sweep mechanics beyond phase 06's open tree and seeding the tracker with shipped history, with the backfill idempotence re-run proving zero re-creations | 06-github-mirror | Pending |
| MIR-10 | The phase ends with the vendored refresh: canonical master squash-merged into `.agents/skills/shippEdd/` with byte-parity verification and the required selftest run, carrying MIR-01..09 (the standing convention) | 06-github-mirror | Pending |

## v9 requirements (phase 09: suite-gap-fixes)

| ID | Requirement | Phase | Status |
|-------|-------------------------------------------|---------|---------|
| GAP-01 | REQUIREMENTS.md authorship: define mints REQ rows during grilling (rows here + ROADMAP's `Requirements:` line); review flips statuses to Complete at ship — the promised-then-read-but-never-written half-state ends | 09-suite-gap-fixes | Complete |
| GAP-02 | One codebase-scan routine: researcher MODE B launched from a shared static prompt file (pr-format pattern) through the unchanged `dispatch.sh`; triggers — bootstrap's one-time offer (decline re-pointed to define's auto-fill), define's stub net (unfilled `**Mapped:**` → one background fill, at most once per repo, brownfield and greenfield alike), and the flag-driven remaps of GAP-03; consumers (define, researcher prompt, planner) treat an unfilled `**Mapped:**` stub as absent; the routine's first live run fills this repo's own stub map | 09-suite-gap-fixes | Complete |
| GAP-03 | Remap flags: `NN-RESEARCH.md` frontmatter `map-impact: none \| drift \| planned`; `drift` (map wrong now) auto-fires the background scan at define's research digest; `planned` (phase will re-architect) goes grilling → minted REM REQ row → review verifies at ship; `none` costs nothing; no calendar or archive-cadence rescans anywhere | 09-suite-gap-fixes | Complete |
| GAP-04 | Todo graduation linkage: review's ship sweep reads ROADMAP phase-details provenance ("minted from banked todos …") alongside CONTEXT's `**Todos:**` line — every mint path graduates its todos, already-stranded phases included | 09-suite-gap-fixes | Complete |
| GAP-05 | Archive sweep derives project headers (`# Releases: <name>` / `# Requirements: <name>`) from ROADMAP's `# Roadmap: <name>` instead of hardcoded `shippEdd` | 09-suite-gap-fixes | Complete |
| GAP-06 | The state-dir README (bootstrap/templates/README.md) documents RELEASES.md alongside every other file it claims to cover | 09-suite-gap-fixes | Complete |
| GAP-07 | STATE progress vocabulary: todo's `--promote` (mode B step 4.6) writes `progress: planned` instead of `0%` — aligned with the planned/executed/shipped vocabulary; `next_action` stays the true router | 09-suite-gap-fixes | Complete |
| GAP-08 | Grilling clarification pacing (todo 24): a clarification reply pauses the frontier — the question is explained in prose to coworker-explainable depth (what, why, tradeoffs), re-asked unchanged, and only a real answer advances; the next question battery never fires while the user's questions are unresolved; applies to define's grilling and bootstrap's setup interview | 09-suite-gap-fixes | Complete |

## Deferred (v2+)

- Hybrid same-wave parallel dispatch (concurrency only where plan targets differ): deferred by user decision 2026-11-17 — sequential ships first; hybrid returns "at some future point when I want to return"

## Out of scope

| Feature | Reason |
|--------------|--------------------------------------|
| <feature> | <why explicitly excluded> |

<!--
Conventions:
- Statuses: Pending → In progress → Complete | Blocked.
- IDs are <CAT>-<NN> (e.g. AUTH-01) once categories emerge; plain REQ-NN is fine to start.
- Every v1 requirement maps to exactly one phase; unmapped = roadmap gap.
- /skill:review verifies each requirement and flips its status to Complete.
-->
