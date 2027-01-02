#!/usr/bin/env bash
# shippEdd cumulative selftest (AUTO-07 layer 1; DISP-06) — moved to the suite-root scripts/ home by phase 05.
# simulation of the sequential auto loop: mirrors this repo's worktree layout
# (orchestrator branch at the repo root, target branch in a sibling worktree,
# per-target implement worktrees + the runs ledger inside a sandbox shippEdd/ tree), copies this skill tree into the
# sandbox, and drives the REAL dispatch-plan.sh / watch-wave.sh /
# merge-back.sh with scripted executors injected via SHIPPEDD_EXECUTOR_CMD.
# Cases: (1) sequential-topology refusal, (2) happy-path watch + worktree
# reuse, (3) fail-once bounded recovery via --fix-instructions, (4) attempt
# budget exhaustion (3 attempts, 4th refused), (5) clean per-target
# merge-back incl. the AUTO-01 branch delete + idempotent re-run,
# (6) DRIFT halt recovered within the merge budget, (7) merge-budget refusal
# on a fresh agent-branch generation. Phase 05 adds (8) dispatcher migration
# (shared dispatch, nothing under .planning/), (9) config-driven placement,
# (10) no-worktrees branch fallback, (11) PR receipt fallback, (12) PR create
# via fake gh (DISP-06). Phase 06 adds (13) mirror off + version-floor gate,
# (14) fake-gh capture sweep (parent/sub-issues/tasklist/caches), (15) tasklist
# flip + never-block, (16) guarded close + pr-body + merge-back PR-body
# integration, (17) ship sweep (MIR-09). Phase 07 adds (18) the jq-free mirror
# config law: flat-key defaults, labels[0], loud corrupt-config receipt (todo 13).
# Phase 07 adds (19) the shared watcher engine's research + verify kinds (todo 11).
# Phase 08 adds (20) the single-landing-branch law: 09-demo fixtures unified
# to one target, the trunk DRIFT drill relocated to 12-drift, and a
# mixed-target phase refused visibly (todo 14).
# Phase 08 adds (21) harness-headless dispatch: absent=pi, JSON-mode spawn
# interception, experimental-missing and no-mapping refusals, corrupt-config
# loud query (todo 21).
# Phase 08 adds (22) the --status live readout: task line, tool-call arrow
# log, usage footer rendered from a JSONL log (todo 20).
# Phase 08 adds (23) the tilde display law: a runs home under $HOME renders
# ~/ in dispatch receipts (todo 16).
# Phase 10 re-points the fixtures to the implement branch tree (CCS-01, todo 25 —
# lowercase then; phase 13 below re-points them to capital-E) — same cases and check
# count, new names; merge bubbles,
# worktree paths, branch refs, and receipts follow the branch rename.
# Phase 10 adds (24) the claude headless mapping: per-role --allowedTools
# permission flags + --model passthrough, asserted via a fake claude binary
# (todo 26, CCS-03/06).
# Phase 10 adds (25) the denial-orphaned marker flip with the hand-apply
# recovery receipt (CCS-05).
# Phase 10 FX adds (26) the branch-tree casing drift guard: every suite
# *.sh/*.md is swept for non-canonical branch-tree spellings (capital-E
# and third-spelling refs — any run kind, phase-suffixed form) while the
# install path, runs-home paths, product-name prose, and GitHub URLs stay
# exempt by construction; the pattern itself is bracket-tricked so the
# guard never matches its own source (10-FX1, todo 28).
# Phase 12 adds (27) the harness-instructions drift guard: the wizard's
# claude/hermes blocks live only under bootstrap/templates/harness/ (SKILL.md
# carries the read-and-render pointer and the generic gate placeholder), the
# SessionStart command line stays unique and byte-identical between README.md
# and claude.md (P4 lockstep), dispatched prompts point at the canonical
# personas through the hoisted templates with zero .pi/agents/ hardcodes
# (P1/P3), the completion contract composes from prompts/completion-contract.md
# with the scan prompt pinned to it (P2/P6), the personas carry no model
# comment while one Model-selection entry tells the saved-default story, and
# the tier vocabulary is gone (HAR-10, todo 30/32).
# Phase 13 re-points every fixture to capital-E shippEdd/… (FPT-07, decision 5 —
# 10-FX1's lowercase split re-litigated) and flips case 26: the guard forbids the
# lowercase and third spellings everywhere they can hide — refs, label defaults,
# mktemp prefixes, comment prose — while capital-E shippEdd is the one spelling;
# the GitHub label default becomes shippEdd (FPT-13, decision 9). Same cases, new names.
# Phase 13 adds (29) the in-repo runs tree: absent config resolves home to the
# detected worktree base's shippEdd/runs ledger and worktree-base to that folder
# (FPT-03/11/12 — the flat tmp default is retired), the sandbox premise moves
# from the flat tmp home into the tree (TR/H), ledger dirs and mirrors share the
# tree but never a parent (FPT-05), a branch-mode repo lands the tree at its
# root where one documented ignore entry keeps git status clean (FPT-10), and
# runs.dir names the tree base (case 9 re-pointed); (30) DISP-02 hardened: the
# ledger AND the tree base are refused inside the state dir — lexically (..)
# and case-insensitively (FPT-04).
# Phase 13 adds (31) the scan's label lifecycle: shippEdd/scan/<id> minted at
# HEAD, never a worktree (the empty-master pattern rejected), bookkeeping at the
# ledger root beside phase dirs, the label discarded once the map's artifacts land;
# define's admission rule carries the phase-13 amendment (FPT-06).
# Phase 13 adds (32) the port script on two scratch repos: the full port
# (dry-run lists and changes nothing; a live-PID marker refuses, --force never
# overrides it; a stale marker refuses without --force; refs renamed in place at
# the same SHA, remote twins pushed/deleted, the live mirror moved and repaired,
# the husk pruned, bookkeeping into <tree>/runs/, the tracked state dir git-mv'd
# with its config pins rewritten, the GitHub label renamed; one receipt line per
# move; a re-run is idempotent) and the forced two-step + --skip-remote +
# --skip-state-dir shape (FPT-08/09/13). Case-insensitive filesystems themselves
# remain unverified here (btrfs) — the two-step code path is what is pinned.
# Phase 13 adds (28) the state-dir default: .shippEdd on a fresh repo, a legacy
# .planning honored only when that is what exists, the $PLANNING_DIR env var and
# the .pi/planning.json state_dir override untouched, and every skill's Step 0
# telling the new chain (FPT-01/02, todo 31). The sandbox's own .planning fixtures
# stay verbatim — they are the explicit legacy name now, so cases 1–27 exercise
# the fallback read on every run.
# Phase 14 adds (33) the graduation-stamp guard: review's ship sweep names the
# five stamp fields (status: delivered + delivered_by/_date/_pr/_evidence) and
# both field guards (bare-number PR, never re-stamp a delivered todo) — a
# narrow stamp-fields-only guard; the capture rules deliberately carry no
# word-matching guard (TLQ-04/07, todo 35 — phase 14 decision 13).
# Phase 15 flips case 28's FPT-02 check (todo 36, TBS-01/02): the harness config file
# is .pi/shippEdd.json — the old name is read as a transitional fallback only, and the
# new name wins when both exist. The old-name fixtures at case 32 stay old by intent:
# they model a legacy repo the port script migrates. One check added: 130 → 131.
# Phase 15 flips cases 5/10/12 (todo 37, TBS-03/04): merge-back deletes nothing at
# phase end — the phase branch and its worktree survive checked out at the phase
# head, the receipts name the surviving worktree as the owner's manual-test spot,
# and the idempotence check leads with merge-base ancestry (a merged branch is
# still present); case 7 gains the case-11-style synthetic cleanup its
# fresh-generation premise needs. AUTO-01's delete contract is amended in the
# script header; review's ship sweep offers cleanup, never performs it (TBS-05).
# No count change: 131 standing.
# Prints one line per check; ends with SELFTEST PASSED/FAILED. Touches nothing
# outside its own $TMPDIR sandbox.
#
# Usage: auto-selftest.sh   (run from anywhere; needs git + bash — jq-free since phase 07, todo 13)
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
skill_src="$(cd "$here/.." && pwd)"               # the shippEdd skill tree (scripts/ sits at its root since phase 05)
tmp="$(mktemp -d -t shippEdd-auto-selftest.XXXXXX)"
export TMPDIR="$tmp/tmp"; mkdir -p "$TMPDIR"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT

pass=0; fail=0
ok()  { pass=$((pass + 1)); echo "  ok: $1"; }
bad() { fail=$((fail + 1)); echo "FAIL: $1" >&2; }

repo="$tmp/repo"
git init -q "$repo"
git -C "$repo" config user.email selftest@shippEdd.invalid
git -C "$repo" config user.name "shippEdd selftest"
git -C "$repo" checkout -q -b trunk
git -C "$repo" commit -q --allow-empty -m init
mkdir -p "$repo/.planning/phases/09-demo" "$repo/.agents/skills"
cp -R "$skill_src" "$repo/.agents/skills/shippEdd"
rm -rf "$repo/.agents/skills/shippEdd/.git"   # vendored as plain files — a gitlink copy would read dirty
                                              # once auto-selftest.sh is tracked at the source
rm -f "$repo/.agents/skills/shippEdd/scripts/auto-selftest.sh"  # never run the copy
for spec in 09-01:prod 09-02:prod 09-03:prod 09-04:prod 09-05:prod 09-06:prod 09-07:prod; do
  pid_="${spec%%:*}"; tgt_="${spec##*:}"
  printf -- '---\nwave: %s\ndepends_on: []\ntarget: %s\n---\n\n# Plan %s: selftest fixture\n' \
    "${pid_#*-}" "$tgt_" "$pid_" > "$repo/.planning/phases/09-demo/$pid_-PLAN.md"
done
mkdir -p "$repo/.planning/phases/12-drift"
printf -- '---\nwave: 1\ndepends_on: []\ntarget: trunk\n---\n\n# Plan 12-01: selftest fixture (trunk)\n' \
  > "$repo/.planning/phases/12-drift/12-01-PLAN.md"
git -C "$repo" add -A
git -C "$repo" commit -q -m "plans + vendored skill copy"
git -C "$repo" worktree add -q "$tmp/prod-wt" -b prod    # target branch in a SIBLING worktree
S="$repo/.agents/skills/shippEdd/implement/scripts"
cd "$repo"
TR="$tmp/shippEdd"   # the sandbox's on-disk shippEdd tree (FPT-03/05): the detected worktree base is $tmp (prod-wt's parent)
H="$TR/runs"         # the ledger root (FPT-11) — every <NN>-<slug>/ dir, scan dir, and marker lives here

# ---- scripted executor: reads the composed prompt on stdin, plays the role.
cat > "$tmp/fake-executor.sh" <<'EOF'
#!/usr/bin/env bash
set -u
prompt="$(cat)"
wt="$(printf '%s\n' "$prompt" | sed 's/^.* \(Your working tree:\)$/\1/' | sed -n '/^Your working tree:$/{n;p}' | sed 's/^  //')"   # deviation (05-05-D4): the prompt carries "Your working tree:" as a sentence tail, not a standalone line — normalize, then the plan's extractor
smry="$(printf '%s\n' "$prompt" | grep -m1 -E '^  .*SUMMARY\.md$' | sed 's/^  //')"
runmark="$(printf '%s\n' "$prompt" | grep -m1 -oE 'mv [^ ]+\.running [^ ]+\.done' | awk '{print $2}')"
attempt="$(printf '%s\n' "$prompt" | grep -m1 -oE 'attempt [0-9]+ of at most 3' | grep -oE '[0-9]+' | head -n1)"
id="$(basename "${smry%-SUMMARY.md}")"
failed="${runmark%.running}.failed"
if [ "${FAKE_MODE:-ok}" = "always-fail" ] \
   || { [ "${FAKE_MODE:-ok}" = "fail-once" ] && [ "$attempt" = "1" ]; }; then
  mv "$runmark" "$failed"
  printf 'synthetic failure (%s), plan %s, attempt %s\n' "${FAKE_MODE:-ok}" "$id" "${attempt:-?}" >> "$failed"
  exit 0
fi
[ "${FAKE_MODE:-ok}" = "slow-ok" ] && sleep 8
cd "$wt" || exit 1
echo "fake work $id" > "fake-$id.txt"
git add "fake-$id.txt" && git commit -q -m "chore($id): synthetic executor work"
mkdir -p "$(dirname "$smry")"
cat > "$smry" <<EOF2
---
status: complete
duration: 1m
key-files:
  created:
    - fake-$id.txt
  modified: []
requirements-completed: []
key-decisions: []
deviations: none
---

# Plan $id Summary: synthetic executor work

One synthetic commit on the per-target implement branch.

## Accomplishments

- fake-$id.txt lands on the implement branch
EOF2
mv "$runmark" "${runmark%.running}.done"
echo "## EXECUTION COMPLETE"
EOF
chmod +x "$tmp/fake-executor.sh"

disp() {  # disp <FAKE_MODE> <id> <target> [extra args...]
  local mode="$1" id="$2" tgt="$3"; shift 3
  FAKE_MODE="$mode" SHIPPEDD_EXECUTOR_CMD="$tmp/fake-executor.sh" \
    bash "$S/dispatch-plan.sh" "$id" ".planning/phases/09-demo/$id-PLAN.md" "$tgt" "$@"
}

echo "case 1 — sequential guard (AUTO-05)"
out1="$(disp slow-ok 09-01 prod)"; echo "$out1"
out2="$(disp ok 09-02 prod 2>&1)" ; rc2=$?
if [ "$rc2" -ne 0 ] && printf '%s' "$out2" | grep -qF 'REFUSED: plan 09-01 is still executing in the prod worktree (sequential topology)'; then
  ok "second live executor in the prod worktree refused"
else
  bad "expected REFUSED, got: $out2"
fi
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-01 2>&1)"; wrc=$?
if [ "$wrc" -eq 0 ] && printf '%s' "$w" | grep -qF 'resolved 09-01: executed (SUMMARY complete)'; then
  ok "watch resolves 09-01 executed (exit 0)"
else
  bad "watch 09-01 rc=$wrc out=$w"
fi

echo "case 2 — worktree reuse across plans of one target"
out="$(disp ok 09-02 prod)"; echo "$out"
if printf '%s' "$out" | grep -qF 'reused prod worktree (branch shippEdd/implement/phase-09-demo)'; then
  ok "09-02 reuses the per-target prod worktree"
else
  bad "expected worktree reuse, got: $out"
fi
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-02 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && ok "watch resolves 09-02 executed" || bad "watch 09-02 rc=$wrc out=$w"

echo "case 3 — fail-once bounded recovery with --fix-instructions (AUTO-03)"
out="$(disp fail-once 09-03 prod)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-03 2>&1)"; wrc=$?
if [ "$wrc" -eq 2 ] && printf '%s' "$w" | grep -qF 'resolved 09-03: failed — synthetic failure (fail-once)' \
   && printf '%s' "$w" | grep -qF '(attempt 1/3)'; then
  ok "first attempt fails, watch exits 2 with the reason and budget"
else
  bad "expected fail attempt 1/3 exit 2, rc=$wrc out=$w"
fi
fix="$H/09-demo/09-03/fix-1.md"
printf 'Diagnosis: injected synthetic first-attempt failure.\nFix: run the plan again; the failure is synthetic. Verify fake-09-03.txt lands on the branch and the SUMMARY writes.\n' > "$fix"
out="$(disp fail-once 09-03 prod --force --fix-instructions "$fix")"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-03 2>&1)"; wrc=$?
if [ "$wrc" -eq 0 ] && printf '%s' "$w" | grep -qF 'resolved 09-03: executed (SUMMARY complete)'; then
  ok "recovery dispatch succeeds on attempt 2"
else
  bad "expected executed on attempt 2, rc=$wrc out=$w"
fi
n="$(wc -l < "$H/09-demo/09-03/attempts" | tr -d '[:space:]')"
[ "$n" -eq 2 ] && ok "attempt ledger shows 2 dispatches" || bad "attempts file has $n lines, expected 2"

echo "case 4 — budget exhaustion: 3 attempts, 4th refused (AUTO-03)"
for n in 1 2 3; do
  if [ "$n" -eq 1 ]; then disp always-fail 09-04 prod >/dev/null; else disp always-fail 09-04 prod --force >/dev/null; fi
  w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-04 2>&1)"; wrc=$?
  if [ "$n" -lt 3 ]; then
    [ "$wrc" -eq 2 ] && printf '%s' "$w" | grep -qF "(attempt $n/3)" \
      && ok "attempt $n fails, watch exits 2" || bad "attempt $n: rc=$wrc out=$w"
  else
    [ "$wrc" -eq 3 ] && printf '%s' "$w" | grep -qF 'BUDGET: plan 09-04 exhausted 3 attempts (2 retries) — stop the loop, hand the failure dossier to the human' \
      && ok "attempt 3 fails, watch exits 3 with the BUDGET stop line" || bad "attempt 3: rc=$wrc out=$w"
  fi
done
out="$(disp always-fail 09-04 prod --force 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF 'BUDGET: plan 09-04 already used 3 attempts (2 retries) — refusing dispatch'; then
  ok "the 4th dispatch is mechanically refused"
else
  bad "expected dispatch refusal, got: $out"
fi

echo "case 5 — clean per-target merge-back + branch/worktree kept + idempotence (todo 37, supersedes AUTO-01's delete)"
# deviation (05-05-D0): cases 5–7 were written for auto-merge semantics; 05-02
# flipped the default disposition to pr, so they now hit the PR receipt fallback
# instead of merging. Pin the disposition these cases test; the pr default is
# restored before the phase-05 cases (below).
printf '{\n  "disposition": "auto-merge"\n}\n' > "$repo/.planning/config.json"
mb="$(bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; mbrc=$?; echo "$mb"
if [ "$mbrc" -eq 0 ] && printf '%s' "$mb" | grep -qF 'merged shippEdd/implement/phase-09-demo → prod' \
   && printf '%s' "$mb" | grep -qF 'manual-test spot' \
   && git rev-parse --verify -q refs/heads/shippEdd/implement/phase-09-demo >/dev/null \
   && [ -d "$tmp/shippEdd/implement/phase-09-demo" ] \
   && git -C "$tmp/prod-wt" log --merges --grep 'merge(shippEdd/implement/phase-09-demo):' -1 --format=%H | grep -q .; then
  ok "per-target merge lands, branch and worktree survive checked out at the phase head — receipt names the manual-test spot (todo 37, TBS-03/04)"
else
  bad "merge-back prod failed: rc=$mbrc out=$mb"
fi
mb2="$(bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; mb2rc=$?
[ "$mb2rc" -eq 0 ] && printf '%s' "$mb2" | grep -qF 'landed shippEdd/implement/phase-09-demo → prod (already merged — nothing to do)' \
  && ok "re-run is idempotent and burns no attempt" || bad "re-run: rc=$mb2rc out=$mb2"

echo "case 6 — DRIFT halt recovered within the merge budget (AUTO-04)"
out="$(FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/fake-executor.sh" \
  bash "$S/dispatch-plan.sh" 12-01 .planning/phases/12-drift/12-01-PLAN.md trunk)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 12 drift 12-01 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && ok "watch resolves 12-01 executed (trunk target)" || bad "watch 12-01 rc=$wrc out=$w"
git add -A .planning && git commit -q -m "chore(12-drift): gate-side summary commit keeps the trunk checkout clean"
printf '%s\n' "$(git rev-parse prod)" > "$H/12-drift/trunk/fork-base"   # corrupt: not the merge-base
mb="$(bash "$S/merge-back.sh" .planning 12 drift trunk 2>&1)"; mbrc=$?
[ "$mbrc" -ne 0 ] && printf '%s' "$mb" | grep -qF 'DRIFT: shippEdd/implement/phase-12-drift stranded' \
  && ok "corrupted fork base halts with the DRIFT handoff (attempt 1)" || bad "expected DRIFT, rc=$mbrc out=$mb"
git merge-base shippEdd/implement/phase-12-drift trunk > "$H/12-drift/trunk/fork-base"  # the halt's own recovery
mb="$(bash "$S/merge-back.sh" .planning 12 drift trunk 2>&1)"; mbrc=$?; echo "$mb"
[ "$mbrc" -eq 0 ] && printf '%s' "$mb" | grep -qF 'merged shippEdd/implement/phase-12-drift → trunk' \
  && ok "recovery re-record + retry merges cleanly (attempt 2 of 3)" || bad "expected clean merge, rc=$mbrc out=$mb"
n="$(wc -l < "$H/12-drift/trunk/merge-attempts" | tr -d '[:space:]')"
[ "$n" -eq 2 ] && ok "merge ledger shows 2 attempts" || bad "merge-attempts has $n lines, expected 2"

echo "case 7 — merge-budget refusal on a fresh generation (AUTO-04)"
# todo 37: case 5's merged branch and worktree now SURVIVE — case 7's fresh-generation
# premise (budget restarts on a re-fork) needs them cleared first, exactly like case 11.
git worktree remove "$tmp/shippEdd/implement/phase-09-demo"
git branch -D shippEdd/implement/phase-09-demo
out="$(disp ok 09-06 prod)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-06 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && ok "watch resolves 09-06 executed (fresh prod generation)" || bad "watch 09-06 rc=$wrc out=$w"
printf '%s\n' "$(git rev-parse trunk)" > "$H/09-demo/prod/fork-base"   # not prod's merge-base
for n in 1 2 3; do
  mb="$(bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; rc=$?
  [ "$rc" -ne 0 ] && printf '%s' "$mb" | grep -qF 'DRIFT: shippEdd/implement/phase-09-demo stranded' \
    && ok "drift attempt $n halts (budget $n/3)" || bad "drift attempt $n: rc=$rc out=$mb"
done
mb="$(bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && printf '%s' "$mb" | grep -qF 'BUDGET: merge of shippEdd/implement/phase-09-demo at 3 attempts (2 retries) — refusing' \
  && ok "the 4th merge attempt is mechanically refused" || bad "expected merge BUDGET refusal, got: $mb"

rm -f "$repo/.planning/config.json"   # deviation (05-05-D0): restore the pr default for the phase-05 cases

echo "case 8 — dispatcher migration: shared dispatch, nothing under .planning/ (DISP-01/02)"
# H (the sandbox ledger root, <tree>/runs) is defined at the top with TR — the in-repo tree premise (FPT-03/11); case 29 pins the resolution
mkdir -p "$H/09-demo"
printf 'researcher prompt stub — flip your marker when done\n' > "$H/09-demo/09-research.prompt.md"
cat > "$tmp/research-fake.sh" <<EOF
#!/usr/bin/env bash
cat >/dev/null   # drain the prompt
mv "$H/09-demo/09-research.running" "$H/09-demo/09-research.done"
echo "## RESEARCH COMPLETE (synthetic)"
EOF
chmod +x "$tmp/research-fake.sh"
run_out="$(FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/research-fake.sh" \
  bash "$repo/.agents/skills/shippEdd/scripts/dispatch.sh" 09-research "$H/09-demo/09-research.prompt.md" --state-dir "$H/09-demo")"
echo "$run_out"
if printf '%s' "$run_out" | grep -qF 'dispatched 09-research' \
   && [ -f "$H/09-demo/09-research.done" ] && [ -f "$H/09-demo/09-research.log" ] \
   && [ ! -e "$repo/.planning/runs" ]; then
  ok "shared dispatch lands markers/log under the runs home; .planning/ stays runs-free"
else
  bad "migration dispatch misplaced state: out=$run_out"
fi
[ -e "$repo/.planning/runs" ] && bad ".planning/runs exists after shared dispatch (DISP-02 violation)"
# deviation (05-05-D3): grep -q exits at first match → dispatch.sh takes SIGPIPE mid-list →
# pipefail fails the pipeline even though grep matched. Capture first, then grep.
st="$(bash "$repo/.agents/skills/shippEdd/scripts/dispatch.sh" --status --state-dir "$H/09-demo")"
printf '%s' "$st" | grep -qF '09-research' \
  && ok "--status lists the shared-dispatch run" || bad "--status missed 09-research (st=$st)"

echo "case 9 — config placement: runs.dir names the tree base; markers relocate under <dir>/shippEdd/runs/"
printf '{\n  "runs": { "dir": "wt-home" }\n}\n' > "$repo/.planning/config.json"
out="$(disp ok 09-02 prod --force)"; echo "$out"    # re-dispatch a finished plan into the new home
if printf '%s' "$out" | grep -qF 'dispatched 09-02' \
   && [ -d "$repo/wt-home/shippEdd/runs/09-demo/09-02" ]; then
  ok "markers under wt-home/shippEdd/runs/09-demo/ (runs.dir names the tree base — FPT-12; snappEdd's shape, zero config change)"
else
  bad "config placement wrong: out=$out"
fi
if [ -d "$repo/wt-home/shippEdd/implement/phase-09-demo" ] \
   || git worktree list --porcelain | grep -q "refs/heads/shippEdd/implement/phase-09-demo"; then
  ok "the implement branch's worktree is placed per config (or reused at its existing checkout)"
else
  bad "no worktree found for the prod implement branch under either base"
fi
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-02 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && printf '%s' "$w" | grep -qF 'resolved 09-02: executed (SUMMARY complete)' \
  && ok "watch-wave reads the config-driven home (SUMMARY oracle)" || bad "watch 09-02 rc=$wrc out=$w"
rm -f "$repo/.planning/config.json"   # restore defaults for cases 10–12
ok "config restored (absent = defaults)"

echo "case 10 — no-worktrees fallback: branch mode in the main checkout (DISP-04)"
repo2="$tmp/repo2"
git init -q "$repo2"
git -C "$repo2" config user.email selftest@shippEdd.invalid
git -C "$repo2" config user.name "shippEdd selftest"
git -C "$repo2" checkout -q -b main
git -C "$repo2" commit -q --allow-empty -m init
mkdir -p "$repo2/.planning/phases/10-demo" "$repo2/.agents/skills"
cp -R "$skill_src" "$repo2/.agents/skills/shippEdd"
rm -rf "$repo2/.agents/skills/shippEdd/.git"
rm -f "$repo2/.agents/skills/shippEdd/scripts/auto-selftest.sh"
printf -- '---\nwave: 1\ndepends_on: []\ntarget: main\n---\n\n# Plan 10-01: branch-mode fixture\n' \
  > "$repo2/.planning/phases/10-demo/10-01-PLAN.md"
# deviation (05-05-D5): write the disposition config with the fixture (committed) —
# the plan placed it after the fixture commit, leaving it untracked for branch-mode
# merge-back, whose dirt filter tolerates only .planning/phases/ artifacts.
printf '{\n  "disposition": "auto-merge"\n}\n' > "$repo2/.planning/config.json"
git -C "$repo2" add -A && git -C "$repo2" commit -q -m "fixture"
S2="$repo2/.agents/skills/shippEdd/implement/scripts"
mode2="$(cd "$repo2" && bash "$repo2/.agents/skills/shippEdd/scripts/runs-dir.sh" mode)"
[ "$mode2" = branch ] && ok "worktree-less repo auto-detects branch mode" || bad "mode2=$mode2, expected branch"
b_out="$(cd "$repo2" && FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/fake-executor.sh" \
  bash "$S2/dispatch-plan.sh" 10-01 .planning/phases/10-demo/10-01-PLAN.md main)"
echo "$b_out"
if printf '%s' "$b_out" | grep -qF "worktree $repo2 (main checkout, branch mode)" \
   && [ "$(git -C "$repo2" branch --show-current)" = "shippEdd/implement/phase-10-demo" ]; then
  ok "branch mode: main checkout switched onto the implement branch, no worktree created"
else
  bad "branch dispatch wrong: out=$b_out current=$(git -C "$repo2" branch --show-current)"
fi
w="$(cd "$repo2" && bash "$S2/watch-wave.sh" .planning 10 demo 10-01 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && ok "watch resolves 10-01 in branch mode" || bad "watch 10-01 rc=$wrc out=$w"
mb="$(cd "$repo2" && bash "$S2/merge-back.sh" .planning 10 demo main 2>&1)"; mbrc=$?; echo "$mb"
if [ "$mbrc" -eq 0 ] && printf '%s' "$mb" | grep -qF 'merged shippEdd/implement/phase-10-demo → main' \
   && [ "$(git -C "$repo2" branch --show-current)" = main ] \
   && git -C "$repo2" rev-parse --verify -q refs/heads/shippEdd/implement/phase-10-demo >/dev/null \
   && git -C "$repo2" log main --merges --grep 'merge(shippEdd/implement/phase-10-demo):' -1 --format=%H | grep -q .; then
  ok "branch-mode merge-back: checkout back on main, implement branch kept, merge landed (todo 37)"
else
  bad "branch merge-back failed: rc=$mbrc out=$mb cur=$(git -C "$repo2" branch --show-current)"
fi

echo "case 11 — PR receipt fallback: no remote, the run never fails (DISP-05)"
# deviation (05-05-D1): case 7's strand survives (merge budget exhausted, fork
# base corrupted by the DRIFT drill); the PR-fallback case presumes a fresh
# generation — remove the synthetic strand so the dispatch below forks anew.
git worktree remove "$tmp/shippEdd/implement/phase-09-demo"
git branch -D shippEdd/implement/phase-09-demo
out="$(disp ok 09-07 prod)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-07 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && ok "watch resolves 09-07 executed" || bad "watch 09-07 rc=$wrc out=$w"
# deviation (05-05-D2): case 5 legitimately landed a merge(09-demo/prod) commit
# on prod — assert "this run merges nothing NEW", not "prod never merged".
m0="$(git log prod --merges --grep 'merge(shippEdd/implement/phase-09-demo):' --format=%H | wc -l)"
mb="$(bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; mbrc=$?
m1="$(git log prod --merges --grep 'merge(shippEdd/implement/phase-09-demo):' --format=%H | wc -l)"
if [ "$mbrc" -eq 0 ] && printf '%s' "$mb" | grep -qF 'PR unavailable:' \
   && printf '%s' "$mb" | grep -qF 'branch shippEdd/implement/phase-09-demo stays' \
   && printf '%s' "$mb" | grep -qF '"disposition": "auto-merge"' \
   && git rev-parse --verify -q refs/heads/shippEdd/implement/phase-09-demo >/dev/null \
   && [ "$m1" -eq "$m0" ]; then
  ok "receipt fallback: exit 0, branch stays, nothing merged, options named"
else
  bad "PR fallback wrong: rc=$mbrc out=$mb"
fi

echo "case 12 — PR create: push + gh pr create, branch and worktree kept (todo 37)"
git init -q --bare "$tmp/remote.git"
git remote add origin "$tmp/remote.git"
mkdir -p "$tmp/bin"
cat > "$tmp/bin/gh" <<'EOF'
#!/usr/bin/env bash
echo "gh $*" >> "$GH_CALLS"
case "$1 $2" in
  "pr create") echo "https://github.com/example/shippEdd/pull/1" ;;
  *) exit 0 ;;
esac
EOF
chmod +x "$tmp/bin/gh"
: > "$tmp/gh-calls"
m0="$(git log prod --merges --grep 'merge(shippEdd/implement/phase-09-demo):' --format=%H | wc -l)"   # deviation (05-05-D2): no NEW merge, see case 11
mb="$(PATH="$tmp/bin:$PATH" GH_CALLS="$tmp/gh-calls" bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; mbrc=$?
m1="$(git log prod --merges --grep 'merge(shippEdd/implement/phase-09-demo):' --format=%H | wc -l)"
if [ "$mbrc" -eq 0 ] && printf '%s' "$mb" | grep -qF 'PR https://github.com/example/shippEdd/pull/1' \
   && printf '%s' "$mb" | grep -qF 'branch kept (PR head)' \
   && grep -qF 'pr create --base prod --head shippEdd/implement/phase-09-demo' "$tmp/gh-calls" \
   && git --git-dir="$tmp/remote.git" rev-parse --verify -q refs/heads/shippEdd/implement/phase-09-demo >/dev/null \
   && git rev-parse --verify -q refs/heads/shippEdd/implement/phase-09-demo >/dev/null \
   && git worktree list --porcelain | grep -q "refs/heads/shippEdd/implement/phase-09-demo" \
   && [ "$m1" -eq "$m0" ]; then
  ok "PR flow: branch pushed to remote, PR created, branch and worktree kept at the phase head — receipt names the manual-test spot (todo 37), no local merge"
else
  bad "PR flow wrong: rc=$mbrc out=$mb calls=$(cat "$tmp/gh-calls" 2>/dev/null)"
fi

echo "case 13 — mirror off + version floor (MIR-02)"
G="$repo/.agents/skills/shippEdd/scripts/gh-mirror.sh"
mkdir -p "$repo/.planning/phases/11-mir"
printf '{\n  "disposition": "auto-merge"\n}\n' > "$repo/.planning/config.json"
r="$( (cd "$repo" && bash "$G" .planning 11 mir ready) )"
[ "$r" = off ] && ok "ready: off when github config absent" || bad "ready=$r (want off)"
out="$( (cd "$repo" && bash "$G" .planning 11 mir capture 2>&1) )"; rc=$?
[ $rc -eq 0 ] && printf '%s' "$out" | grep -qF 'mirror: off' \
  && ok "capture with mirror off: exit 0, never-block note" || bad "off-capture rc=$rc out=$out"
mkdir -p "$tmp/bin-low"
printf '#!/usr/bin/env bash\ncase "$1" in --version) echo "gh version 2.60.0 (2026-01-01)";; *) exit 1;; esac\n' > "$tmp/bin-low/gh"
chmod +x "$tmp/bin-low/gh"
printf '{\n  "github": {"mirror": true, "repo": "o/r"}\n}\n' > "$repo/.planning/config.json"
r="$( (cd "$repo" && PATH="$tmp/bin-low:$PATH" bash "$G" .planning 11 mir ready) )"
printf '%s' "$r" | grep -qF 'VERSION 2.60.0 below floor 2.94.0' \
  && ok "version gate: below-floor gh reported, never used" || bad "version ready=$r"
out="$( (cd "$repo" && PATH="$tmp/bin-low:$PATH" bash "$G" .planning 11 mir capture 2>&1) )"; rc=$?
[ $rc -eq 0 ] && printf '%s' "$out" | grep -qF 'below the sub-issue floor' \
  && ok "below-floor capture: exit 0 with the upgrade receipt" || bad "gate rc=$rc out=$out"

echo "case 14 — fake-gh capture sweep: parent, sub-issues, tasklist, caches (MIR-03)"
cat > "$repo/.planning/phases/11-mir/11-CONTEXT.md" <<'EOF2'
# Phase 11-mir Context

**Gathered:** 2026-11-18 — via `/skill:define` grilling

## Goal

Prove the capture sweep offline.

## Decisions

| # | Question | Decision | Why |
|---|-----------|----------|-----|
| 1 | Mirror on? | yes | fixture |
| 2 | Label? | shippEdd | fixture |

## Constraints

- none

## Open questions

- none
EOF2
cat > "$repo/.planning/phases/11-mir/11-01-PLAN.md" <<'EOF2'
---
wave: 1
depends_on: []
target: prod
---

# Plan 11-01: fixture plan

**Objective:** One task so the tasklist has a line.

## Tasks

<task>
<name>Task 1: Do the thing</name>
<files>some/file</files>
<action>do it</action>
<verify>true</verify>
<acceptance_criteria>
- done
</acceptance_criteria>
</task>
EOF2
mkdir -p "$tmp/bin-fake" "$tmp/fakegh"
cat > "$tmp/bin-fake/gh" <<'EOF2'
#!/usr/bin/env bash
echo "gh $*" >> "$GH_CALLS"
S="$FAKEGH"; mkdir -p "$S"
case "$1" in
  --version) echo "gh version 2.103.3 (2026-10-26)"; exit 0 ;;
  auth) [ "$2" = token ] && { echo fake-token; exit 0; }; exit 0 ;;
esac
if [ "$1" = api ]; then
  # jq-free fake (phase 07, todo 13): real gh runs --jq server-side (embedded
  # gojq); the fake answers its KNOWN fixed programs directly from its own
  # state files — fixture approximation per decision 9; unknown programs fail
  # loud, never silently
  jqprog=""; a=("$@")
  for ((i=2; i<${#a[@]}; i++)); do [ "${a[$i]}" = "--jq" ] && { jqprog="${a[$((i+1))]}"; break; }; done
  case "$2" in
    user) echo fake-user ;;
    repos/*/milestones/*) exit 0 ;;
    repos/*/milestones*)
      if [ "${3:-}" = "-f" ]; then
        title="${4#title=}"; printf '7\t%s\n' "$title" >> "$S/milestones"
        [ "$jqprog" = ".number" ] && echo 7
      elif [ -n "$jqprog" ]; then
        # program: .[] | select(.title=="<title>") | .number — answered from the TSV state
        t="${jqprog#*\"}"; t="${t%%\"*}"
        awk -F'\t' -v t="$t" '$2==t{print $1; exit}' "$S/milestones" 2>/dev/null
      fi ;;
  esac
  exit 0
fi
case "$1 $2" in
  "label list")   [ -f "$S/label" ] && cat "$S/label" || : ;;
  "label create") printf '%s\n' "$3" > "$S/label" ;;
  "label edit")   printf '%s\n' "$3" > "$S/label-edited-from"; shift 3; printf '%s\n' "${2:-}" > "$S/label"; exit 0 ;;
  "issue list")
    # the helper fetches with --jq '.[] | "\(.number)\t\(.title)"' — emit that TSV directly
    for f in "$S"/issue-*; do [ -f "$f" ] || continue; printf '%s\t%s\n' "${f##*issue-}" "$(head -n1 "$f")"; done ;;
  "issue create")
    title= body= parent=
    while [ $# -gt 0 ]; do case "$1" in
      --title) title="$2"; shift 2 ;; --body-file) body="$2"; shift 2 ;;
      --parent) parent="$2"; shift 2 ;; *) shift ;;
    esac; done
    n="$(cat "$S/next" 2>/dev/null || echo 41)"; echo $((n+1)) > "$S/next"
    printf '%s\nopen\n%s\n' "$title" "$parent" > "$S/issue-$n"; cp "$body" "$S/body-$n.md"
    echo "https://github.com/o/r/issues/$n" ;;
  "issue view")
    n="$3"; shift 3; what=""; jqprog=""
    while [ $# -gt 0 ]; do case "$1" in
      --json) what="$2"; shift 2 ;; --jq|-q) jqprog="$2"; shift 2 ;; *) shift ;;
    esac; done
    case "$what:$jqprog" in
      'body:.body')                              cat "$S/body-$n.md" ;;
      'state:.state | ascii_downcase')           tr '[:upper:]' '[:lower:]' < <(sed -n 2p "$S/issue-$n") ;;
      'subIssues:.subIssues.nodes[].number')     for g in "$S"/issue-*; do                       # LIVE shape: nested nodes (07-RESEARCH Q3)
                                                    gnum="${g##*issue-}"; [ "$(sed -n 3p "$g")" = "$n" ] && printf '%s\n' "$gnum"
                                                  done ;;
      *) echo "FAKEGH: unimplemented --json/--jq pair: $what / $jqprog" >&2; exit 1 ;;
    esac ;;
  "issue edit")
    n="$3"; shift 3
    while [ $# -gt 0 ]; do case "$1" in
      --body-file) cp "$2" "$S/body-$n.md"; shift 2 ;; *) shift ;;
    esac; done ;;
  "issue close")
    n="$3"; sed -i "2s/.*/closed/" "$S/issue-$n"; exit 0 ;;
  "pr view") exit 1 ;;
  "pr create")
    while [ $# -gt 0 ]; do case "$1" in
      --body) printf '%s' "$2" > "$S/last-pr-body"; shift 2 ;; *) shift ;;
    esac; done
    echo "https://github.com/o/r/pull/99" ;;
  *) exit 0 ;;
esac
exit 0
EOF2
chmod +x "$tmp/bin-fake/gh"
fake() { ( cd "$repo" && PATH="$tmp/bin-fake:$PATH" FAKEGH="$tmp/fakegh" GH_CALLS="$tmp/gh-calls" bash "$G" "$@" ); }
: > "$tmp/gh-calls"
out="$(fake .planning 11 mir capture 2>&1)"; rc=$?
printf '%s' "$out" | grep -qF 'created  parent #41' && ok "capture creates the parent (#41)" || bad "capture rc=$rc out=$out"
grep -qF '[11] D1' "$tmp/gh-calls" && grep -qF -- '--parent 41' "$tmp/gh-calls" \
  && ok "decision sub-issues created with --parent" || bad "decision create missing (calls: $(cat "$tmp/gh-calls"))"
grep -qF '[11] plan 11-01' "$tmp/gh-calls" \
  && grep -qF -- '- [ ] [11-01] T1 — Do the thing' "$tmp/fakegh/body-44.md" \
  && ok "plan sub-issue carries the tasklist body" || bad "plan issue/tasklist wrong"
grep -qF '**GitHub parent:** #41' "$repo/.planning/phases/11-mir/11-CONTEXT.md" \
  && grep -qF '| #42 |' "$repo/.planning/phases/11-mir/11-CONTEXT.md" \
  && grep -qF 'issue: "#44"' "$repo/.planning/phases/11-mir/11-01-PLAN.md" \
  && ok "caches written back (parent line, Issue column, plan frontmatter)" || bad "cache write-back missing"
grep -qF 'api repos/o/r/milestones -f title=Phase 11: mir' "$tmp/gh-calls" \
  && grep -qF 'label create shippEdd' "$tmp/gh-calls" \
  && ok "milestone via gh api + label list-then-create" || bad "label/milestone calls wrong"
: > "$tmp/gh-calls"
out="$(fake .planning 11 mir capture 2>&1)"
printf '%s' "$out" | grep -vqF 'created ' && ok "capture re-run is idempotent (no creations)" || bad "re-run created again: $out"

echo "case 15 — tasklist flip, never-block (MIR-05)"
fake .planning 11 mir progress 11-01 1 >/dev/null 2>&1
grep -qF -- '- [x] [11-01] T1 — Do the thing' "$tmp/fakegh/body-44.md" \
  && ok "progress flips the tasklist line" || bad "tasklist not flipped"
mkdir -p "$tmp/bin-broken"; sed 's|"issue view")|"issue viewXX")|' "$tmp/bin-fake/gh" > "$tmp/bin-broken/gh"; chmod +x "$tmp/bin-broken/gh"
( cd "$repo" && PATH="$tmp/bin-broken:$PATH" FAKEGH="$tmp/fakegh" GH_CALLS="$tmp/gh-calls" \
    bash "$G" .planning 11 mir progress 11-01 2 >/dev/null 2>&1 ); rc=$?
[ $rc -eq 0 ] && ok "progress with broken gh: exit 0 — the task is never blocked" || bad "progress rc=$rc on gh failure"

echo "case 16 — guarded close + pr-body + merge-back PR-body integration (MIR-06)"
: > "$tmp/gh-calls"
fake .planning 11 mir close-plan prod >/dev/null 2>&1
grep -qF 'issue close 44' "$tmp/gh-calls" && ok "close-plan closes the open plan issue" || bad "close-plan did not close"
: > "$tmp/gh-calls"
out="$(fake .planning 11 mir close-plan prod 2>&1)"; rc=$?
[ $rc -eq 0 ] && printf '%s' "$out" | grep -qF 'already-closed 1' && ! grep -qF 'issue close 44' "$tmp/gh-calls" \
  && ok "explicit-close guard: already-closed is skipped, no second close, exit 0" || bad "guard failed rc=$rc out=$out"
# merge-back integration: capture 09-demo's plan issues, then a real merge-back PR must carry the keywords
printf '{\n  "github": {"mirror": true, "repo": "o/r"}\n}\n' > "$repo/.planning/config.json"
fake .planning 09 demo capture >/dev/null 2>&1      # parent #45 + plan issues #46..#52
git worktree remove "$tmp/shippEdd/implement/phase-09-demo" 2>/dev/null || true
git branch -D shippEdd/implement/phase-09-demo 2>/dev/null || true
# deviation (06-05): case 12's push left the old generation's tip on the bare
# remote — the re-forked branch would push non-fast-forward and hit the PR
# fallback instead of pr create. Drop the stale remote ref first.
git --git-dir="$tmp/remote.git" update-ref -d refs/heads/shippEdd/implement/phase-09-demo 2>/dev/null || true
out="$(disp ok 09-07 prod --force)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-07 2>&1)"; wrc=$?
[ "$wrc" = 0 ] && ok "09-07 re-executed (fresh prod generation)" || bad "watch 09-07 rc=$wrc"
: > "$tmp/gh-calls"
mb="$(PATH="$tmp/bin-fake:$PATH" FAKEGH="$tmp/fakegh" GH_CALLS="$tmp/gh-calls" bash "$S/merge-back.sh" .planning 09 demo prod 2>&1)"; mbrc=$?
printf '%s' "$mb" | grep -qF 'PR https://github.com/o/r/pull/99' \
  && grep -qF 'Closes #' "$tmp/fakegh/last-pr-body" \
  && ok "merge-back PR body carries the Closes keywords for prod's open plan issues" \
  || bad "PR body missing keywords rc=$mbrc body=$(cat "$tmp/fakegh/last-pr-body" 2>/dev/null)"
grep -qF '## Takeaways (from the phase' "$tmp/fakegh/last-pr-body" \
  && grep -qF '### Plan 09-07 Summary: synthetic executor work' "$tmp/fakegh/last-pr-body" \
  && grep -qF -- '- fake-09-07.txt lands on the implement branch' "$tmp/fakegh/last-pr-body" \
  && ok "PR body carries the mechanical takeaways dump (todo 17, decision 10)" \
  || bad "takeaways missing from PR body: $(cat "$tmp/fakegh/last-pr-body" 2>/dev/null)"
git worktree remove "$tmp/shippEdd/implement/phase-09-demo" 2>/dev/null || true
git branch -D shippEdd/implement/phase-09-demo 2>/dev/null || true

echo "case 17 — ship sweep: verdict comment, sub closes, milestone close (MIR-07)"
: > "$tmp/gh-calls"
out="$(fake .planning 09 demo ship --verdict "PASSED 9/9" 2>&1)"; rc=$?
[ $rc -eq 0 ] && grep -qF 'issue close 45 --comment PASSED 9/9' "$tmp/gh-calls" \
  && ok "ship posts the verdict as the parent's closing comment (#45)" || bad "ship rc=$rc out=$out calls=$(cat "$tmp/gh-calls")"
grep -qF 'issue close 46' "$tmp/gh-calls" && ok "ship sweeps remaining open sub-issues closed" || bad "sub-issue close missing"
grep -qF 'api repos/o/r/milestones/7 -X PATCH -f state=closed' "$tmp/gh-calls" \
  && ok "ship closes the milestone via gh api PATCH" || bad "milestone close missing"
rm -f "$repo/.planning/config.json" "$repo/.planning/phases/11-mir/11-CONTEXT.md" "$repo/.planning/phases/11-mir/11-01-PLAN.md"
ok "mirror fixtures restored (absent config = defaults)"

echo "case 18 — jq-free mirror config law: defaults, labels[0], loud corrupt config (todo 13)"
printf '{\n  "github": {"mirror": true, "repo": "o/r", "labels": ["beta", "shippEdd"]}\n}\n' > "$repo/.planning/config.json"
: > "$tmp/gh-calls"
out="$(fake .planning 11 mir capture 2>&1)"; rc=$?
[ "$rc" = 0 ] && grep -qF 'label create beta' "$tmp/gh-calls" \
  && ok "labels[0] read by the bash reader (label create beta)" || bad "labels read wrong: rc=$rc out=$out calls=$(cat "$tmp/gh-calls")"
grep -qF -- '--json number,title --jq' "$tmp/gh-calls" \
  && ok "issue list fetches TSV via gh's embedded --jq (no external filter)" || bad "issue list fetch shape wrong"
printf 'this is not json\n' > "$repo/.planning/config.json"
out="$(fake .planning 11 mir ready 2>&1)"; rc=$?
[ "$rc" = 0 ] && printf '%s' "$out" | grep -qF 'config miss:' \
  && ok "corrupt config: loud named receipt, exit 0 (never a silent mirror=off)" || bad "corrupt config silent: rc=$rc out=$out"
rm -f "$repo/.planning/config.json"

echo "case 19 — shared watcher engine: research + verify kinds (todo 11)"
W="$repo/.agents/skills/shippEdd/scripts/watch-run.sh"
printf '# stub research\n' > "$repo/.planning/phases/09-demo/09-RESEARCH.md"
w="$(bash "$W" .planning 09 demo research 09-research 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && printf '%s' "$w" | grep -qF 'resolved 09-research: done (RESEARCH.md present)' \
  && ok "watch-run research kind resolves on the artifact oracle" || bad "watch-run research rc=$wrc out=$w"
cat > "$repo/.planning/phases/09-demo/VERIFICATION.md" <<'EOF3'
# Phase 09-demo Verification

## Verdict

GAPS FOUND — fix loop required
EOF3
printf '999999999\n' > "$H/09-demo/09-verify.running"   # dead PID — the artifact must win anyway
w="$(bash "$W" .planning 09 demo verify 09-verify 2>&1)"; wrc=$?
[ "$wrc" -eq 0 ] && printf '%s' "$w" | grep -qF 'resolved 09-verify: done (VERIFICATION.md verdict)' \
  && ok "verify kind: a filled verdict beats a stale marker (products first)" || bad "watch-run verify rc=$wrc out=$w"
rm -f "$repo/.planning/phases/09-demo/09-RESEARCH.md"
printf 'no such input\n' > "$H/09-demo/09-r2.failed"
w="$(bash "$W" .planning 09 demo research 09-r2 2>&1)"; wrc=$?
[ "$wrc" -eq 2 ] && printf '%s' "$w" | grep -qF 'resolved 09-r2: failed — no such input' \
  && ok "failed research run: exit 2 with the marker reason" || bad "watch-run failed rc=$wrc out=$w"
rm -f "$H/09-demo/09-verify.running" "$H/09-demo/09-r2.failed" "$repo/.planning/phases/09-demo/VERIFICATION.md"

echo "case 20 — mixed-target phase refused (todo 14)"
mkdir -p "$repo/.planning/phases/13-mix"
printf -- '---\nwave: 1\ndepends_on: []\ntarget: prod\n---\n\n# Plan 13-01: selftest fixture\n' \
  > "$repo/.planning/phases/13-mix/13-01-PLAN.md"
printf -- '---\nwave: 1\ndepends_on: []\ntarget: trunk\n---\n\n# Plan 13-02: selftest fixture\n' \
  > "$repo/.planning/phases/13-mix/13-02-PLAN.md"
out="$(FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/fake-executor.sh" \
  bash "$S/dispatch-plan.sh" 13-01 .planning/phases/13-mix/13-01-PLAN.md prod 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF 'REFUSED: phase 13-mix is mixed-target'; then
  ok "a phase whose plans disagree on target is refused visibly"
else
  bad "expected mixed-target REFUSED, got: rc=$rc out=$out"
fi
[ -d "$H/13-mix/13-01" ] && bad "refusal must create no run state" \
  || ok "no run dir, no attempt burned by the refusal"

echo "case 21 — harness key: absent=pi, JSON-mode spawn, loud refusals (todo 21)"
D="$repo/.agents/skills/shippEdd/scripts/dispatch.sh"
h="$(cd "$repo" && bash "$repo/.agents/skills/shippEdd/scripts/runs-dir.sh" harness)"
[ "$h" = pi ] && ok "absent harness key → pi" || bad "harness=$h (want pi)"
mkdir -p "$tmp/bin-fake-pi"
cat > "$tmp/bin-fake-pi/pi" <<'EOF'
#!/usr/bin/env bash
echo "pi $*" >> "$PI_CALLS"
cat > /dev/null
echo "## FAKE COMPLETE"
EOF
chmod +x "$tmp/bin-fake-pi/pi"
: > "$tmp/pi-calls"
mkdir -p "$H/21-demo"
printf 'Read the persona.\n\n## Task\nYou are testing harness dispatch.\n' > "$H/21-demo/21-test.prompt.md"
run_out="$(cd "$repo" && PATH="$tmp/bin-fake-pi:$PATH" PI_CALLS="$tmp/pi-calls" \
  bash "$D" 21-test "$H/21-demo/21-test.prompt.md" --state-dir "$H/21-demo")"
printf '%s' "$run_out" | grep -qF 'dispatched 21-test' \
  && grep -qF -- '--mode json -p' "$tmp/pi-calls" \
  && ok "pi resolves and spawns in JSON mode (--mode json -p)" \
  || bad "pi spawn wrong: out=$run_out calls=$(cat "$tmp/pi-calls")"
printf '{\n  "harness": "codex"\n}\n' > "$repo/.planning/config.json"
out="$(cd "$repo" && bash "$D" 21-codex "$H/21-demo/21-test.prompt.md" --state-dir "$H/21-demo" 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF 'harness unavailable: codex not found' \
  && ok "experimental harness, missing binary → loud receipt + exit 1 (never a silent pi fallback)" \
  || bad "codex receipt: rc=$rc out=$out"
printf '{\n  "harness": "opencode"\n}\n' > "$repo/.planning/config.json"
out="$(cd "$repo" && bash "$D" 21-oc "$H/21-demo/21-test.prompt.md" --state-dir "$H/21-demo" 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF "error: harness 'opencode' has no headless dispatch mapping" \
  && ok "no-mapping harness refused loudly" || bad "opencode refusal: rc=$rc out=$out"
printf '{\n  "harness": "bogus"\n}\n' > "$repo/.planning/config.json"
out="$(cd "$repo" && bash "$D" 21-bogus "$H/21-demo/21-test.prompt.md" --state-dir "$H/21-demo" 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF "error: unknown harness 'bogus'" \
  && ok "unknown harness → visible error" || bad "bogus refusal: rc=$rc out=$out"
printf 'this is not json\n' > "$repo/.planning/config.json"
out="$(cd "$repo" && bash "$repo/.agents/skills/shippEdd/scripts/runs-dir.sh" harness 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF 'the harness query refuses to guess' \
  && ok "corrupt config: harness query fails loud" || bad "corrupt harness: rc=$rc out=$out"
rm -f "$repo/.planning/config.json"

echo "case 22 — --status live readout (todo 20)"
mkdir -p "$H/22-demo"
cat > "$H/22-demo/22-demo.prompt.md" <<'EOF'
Read the persona.

## Task
You are researching phase 22-demo for the shippEdd workflow in this repo.
EOF
cat > "$H/22-demo/22-demo.log" <<'EOF'
{"type":"session","version":3,"id":"u","timestamp":0,"cwd":"/x"}
{"type":"agent_start"}
{"type":"message_end","message":{"role":"assistant","content":[],"api":"x","provider":"z","model":"zai/glm-5.3","usage":{"input":273000,"output":12000,"cacheRead":9500000,"cacheWrite":0,"totalTokens":264000,"cost":{"input":0,"output":0,"cacheRead":0,"cacheWrite":0,"total":0.12}},"stopReason":"stop"}}
{"type":"tool_execution_start","toolCallId":"c1","toolName":"bash","args":{"command":"bash .agents/skills/shippEdd/scripts/dispatch.sh --status"}}
{"type":"tool_execution_start","toolCallId":"c2","toolName":"grep","args":{"pattern":"harness","path":"scripts/dispatch.sh"}}
EOF
printf '12345\n' > "$H/22-demo/22-demo.running"
st="$(bash "$repo/.agents/skills/shippEdd/scripts/dispatch.sh" --status --state-dir "$H/22-demo")"
printf '%s' "$st" | grep -qF 'task: You are researching phase 22-demo' \
  && ok "--status renders the task line" || bad "task line missing (st=$st)"
printf '%s' "$st" | grep -qF 'grep /harness/ in scripts/dispatch.sh' \
  && ok "--status renders the rolling tool-call log" || bad "tool log missing (st=$st)"
printf '%s' "$st" | grep -qF '1 turn ↑273k ↓12k R9.5M $0.1200 ctx:264k zai/glm-5.3' \
  && ok "--status renders the footer stats" || bad "footer missing (st=$st)"
printf 'text-only log\n## RESEARCH COMPLETE\n' > "$H/22-demo/22-text.log"
printf 'Read the persona.\n\n## Task\nYou are testing the floor.\n' > "$H/22-demo/22-text.prompt.md"
st2="$(bash "$repo/.agents/skills/shippEdd/scripts/readout.sh" "$H/22-demo" 22-text)"
printf '%s' "$st2" | grep -qF 'task: You are testing the floor.' && ! printf '%s' "$st2" | grep -qF 'turn' \
  && ok "text-mode log renders the floor: task only, no footer" || bad "floor wrong (st2=$st2)"

echo "case 23 — tilde display law: home-dir runs home renders ~/ (todo 16)"
case23_home="$tmp/home"   # 08-08 deviation: the plan snippet spells the sandbox home path literally, which the authored-text sweep greps; this var keeps every runtime path identical
mkdir -p "$case23_home/runs/23"
printf '{\n  "runs": { "dir": "%s" }\n}\n' "$case23_home/runs" > "$repo/.planning/config.json"
out="$(cd "$repo" && HOME="$case23_home" SHIPPEDD_EXECUTOR_CMD=cat \
  bash "$repo/.agents/skills/shippEdd/scripts/dispatch.sh" 23-test "$H/21-demo/21-test.prompt.md" --state-dir "$case23_home/runs/23" 2>&1)"
printf '%s' "$out" | grep -qF '→ ~/runs/23/23-test.log' \
  && ok 'a runs home under $HOME renders ~/ in the dispatch receipt' \
  || bad "tilde receipt wrong: $out"
rm -f "$repo/.planning/config.json"

echo "case 24 — claude headless mapping: per-role --allowedTools + --model passthrough (CCS-03/06, todo 26)"
mkdir -p "$tmp/bin-fake-claude" "$H/24-demo"
cat > "$tmp/bin-fake-claude/claude" <<'EOF'
#!/usr/bin/env bash
echo "claude $*" >> "$CLAUDE_CALLS"
cat > /dev/null
echo "## FAKE COMPLETE"
EOF
chmod +x "$tmp/bin-fake-claude/claude"
printf 'Read the persona.\n\n## Task\nYou are testing claude headless dispatch.\n' > "$H/24-demo/24-research.prompt.md"
printf '{\n  "harness": "claude"\n}\n' > "$repo/.planning/config.json"
: > "$tmp/claude-calls"
run_out="$(cd "$repo" && PATH="$tmp/bin-fake-claude:$PATH" CLAUDE_CALLS="$tmp/claude-calls" \
  bash "$D" 24-research "$H/24-demo/24-research.prompt.md" --state-dir "$H/24-demo" --role researcher --model claude-sonnet-4-6)"
for _ in $(seq 1 50); do [ -s "$tmp/claude-calls" ] && break; sleep 0.1; done   # nohup race guard
if grep -qF 'claude -p' "$tmp/claude-calls" \
   && grep -qF -- '--model claude-sonnet-4-6' "$tmp/claude-calls" \
   && grep -qF -- '--allowedTools' "$tmp/claude-calls" \
   && grep -qF 'Edit(.planning/phases/**)' "$tmp/claude-calls" \
   && grep -qF 'Bash(bash .agents/skills/shippEdd/scripts/state-dir.sh:*)' "$tmp/claude-calls"; then
  ok "claude headless: -p + --model passthrough + researcher-scoped --allowedTools (CCS-03/06)"
else
  bad "claude mapping wrong: out=$run_out calls=$(cat "$tmp/claude-calls")"
fi
: > "$tmp/claude-calls"
run_out="$(cd "$repo" && PATH="$tmp/bin-fake-claude:$PATH" CLAUDE_CALLS="$tmp/claude-calls" \
  bash "$D" 24-01 "$H/24-demo/24-research.prompt.md" --state-dir "$H/24-demo" --role executor --wt "$tmp/24-wt" --model claude-sonnet-4-6)"
for _ in $(seq 1 50); do [ -s "$tmp/claude-calls" ] && break; sleep 0.1; done
if grep -qF "Edit($tmp/24-wt/**)" "$tmp/claude-calls" \
   && grep -qF 'Edit(.planning/phases/**)' "$tmp/claude-calls"; then
  ok "executor role: Edit scoped to the passed worktree + the state-dir SUMMARY write"
else
  bad "executor scope wrong: calls=$(cat "$tmp/claude-calls")"
fi
: > "$tmp/claude-calls"
run_out="$(cd "$repo" && PATH="$tmp/bin-fake-claude:$PATH" CLAUDE_CALLS="$tmp/claude-calls" \
  bash "$D" 24-bare "$H/24-demo/24-research.prompt.md" --state-dir "$H/24-demo")"
for _ in $(seq 1 50); do [ -s "$tmp/claude-calls" ] && break; sleep 0.1; done
if [ "$(grep -cF -- '--allowedTools' "$tmp/claude-calls" || true)" -eq 0 ]; then
  ok "absent --role = plain claude -p (no permission flags — back-compat)"
else
  bad "unexpected flags: calls=$(cat "$tmp/claude-calls")"
fi
out="$(cd "$repo" && bash "$D" 24-noWt "$H/24-demo/24-research.prompt.md" --state-dir "$H/24-demo" --role executor 2>&1)"; rc=$?
if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF 'error: --role executor needs --wt'; then
  ok "executor role without --wt is refused loudly"
else
  bad "expected --wt refusal, got: rc=$rc out=$out"
fi
rm -f "$repo/.planning/config.json"

echo "case 25 — denial-orphaned marker flips to .failed with the recovery receipt (CCS-05)"
mkdir -p "$H/25-demo"
printf '999999999\n' > "$H/25-demo/25-demo.running"
printf 'some output\nBlocked by auto mode · /permissions to review\n' > "$H/25-demo/25-demo.log"
w="$(bash "$W" .planning 25 demo research 25-demo 2>&1)"; wrc=$?
if [ "$wrc" -eq 2 ] && [ -f "$H/25-demo/25-demo.failed" ] && [ ! -f "$H/25-demo/25-demo.running" ] \
   && grep -qF 'permission denial detected' "$H/25-demo/25-demo.failed" \
   && grep -qF '/permissions' "$H/25-demo/25-demo.failed" \
   && printf '%s' "$w" | grep -qF 'resolved 25-demo: failed — permission denial detected'; then
  ok "denial-orphaned .running flips to .failed; reason + hand-apply path named (CCS-05)"
else
  bad "deny flip wrong: rc=$wrc out=$w marker=$(cat "$H/25-demo/25-demo.failed" 2>/dev/null)"
fi
printf '999999999\n' > "$H/25-demo/25-clean.running"
printf 'text-only log\n' > "$H/25-demo/25-clean.log"
w="$(bash "$W" .planning 25 demo research 25-clean 2>&1)"; wrc=$?
if [ "$wrc" -eq 2 ] && [ -f "$H/25-demo/25-clean.running" ] && [ ! -f "$H/25-demo/25-clean.failed" ]; then
  ok "plain abort keeps the orphaned .running (advisory; only denials flip)"
else
  bad "negative case wrong: rc=$wrc"
fi
rm -f "$H/25-demo/25-clean.running" "$H/25-demo/25-demo.failed" "$H/25-demo/25-clean.failed"

echo "case 26 — spelling drift guard: zero lowercase or third-spelling suite-namespace tokens in any suite *.sh/*.md; capital-E shippEdd is the one spelling (FPT-07 — flips 10-FX1's lowercase canon)"
# The two alternatives are split ('shippe''d[d]' / 'shipped''[E]dd') so this file's
# own text never matches the sweep — runtime joins them. Bare on purpose (no slash):
# the label default, mktemp prefixes, and close-comment prose are swept too.
fpt_pat='shippe''d[d]|shipped''[E]dd'
fpt_hits="$(grep -rnE "$fpt_pat" "$skill_src" --include='*.sh' --include='*.md' || true)"
if [ -z "$fpt_hits" ]; then
  ok "suite source carries zero lowercase or third-spelling namespace tokens — capital-E shippEdd is the one spelling"
else
  bad "non-canonical namespace tokens: $fpt_hits"
fi
mkdir -p "$tmp/fx1-guard"
# the seeds are split at runtime ('ship''pedd' / 'ship''pedEdd') so this file never
# carries the literal misspellings; flag.md still carries them — the must-flag control
printf '%s\n' \
  'git branch ship''pedd/research/phase-99-guard HEAD' \
  'git branch -D ship''pedd/implement/phase-99-guard' \
  'git branch ship''pedd/scan/codebase-scan99 HEAD' \
  'the third spelling: ship''pedEdd/implement/phase-99-guard in implement' \
  'label0=ship''pedd; mktemp -d -t ship''pedd-gh-mirror.XXXXXX; ship''pedd backfill:' > "$tmp/fx1-guard/flag.md"
n="$(grep -cE "$fpt_pat" "$tmp/fx1-guard/flag.md" || true)"
if [ "$n" -eq 5 ]; then
  ok "guard matches every misspelling: lowercase research/implement/scan refs, the third spelling, and the non-slash tokens (label default, mktemp prefix, comment prose)"
else
  bad "guard matched $n of the 5 seeded misspellings"
fi
printf '%s\n' \
  'bash .agents/skills/shippEdd/scripts/dispatch.sh codebase-scan .agents/skills/shippEdd/prompts/codebase-scan.md --role scan' \
  'S="$repo/.agents/skills/shippEdd/implement/scripts"' \
  'git merge-base shippEdd/implement/phase-12-drift trunk > "$H/12-drift/trunk/fork-base"' \
  'git branch shippEdd/scan/codebase-scan HEAD; label0=shippEdd; mktemp -d -t shippEdd-gh-mirror.XXXXXX' \
  'the shippEdd workflow runs the shippEdd selftest; repo https://github.com/progressEdd/shippEdd.git; the work shipped' \
  'FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/fake-executor.sh"' > "$tmp/fx1-guard/keep.md"
k="$(grep -cE "$fpt_pat" "$tmp/fx1-guard/keep.md" || true)"
if [ "$k" -eq 0 ]; then
  ok "guard exempts the must-keep forms: install paths, canonical refs and the scan label, runs-home paths, product-name prose, GitHub URLs, plain English 'shipped', and the uppercase env vars"
else
  bad "guard flagged a must-keep line: $(grep -nE "$fpt_pat" "$tmp/fx1-guard/keep.md" || true)"
fi
rm -rf "$tmp/fx1-guard"
if grep -qF 'label0=shippEdd' "$skill_src/scripts/gh-mirror.sh" \
   && grep -qF '`["shippEdd"]`' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF '`["shippEdd"]`' "$skill_src/bootstrap/README.md" \
   && grep -qF '`["shippEdd"]`' "$skill_src/bootstrap/templates/README.md" \
   && ! grep -rqF '["ship''pedd"]' "$skill_src" --include='*.md' --include='*.sh'; then
  ok "the GitHub label default is shippEdd everywhere — gh-mirror's label0 and all three config docs (FPT-13); adoption is a rename, never create-and-relabel"
else
  bad "GitHub label default not swept"
fi

echo "case 27 — harness-instructions drift guard: per-harness files extracted, canonical persona paths, one shared completion contract, unpinned personas (HAR-10, todo 30/32)"
h12h="$skill_src/bootstrap/templates/harness"
h12_dirs="$(find "$skill_src" -type d -name harness | wc -l)"
if [ "$h12_dirs" -eq 1 ] && [ -f "$h12h/claude.md" ] && [ -f "$h12h/hermes.md" ] \
   && [ "$(ls "$h12h")" = "$(printf 'claude.md\nhermes.md')" ]; then
  ok "templates/harness/ is the suite's only harness folder and carries exactly claude.md + hermes.md (HAR-04/09)"
else
  bad "harness-folder shape wrong: dirs=$h12_dirs files=[$(ls "$h12h" 2>/dev/null || echo none)]"
fi
if ! grep -qF 'CLAUDE PERMISSIONS' "$skill_src/bootstrap/SKILL.md" \
   && ! grep -qF 'CLAUDE SKILLS' "$skill_src/bootstrap/SKILL.md" \
   && ! grep -qF 'Claude Code harness —' "$skill_src/bootstrap/SKILL.md" \
   && ! grep -qF 'Bash(bash .agents/skills/shippEdd/scripts/state-dir.sh:*)' "$skill_src/bootstrap/SKILL.md" \
   && ! grep -qF 'sh .agents/skills/shippEdd/bootstrap/scripts/link-skills.sh' "$skill_src/bootstrap/SKILL.md" \
   && ! grep -qF '~/.hermes/config.yaml' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF 'read `templates/harness/claude.md` and follow it' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF 'read `templates/harness/hermes.md` and follow it' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF 'the per-harness instruction files (`templates/harness/claude.md`, `templates/harness/hermes.md`) are never scaffolded' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF 'HARNESS   (only when the chosen harness has a per-harness file' "$skill_src/bootstrap/SKILL.md" \
   && grep -qF 'Claude Code harness — permission rules' "$h12h/claude.md" \
   && grep -qF 'Claude Code harness — skills discovery' "$h12h/claude.md" \
   && grep -qF 'CLAUDE PERMISSIONS' "$h12h/claude.md" \
   && grep -qF 'CLAUDE SKILLS' "$h12h/claude.md" \
   && grep -qF 'Bash(bash .agents/skills/shippEdd/scripts/state-dir.sh:*)' "$h12h/claude.md" \
   && grep -qF '~/.hermes/config.yaml' "$h12h/hermes.md"; then
  ok "the wizard's claude/hermes blocks live only in the per-harness files; SKILL.md carries the read-and-render pointer, the gate placeholder, and the never-scaffolded note (HAR-01/02/03/05)"
else
  bad "extraction shape wrong — inline blocks remain or per-harness files lost content"
fi
p4='"command": "sh \"$CLAUDE_PROJECT_DIR'
if [ "$(grep -cF "$p4" "$skill_src/README.md")" -eq 1 ] \
   && [ "$(grep -cF "$p4" "$h12h/claude.md")" -eq 1 ] \
   && [ "$(grep -hF "$p4" "$skill_src/README.md" | sed 's/^[[:space:]]*//')" = "$(grep -hF "$p4" "$h12h/claude.md" | sed 's/^[[:space:]]*//')" ]; then
  ok "P4 lockstep: the SessionStart command line is unique and byte-identical in README.md and templates/harness/claude.md"
else
  bad "P4 lockstep broken: README=[$(grep -hF "$p4" "$skill_src/README.md")] claude=[$(grep -hF "$p4" "$h12h/claude.md")]"
fi
if ! grep -q '\.pi/agents' "$skill_src/define/SKILL.md" && ! grep -q '\.pi/agents' "$skill_src/review/SKILL.md" \
   && grep -qF 'Read .agents/skills/shippEdd/bootstrap/personas/researcher.md and operate as that agent for the task below.' "$skill_src/prompts/research-prompt.md" \
   && grep -qF 'Read .agents/skills/shippEdd/bootstrap/personas/verifier.md and operate as that agent for the task below.' "$skill_src/prompts/verify-prompt.md" \
   && grep -qF 'prompts/research-prompt.md' "$skill_src/define/SKILL.md" \
   && grep -qF 'prompts/verify-prompt.md' "$skill_src/review/SKILL.md"; then
  ok "dispatched prompts point at the canonical personas through the hoisted templates; zero .pi/agents/ hardcodes in define/review (P1/P3, HAR-08)"
else
  bad "prompt-template shape wrong"
fi
p6="some harnesses (Claude Code's auto mode) block that"
p6hit="$(grep -rlF "$p6" "$skill_src" --include='*.md' | sort)"
if [ "$p6hit" = "$(printf '%s\n%s' "$skill_src/prompts/codebase-scan.md" "$skill_src/prompts/completion-contract.md")" ] \
   && [ "$(grep -cF "$p6" "$skill_src/prompts/completion-contract.md")" -eq 1 ] \
   && [ "$(grep -cF "$p6" "$skill_src/prompts/codebase-scan.md")" -eq 1 ] \
   && grep -qF 'prompts/completion-contract.md' "$skill_src/prompts/research-prompt.md" \
   && grep -qF 'prompts/completion-contract.md' "$skill_src/prompts/verify-prompt.md" \
   && grep -qF 'prompts/completion-contract.md' "$skill_src/define/SKILL.md" \
   && grep -qF 'prompts/completion-contract.md' "$skill_src/review/SKILL.md"; then
  ok "one shared completion contract: the reworded denial sentence lives in exactly the skeleton + the scan's pinned instance; every dispatcher composes from prompts/completion-contract.md (P2/P6, HAR-08)"
else
  bad "completion-contract shape wrong: files=[$p6hit]"
fi
if ! grep -q '^# model' "$skill_src"/bootstrap/personas/*.md \
   && [ "$(grep -c '^\*\*Model selection' "$skill_src/bootstrap/README.md")" -eq 1 ] \
   && grep -qF "harness's saved default" "$skill_src/bootstrap/README.md"; then
  ok "personas carry no model comment; the one Model-selection entry in bootstrap/README.md tells the saved-default story (HAR-12)"
else
  bad "model-comment shape wrong"
fi
if grep -qF "harness's saved default" "$skill_src/bootstrap/SKILL.md" \
   && grep -qF "harness's saved default" "$skill_src/define/SKILL.md" \
   && grep -qF "harness's saved default" "$skill_src/review/SKILL.md" \
   && grep -qF "harness's saved default" "$skill_src/implement/SKILL.md" \
   && ! grep -rqiw 'tier' "$skill_src/bootstrap/SKILL.md" "$skill_src/bootstrap/README.md" "$skill_src/define/SKILL.md" "$skill_src/review/SKILL.md" "$skill_src/wayfind/MAP.md" "$skill_src"/bootstrap/personas/*.md; then
  ok "every dispatch surface tells the saved-default story; the tier vocabulary is gone (HAR-11)"
else
  bad "saved-default story incomplete or tier vocabulary remains"
fi

echo "case 28 — state-dir default: .shippEdd on a fresh repo, legacy .planning honored when that is what exists, overrides untouched (FPT-01/02)"
sd="$tmp/sd-repo"; git init -q "$sd"
SD="$skill_src/scripts/state-dir.sh"
r="$(cd "$sd" && bash "$SD")"
[ "$r" = .shippEdd ] && ok "fresh repo (neither folder exists): the default is .shippEdd" || bad "fresh default=$r (want .shippEdd)"
mkdir -p "$sd/.planning"; r="$(cd "$sd" && bash "$SD")"
[ "$r" = .planning ] && ok "legacy .planning alone: honored by the fallback read — the default-reliant live repos keep working un-migrated" || bad "legacy fallback=$r"
mkdir -p "$sd/.shippEdd"; r="$(cd "$sd" && bash "$SD")"
[ "$r" = .shippEdd ] && ok "both present: .shippEdd wins (resolved first, silently)" || bad "both=$r"
mkdir -p "$sd/.pi"; printf '{\n  "state_dir": "legacy-pin"\n}\n' > "$sd/.pi/planning.json"; r="$(cd "$sd" && bash "$SD")"
[ "$r" = legacy-pin ] && ok "state_dir under the OLD name still resolves — the transitional fallback keeps consumers' pins alive until each repo renames its own file (TBS-02)" || bad "legacy fallback=$r"
printf '{\n  "state_dir": "custom-dir"\n}\n' > "$sd/.pi/shippEdd.json"; r="$(cd "$sd" && bash "$SD")"
[ "$r" = custom-dir ] && ok "state_dir in .pi/shippEdd.json wins over both defaults AND the old-name file — the config file is renamed; FPT-02's keeps-its-name clause is superseded on the record (TBS-01, todo 36)" || bad "override=$r"
r="$(cd "$sd" && PLANNING_DIR=env-dir bash "$SD")"
[ "$r" = env-dir ] && ok "\$PLANNING_DIR still wins every default — precedence unchanged" || bad "env=$r"
chain='`$PLANNING_DIR` env → `.pi/shippEdd.json` `state_dir` → `.shippEdd`'
if [ "$(grep -lF "$chain" "$skill_src"/*/SKILL.md | wc -l)" -eq 6 ] \
   && ! grep -qF '→ `.planning`)' "$skill_src"/*/SKILL.md "$skill_src/scripts/state-dir.sh"; then
  ok "every skill's Step 0 and the resolver tell the .shippEdd story; the old default chain is gone"
else
  bad "Step-0 default chain not swept across the six skills"
fi

echo "case 29 — the in-repo runs tree: home is <tree>/runs, mirrors nest inside the tree, ledger and mirror never share a parent, the tree is ignore-coverable (FPT-03/05/10/11/12)"
R="$repo/.agents/skills/shippEdd/scripts/runs-dir.sh"
h29="$(cd "$repo" && bash "$R" home)"; b29="$(cd "$repo" && bash "$R" worktree-base)"
if [ "$h29" = "$TR/runs" ] && [ "$b29" = "$tmp" ]; then
  ok "absent config, worktrees mode: home = <tree base>/shippEdd/runs, worktree-base = the detected worktrees folder — the flat tmp default is retired (FPT-03/11/12)"
else
  bad "default placement wrong: home=$h29 base=$b29 (want $TR/runs, $tmp)"
fi
out="$(disp ok 09-05 prod)"; echo "$out"
w="$(bash "$S/watch-wave.sh" .planning 09 demo 09-05 2>&1)"; wrc=$?
ledger29="$H/09-demo/09-05/09-05.done"; mirror29="$TR/implement/phase-09-demo"
if [ "$wrc" -eq 0 ] && [ -f "$ledger29" ] && [ -d "$mirror29" ] \
   && git worktree list --porcelain | grep -qF "worktree $mirror29" \
   && [ ! -e "$TR/09-demo" ] && [ ! -e "$TR/09-05" ]; then
  ok "after a dispatch: the plan's ledger sits at <tree>/runs/<NN>-<slug>/<id>/ and the mirror at <tree>/implement/phase-<NN>-<slug>/ — one tree, two namespaces, no phase dir at the tree root (FPT-05)"
else
  bad "placement wrong: rc=$wrc ledger=$ledger29 mirror=$mirror29 out=$out"
fi
if [ "$(basename "$TR")" = shippEdd ] && [ "$(basename "$H")" = runs ] && [ "$(dirname "$H")" = "$TR" ] \
   && [ "$(dirname "$mirror29")" = "$TR/implement" ] && [ "$(dirname "$ledger29")" != "$(dirname "$mirror29")" ]; then
  ok "the ledger root is the tree's dedicated runs/ subdir, never the tree root — phase dirs never sit beside run-kind namespaces (FPT-11)"
else
  bad "tree shape wrong: TR=$TR H=$H mirror=$mirror29"
fi
h29b="$(cd "$repo2" && bash "$repo2/.agents/skills/shippEdd/scripts/runs-dir.sh" home)"; b29b="$(cd "$repo2" && bash "$repo2/.agents/skills/shippEdd/scripts/runs-dir.sh" worktree-base)"
if [ "$h29b" = "$repo2/shippEdd/runs" ] && [ "$b29b" = "$repo2" ]; then
  ok "branch-mode repo (no linked worktrees, no runs.dir): the tree lands at the repo root — home = <repo>/shippEdd/runs, worktree-base = the repo root (FPT-03, decision 4)"
else
  bad "branch-mode placement wrong: home=$h29b base=$b29b"
fi
if [ -f "$repo2/shippEdd/runs/10-demo/10-01/10-01.done" ] && git -C "$repo2" status --porcelain | grep -qx '?? shippEdd/'; then
  ok "branch-mode bookkeeping landed inside the repo-root tree (case 10's run), and the un-ignored tree shows as exactly one untracked entry — the documented entry covers it"
else
  bad "branch-mode ledger/status wrong: $(git -C "$repo2" status --porcelain)"
fi
printf 'shippEdd/\n' >> "$repo2/.gitignore"
if ! git -C "$repo2" status --porcelain | grep -q 'shippEdd/'; then
  ok "with the wizard-seeded .gitignore entry (shippEdd/) the advisory tree never dirties git status (FPT-10) — and case 10's merge-back already tolerated it un-ignored"
else
  bad "tree still visible in status after the ignore entry"
fi

echo "case 30 — DISP-02 hardened: the ledger AND the tree base are refused inside the state dir — lexically (..) and case-insensitively (FPT-04)"
for cfg30 in '.planning' '.PLANNING' "$repo/.planning/scratch/.."; do
  printf '{\n  "runs": { "dir": "%s" }\n}\n' "$cfg30" > "$repo/.planning/config.json"
  out30="$(cd "$repo" && bash "$R" home 2>&1)"; rc30=$?
  if [ "$rc30" -ne 0 ] && printf '%s' "$out30" | grep -qF "resolves inside the state dir '.planning'" && printf '%s' "$out30" | grep -qF '(DISP-02)'; then
    ok "runs.dir '$cfg30' refused — nothing per-run may live under the state dir"
  else
    bad "guard missed runs.dir='$cfg30': rc=$rc30 out=$out30"
  fi
done
# deviation (13-03-D1): the plan pinned '.shippEdd' inside the loop above, but the
# sandbox's state dir is the legacy .planning (13-01's pin — cases 1–27 exercise the
# fallback read), where a .shippEdd tree base is a dot-differing SIBLING, not under
# the state dir, so the refusal cannot fire there. Pinned in a scratch repo whose
# state dir IS .shippEdd (the 13-01 default) — the guard and its message are unchanged:
sd30="$tmp/sd30-repo"; git init -q "$sd30"; mkdir -p "$sd30/.shippEdd"
printf '{\n  "runs": { "dir": ".shippEdd" }\n}\n' > "$sd30/.shippEdd/config.json"
out30="$(cd "$sd30" && bash "$repo/.agents/skills/shippEdd/scripts/runs-dir.sh" home 2>&1)"; rc30=$?
if [ "$rc30" -ne 0 ] && printf '%s' "$out30" | grep -qF "resolves inside the state dir '.shippEdd'" && printf '%s' "$out30" | grep -qF '(DISP-02)'; then
  ok "runs.dir '.shippEdd' refused in a .shippEdd-state repo — the 13-01 default spelling cannot host the tree either"
else
  bad "guard missed runs.dir='.shippEdd' (state .shippEdd): rc=$rc30 out=$out30"
fi
out30="$(cd "$repo" && bash "$R" worktree-base 2>&1)"; rc30=$?
if [ "$rc30" -ne 0 ] && printf '%s' "$out30" | grep -qF 'resolves inside the state dir'; then
  ok "every query refuses while any per-run location sits under the state dir — worktree-base included (the missing guard FPT-04 named)"
else
  bad "worktree-base query did not refuse: rc=$rc30 out=$out30"
fi
rm -f "$repo/.planning/config.json"

echo "case 31 — the codebase scan joins the convention: bookkeeping at the ledger root, a branch LABEL minted at HEAD and discarded with the map, never a worktree (FPT-06)"
if grep -qF 'git branch shippEdd/scan/codebase-scan HEAD' "$skill_src/define/SKILL.md" \
   && grep -qF 'git branch -D shippEdd/scan/<id>' "$skill_src/define/SKILL.md" \
   && grep -qF 'Run-kind admission (decision 8, amended phase 13 / FPT-06)' "$skill_src/define/SKILL.md" \
   && grep -qF 'git branch shippEdd/scan/codebase-scan HEAD' "$skill_src/bootstrap/SKILL.md"; then
  ok "define + bootstrap mint and discard the scan label; the admission rule carries the phase-13 amendment on the record"
else
  bad "scan-label prose missing from define/SKILL.md or bootstrap/SKILL.md"
fi
mkdir -p "$H/codebase-scan" "$repo/.planning/codebase"
head31="$(git rev-parse HEAD)"
wt31_before="$(git worktree list --porcelain | grep -c '^worktree ')"
git branch shippEdd/scan/codebase-scan "$head31"
printf 'scan prompt stub\n' > "$H/codebase-scan/codebase-scan.prompt.md"
cat > "$tmp/scan-fake.sh" <<EOF
#!/usr/bin/env bash
cat >/dev/null
for f in stack architecture conventions testing; do printf -- '**Mapped:** 2026-12-28\n\n# %s\n\nsynthetic remap.\n' "\$f" > ".planning/codebase/\$f.md"; done
mv "$H/codebase-scan/codebase-scan.running" "$H/codebase-scan/codebase-scan.done"
echo "## MAP COMPLETE"
EOF
chmod +x "$tmp/scan-fake.sh"
run31="$(cd "$repo" && FAKE_MODE=ok SHIPPEDD_EXECUTOR_CMD="$tmp/scan-fake.sh" \
  bash "$repo/.agents/skills/shippEdd/scripts/dispatch.sh" codebase-scan "$H/codebase-scan/codebase-scan.prompt.md" --state-dir "$H/codebase-scan" --role scan)"; echo "$run31"
for _ in $(seq 1 50); do [ -f "$H/codebase-scan/codebase-scan.done" ] && break; sleep 0.1; done
if [ -f "$H/codebase-scan/codebase-scan.done" ] && [ "$(basename "$(dirname "$H/codebase-scan")")" = runs ] \
   && [ -d "$H/09-demo" ] && [ "$(dirname "$H/codebase-scan")" = "$(dirname "$H/09-demo")" ]; then
  ok "scan bookkeeping lands at the ledger root — <tree>/runs/codebase-scan/, a sibling of the phase dirs, never inside one (FPT-11)"
else
  bad "scan bookkeeping misplaced: $run31"
fi
if [ "$(git rev-parse shippEdd/scan/codebase-scan)" = "$head31" ] \
   && ! git worktree list --porcelain | grep -qF 'refs/heads/shippEdd/scan/'; then
  ok "the label points at the dispatch HEAD and is never checked out — no scan worktree exists (the empty-master pattern is not used)"
else
  bad "scan label shape wrong"
fi
git branch -D shippEdd/scan/codebase-scan >/dev/null
if [ -z "$(git branch --list 'shippEdd/scan/*')" ] && grep -qF '**Mapped:** 2026-12-28' "$repo/.planning/codebase/stack.md"; then
  ok "once the map's artifacts land the label is discarded (-D safe: it carries no work); the map is the durable product"
else
  bad "label discard / map artifact wrong"
fi
if [ "$(git worktree list --porcelain | grep -c '^worktree ')" -eq "$wt31_before" ] \
   && [ "$(cd "$repo" && bash "$R" mode)" = worktrees ]; then
  ok "topology untouched: no scan worktree was created, so the sandbox still auto-detects worktrees mode from its own linked worktrees (the base-detection hazard cannot fire)"
else
  bad "a scan worktree flipped the topology"
fi
rm -rf "$repo/.planning/codebase"

echo "case 32 — the port script: refs → remote twins → mirrors/tree → bookkeeping → state dir → label; dry-run, live-PID refusal, stale --force, idempotence, forced two-step, --skip-remote/--skip-state-dir (FPT-08/09/13)"
P32="$repo/.agents/skills/shippEdd/scripts/port-to-shippEdd.sh"
[ -x "$P32" ] && ok "port-to-shippEdd.sh ships executable in the shared scripts home (FPT-08)" || bad "port script missing or not executable: $P32"
ns_old="ship""pedd"      # the legacy namespace, split so this file stays guard-clean (case 26)
mkport() {  # mkport <dir> <with-mirror:1|0> — a scratch repo on the OLD footprint: lowercase refs, a bare remote with twins, a tracked .planning, a linked worktree
  local d="$1" with_mirror="$2"
  git init -q "$d"; git -C "$d" config user.email selftest@shippEdd.invalid; git -C "$d" config user.name "shippEdd selftest"
  git -C "$d" checkout -q -b main
  mkdir -p "$d/.planning/phases/01-port" "$d/02-worktrees"
  printf -- '---\nwave: 1\ndepends_on: []\ntarget: main\n---\n' > "$d/.planning/phases/01-port/01-01-PLAN.md"
  printf '# State\n' > "$d/.planning/STATE.md"; printf '# Roadmap\n' > "$d/.planning/ROADMAP.md"
  printf '{\n  "github": {"mirror": true, "repo": "o/r", "labels": ["%s"]}\n}\n' "$ns_old" > "$d/.planning/config.json"
  git -C "$d" add -A; git -C "$d" commit -q -m "legacy footprint"
  git -C "$d" branch "$ns_old/implement/phase-01-port" main
  git -C "$d" branch "$ns_old/research/phase-02-port" main
  git -C "$d" worktree add -q "$d/02-worktrees/prod-wt" -b wt
  if [ "$with_mirror" = 1 ]; then
    git -C "$d" worktree add -q "$d/02-worktrees/$ns_old/implement/phase-01-port" "$ns_old/implement/phase-01-port"
  else
    mkdir -p "$d/02-worktrees/$ns_old/implement"      # the empty husk merge-back leaves behind
  fi
  git init -q --bare "$d-remote.git"; git -C "$d" remote add origin "$d-remote.git"
  git -C "$d" push -q origin "refs/heads/$ns_old/implement/phase-01-port" "refs/heads/$ns_old/research/phase-02-port"
}
# --- scratch A: the full port ---------------------------------------------------------------------
A="$tmp/port-a"; mkport "$A" 1
mkdir -p "$A/.pi"; printf '{\n  "state_dir": ".planning"\n}\n' > "$A/.pi/planning.json"; git -C "$A" add .pi/planning.json; git -C "$A" commit -q -m "pin"
oldA="$TMPDIR/shippEdd"; mkdir -p "$oldA/01-port/01-01" "$oldA/codebase-scan"      # A has no runs.dir → the retired flat tmp default is its legacy home
printf 'x\n' > "$oldA/01-port/01-01/01-01.done"; printf 'x\n' > "$oldA/codebase-scan/codebase-scan.done"
shaA="$(git -C "$A" rev-parse "$ns_old/implement/phase-01-port")"
mkdir -p "$tmp/fakegh-port"; printf '%s\n' "$ns_old" > "$tmp/fakegh-port/label"; : > "$tmp/gh-calls-port"
portA() { (cd "$A" && PATH="$tmp/bin-fake:$PATH" FAKEGH="$tmp/fakegh-port" GH_CALLS="$tmp/gh-calls-port" bash "$P32" "$@" 2>&1); }
dryA="$(portA --dry-run)"; rcA=$?
if [ "$rcA" -eq 0 ] && printf '%s\n' "$dryA" | grep -qF "would: git branch -m $ns_old/implement/phase-01-port → shippEdd/implement/phase-01-port" \
   && printf '%s\n' "$dryA" | grep -qF 'would: git mv .planning .shippEdd' \
   && printf '%s\n' "$dryA" | grep -qF "would: gh label edit $ns_old --name shippEdd -R o/r" \
   && [ -d "$A/.planning" ] && git -C "$A" rev-parse --verify -q "refs/heads/$ns_old/implement/phase-01-port" >/dev/null; then
  ok "--dry-run lists every planned move (refs, state dir, label) and changes nothing"
else
  bad "dry-run wrong: rc=$rcA out=$dryA"
fi
mkdir -p "$oldA/01-port"; printf '%s\n' "$$" > "$oldA/01-port/01-verify.running"   # this selftest's own PID — alive
outA="$(portA)"; rcA=$?; outF="$(portA --force)"; rcF=$?
if [ "$rcA" -eq 1 ] && [ "$rcF" -eq 1 ] && printf '%s\n' "$outA" | grep -qF "REFUSED: run '01-verify' is live (PID $$" \
   && printf '%s\n' "$outF" | grep -qF "REFUSED: run '01-verify' is live" && printf '%s\n' "$outA" | grep -qF 'watch-run.sh'; then
  ok "a live run marker refuses the port — naming the run, its PID, and the watch command — and --force does not override it"
else
  bad "live guard wrong: rc=$rcA/$rcF out=$outA force=$outF"
fi
printf '999999999\n' > "$oldA/01-port/01-verify.running"                                 # dead PID
outA="$(portA)"; rcA=$?
if [ "$rcA" -eq 1 ] && printf '%s\n' "$outA" | grep -qF 'stale .running marker(s)' && printf '%s\n' "$outA" | grep -qF -- '--force'; then
  ok "a stale (dead-PID) marker refuses by default and names --force as the way past it"
else
  bad "stale guard wrong: rc=$rcA out=$outA"
fi
outA="$(portA --force)"; rcA=$?; echo "$outA"
treeA="$A/02-worktrees/shippEdd"
if [ "$rcA" -eq 0 ] && [ "$(git -C "$A" rev-parse shippEdd/implement/phase-01-port)" = "$shaA" ] \
   && [ -z "$(git -C "$A" for-each-ref --format='%(refname)' "refs/heads/$ns_old/")" ] \
   && git -C "$A" rev-parse --verify -q refs/heads/shippEdd/research/phase-02-port >/dev/null; then
  ok "--force ports past the stale marker: every lowercase ref is renamed in place at the same SHA (implement + research label), none left behind"
else
  bad "ref rename wrong: rc=$rcA out=$outA"
fi
if git --git-dir="$A-remote.git" rev-parse --verify -q refs/heads/shippEdd/implement/phase-01-port >/dev/null \
   && git --git-dir="$A-remote.git" rev-parse --verify -q refs/heads/shippEdd/research/phase-02-port >/dev/null \
   && ! git --git-dir="$A-remote.git" rev-parse --verify -q "refs/heads/$ns_old/implement/phase-01-port" >/dev/null 2>&1; then
  ok "remote twins renamed: the new refs pushed, the old deleted — never both spellings live on the remote"
else
  bad "remote rename wrong: $(git --git-dir="$A-remote.git" for-each-ref --format='%(refname)')"
fi
mirrorA="$treeA/implement/phase-01-port"
if [ -d "$mirrorA" ] && [ ! -e "$A/02-worktrees/$ns_old" ] \
   && git -C "$A" worktree list --porcelain | grep -qF "worktree $mirrorA" \
   && ! git -C "$A" worktree list --porcelain | grep -q '^prunable' \
   && [ -z "$(git -C "$mirrorA" status --porcelain 2>&1)" ]; then
  ok "the live mirror moved under the tree (git worktree move + repair), the empty legacy husk is gone, nothing prunable"
else
  bad "mirror move wrong: $(git -C "$A" worktree list --porcelain)"
fi
if [ ! -e "$A/.planning" ] && git -C "$A" ls-files .shippEdd/STATE.md | grep -q . \
   && [ "$(cd "$A" && bash "$repo/.agents/skills/shippEdd/scripts/state-dir.sh")" = .shippEdd ]; then
  ok "the tracked state dir moved by git mv (history kept, files still tracked) and resolves as .shippEdd — the fallback read is no longer needed"
else
  bad "state dir move wrong: $(git -C "$A" status --porcelain | head -n 3)"
fi
if [ -f "$treeA/runs/01-port/01-01/01-01.done" ] && [ -f "$treeA/runs/codebase-scan/codebase-scan.done" ] \
   && [ -f "$treeA/runs/01-port/01-verify.running" ] \
   && [ -z "$(ls -d "$oldA"/[0-9][0-9]-* "$oldA"/codebase-scan* 2>/dev/null)" ]; then
  ok "runs bookkeeping moved into <tree>/runs/ — the phase ledger dir and the scan dir, the stale marker riding along; the old home holds neither any more"
else
  bad "bookkeeping move wrong: old=[$(ls "$oldA" 2>/dev/null)] new=[$(ls "$treeA/runs" 2>/dev/null)]"
fi
if grep -qF '"state_dir": ".shippEdd"' "$A/.pi/planning.json" && grep -qF '["shippEdd"]' "$A/.shippEdd/config.json" \
   && ! grep -qF "\"$ns_old\"" "$A/.shippEdd/config.json" "$A/.pi/planning.json"; then
  ok "config rewrites: the state_dir pin and the github.labels default follow the rename"
else
  bad "config rewrites wrong"
fi
if [ "$(cat "$tmp/fakegh-port/label")" = shippEdd ] && [ "$(cat "$tmp/fakegh-port/label-edited-from")" = "$ns_old" ] \
   && grep -qF "label edit $ns_old --name shippEdd -R o/r" "$tmp/gh-calls-port"; then
  ok "the GitHub label is RENAMED (gh label edit <old> --name shippEdd) — never create-and-relabel; labeled issues carry over"
else
  bad "label rename wrong: calls=$(cat "$tmp/gh-calls-port" 2>/dev/null)"
fi
outA2="$(portA)"; rcA2=$?
if [ "$rcA2" -eq 0 ] && printf '%s\n' "$outA" | grep -qF "ref     $ns_old/implement/phase-01-port → shippEdd/implement/phase-01-port" \
   && printf '%s\n' "$outA" | grep -qF 'state   .planning → .shippEdd' \
   && printf '%s\n' "$outA2" | grep -qF 'port     nothing to do' \
   && ! printf '%s\n' "$outA2" | grep -qF 'label edit'; then
  ok "the receipt prints one repo-relative line per move (path-display law), and a re-run is idempotent — nothing to do, no second label edit"
else
  bad "receipt/idempotence wrong: first=$outA second=$outA2"
fi
# --- scratch B: forced two-step + --skip-remote + --skip-state-dir (the empty-husk shape) ---------
B="$tmp/port-b"; mkport "$B" 0
oldB="$tmp/tmp-b/shippEdd"; mkdir -p "$oldB/01-port/01-01"; printf 'x\n' > "$oldB/01-port/01-01/01-01.done"
outB="$(cd "$B" && TMPDIR="$tmp/tmp-b" SHIPPEDD_PORT_TWO_STEP=1 bash "$P32" --skip-remote --skip-state-dir 2>&1)"; rcB=$?; echo "$outB"
treeB="$B/02-worktrees/shippEdd"
if [ "$rcB" -eq 0 ] && [ -z "$(git -C "$B" for-each-ref --format='%(refname)' "refs/heads/$ns_old/")" ] \
   && [ -z "$(git -C "$B" branch --list 'shippEdd-port-tmp*')" ] \
   && [ -d "$treeB/implement" ] && [ ! -e "$B/02-worktrees/$ns_old" ] && [ ! -e "$B/02-worktrees/.shippEdd.port-tmp" ] \
   && [ -f "$treeB/runs/01-port/01-01/01-01.done" ] \
   && git -C "$B" worktree list --porcelain | grep -qF "worktree $B/02-worktrees/prod-wt" && ! git -C "$B" worktree list --porcelain | grep -q '^prunable'; then
  ok "forced two-step mode (the case-insensitive-filesystem recipe): refs and the husk tree dir rename through a scratch name, nothing scratch remains, the ledger follows, the sibling worktree stays healthy"
else
  bad "two-step port wrong: rc=$rcB out=$outB refs=$(git -C "$B" for-each-ref --format='%(refname)' refs/heads/)"
fi
if git --git-dir="$B-remote.git" rev-parse --verify -q "refs/heads/$ns_old/implement/phase-01-port" >/dev/null 2>&1 \
   && ! git --git-dir="$B-remote.git" rev-parse --verify -q refs/heads/shippEdd/implement/phase-01-port >/dev/null 2>&1; then
  ok "--skip-remote leaves the remote twins exactly as they were (handled by hand later)"
else
  bad "--skip-remote touched the remote"
fi
if [ -d "$B/.planning" ] && [ ! -e "$B/.shippEdd" ] && [ "$(cd "$B" && bash "$repo/.agents/skills/shippEdd/scripts/state-dir.sh")" = .planning ]; then
  ok "--skip-state-dir leaves .planning in place — still honored through the fallback read (this repo's own at-ship shape)"
else
  bad "--skip-state-dir touched the state dir"
fi

echo "case 33 — graduation-stamp guard: review's ship sweep names the five stamp fields and both field guards (TLQ-04, todo 35)"
if grep -qF 'status: delivered' "$skill_src/review/SKILL.md" \
   && grep -qF 'delivered_by:' "$skill_src/review/SKILL.md" \
   && grep -qF 'delivered_date:' "$skill_src/review/SKILL.md" \
   && grep -qF 'delivered_pr:' "$skill_src/review/SKILL.md" \
   && grep -qF 'delivered_evidence:' "$skill_src/review/SKILL.md" \
   && grep -qF 'moves without re-stamping' "$skill_src/review/SKILL.md" \
   && grep -qF 'bare number, never' "$skill_src/review/SKILL.md"; then
  ok "review's ship sweep spells the graduation stamp — the five fields (status: delivered, delivered_by, delivered_date, delivered_pr, delivered_evidence) plus both guards (never re-stamp, PR stored bare)"
else
  bad "graduation-stamp prose missing from review/SKILL.md"
fi

echo
if [ "$fail" -eq 0 ]; then echo "SELFTEST PASSED ($pass checks)"; exit 0; fi
echo "SELFTEST FAILED ($fail failed, $pass passed)" >&2
exit 1
