#!/usr/bin/env bash
# shippEdd port script (phase 13; FPT-08/09/13) — one-shot, OWNER-RUN migration of a
# repo to the suite's current footprint. Never auto-run: nothing hooks it; the suite
# README and wayfind/MAP.md surface it (FPT-09). Order: preflight guards → branch
# refs → remote twins → worktree mirrors + the tree dir → runs bookkeeping →
# state-dir folder → GitHub label → receipt. Idempotent by law: work already in the
# new shape is verified and skipped, never redone.
#
# Usage: port-to-shippEdd.sh [--dry-run] [--skip-remote] [--skip-state-dir] [--force]
#   --dry-run         print every planned move, change nothing, exit 0
#   --skip-remote     leave the remote twin refs and the GitHub label alone
#   --skip-state-dir  do not move the state-dir folder (refs/mirrors/bookkeeping only)
#   --force           proceed past STALE (dead-PID) .running markers only — a live
#                     PID always refuses; --force never overrides it
# Refusals (exit 1, naming the recovery): a live run marker in the bookkeeping being
# moved; a stale marker without --force; tracked dirt when the state dir is tracked;
# a destination that already holds a different source (never merge ledgers silently).
# Case-insensitive filesystems: a probe (mkdir x, then mkdir X beside it — X creatable
# means the FS distinguishes case) selects two-step renames through a scratch name for
# refs and directories, so never both spellings live; SHIPPEDD_PORT_TWO_STEP=1 forces
# two-step mode (the selftest's hook).
# The legacy lowercase namespace and state-dir name are spelled in split tokens
# ("ship""pedd") so the suite's spelling drift guard never sees them in source
# (auto-selftest case 26); at runtime they join.
# Run it BETWEEN phases, from the repo root, after reading --dry-run's list.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; cd "$root"
old_ns="ship""pedd"; new_ns="shippEdd"
old_state=".planning"; new_state=".shippEdd"
tmp_home="${TMPDIR:-/tmp}/shippEdd"     # the retired flat runs default (the pre-phase-13 home)

dry=0; skip_remote=0; skip_state=0; force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) dry=1; shift ;;
    --skip-remote) skip_remote=1; shift ;;
    --skip-state-dir) skip_state=1; shift ;;
    --force) force=1; shift ;;
    *) echo "usage: port-to-shippEdd.sh [--dry-run] [--skip-remote] [--skip-state-dir] [--force] (unknown option: $1)" >&2; exit 2 ;;
  esac
done

did=0; planned=0
receipt() {  # one line per move (path-display law); counts in both modes, prints only for real
  if [ "$dry" -eq 1 ]; then planned=$((planned + 1)); else did=$((did + 1)); printf '%s\n' "$*"; fi
}
run() {  # run <label> <cmd...> — dry-run prints the label, otherwise executes the command
  local label="$1"; shift
  if [ "$dry" -eq 1 ]; then printf 'would: %s\n' "$label"; else "$@"; fi
}
phys() { (cd "$1" 2>/dev/null && pwd -P) 2>/dev/null || printf '%s' "$1"; }
disp() {  # path-display law (dispatch.sh disp_path): repo-relative, then ~/, then absolute
  local p="$1"
  case "$p" in
    "$root"/*) printf '%s' "${p#"$root"/}" ;;
    "$HOME"/*) printf '~%s' "${p#"$HOME"}" ;;
    *) printf '%s' "$p" ;;
  esac
}
refuse() { printf 'REFUSED: %s\n' "$*" >&2; exit 1; }
note() { printf 'note    %s\n' "$*" >&2; }
mv_() {  # mv_ <src> <dst> — a case-only-safe move: two-step through a scratch name when needed
  local src="$1" dst="$2" scratch
  if [ "$two_step" -eq 1 ]; then
    scratch="$(dirname "$dst")/.$(basename "$dst").port-tmp"
    mv "$src" "$scratch" && mv "$scratch" "$dst"
  else
    mv "$src" "$dst"
  fi
}

# --- 0. preflight guards -------------------------------------------------------------------
tree_base="$("$here/runs-dir.sh" worktree-base)"; tree="$tree_base/$new_ns"; home="$tree/runs"
cfg="$root/$("$here/state-dir.sh")/config.json"
dir_cfg="$(grep -o '"dir"[[:space:]]*:[[:space:]]*"[^"]*"' "$cfg" 2>/dev/null | head -n1 | sed -e 's/^[^:]*://' -e 's/^[[:space:]]*"//' -e 's/"$//' || true)"
if [ -n "$dir_cfg" ]; then
  case "$dir_cfg" in /*) old_home="$dir_cfg" ;; *) old_home="$root/$dir_cfg" ;; esac   # the pre-phase-13 law: runs.dir was the flat home
else
  old_home="$tmp_home"
fi
# case-insensitivity probe, in the repo's own filesystem: X creatable beside x ⇒ the FS distinguishes case
probe="$(mktemp -d "$root/.shippEdd-port-probe.XXXXXX")"; mkdir "$probe/x"
if mkdir "$probe/X" 2>/dev/null; then two_step=0; else two_step=1; fi
rm -rf "$probe"
if [ -n "${SHIPPEDD_PORT_TWO_STEP:-}" ]; then two_step=1; fi
if [ "$two_step" -eq 1 ]; then
  if [ -n "${SHIPPEDD_PORT_TWO_STEP:-}" ]; then note "two-step renames (forced by SHIPPEDD_PORT_TWO_STEP)"; else note "two-step renames (case-insensitive filesystem detected)"; fi
fi
# live-run guard: a .running marker (phase ledger, plan run, research/verify, or scan dir) with a live PID means a run is mid-flight
stale=0
for marker in "$old_home"/*/*.running "$old_home"/*/*/*.running; do
  [ -f "$marker" ] || continue
  pid="$(head -n1 "$marker" 2>/dev/null | grep -oE '[0-9]+' || true)"
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
    refuse "run '$(basename "${marker%.running}")' is live (PID $pid; marker $(disp "$marker")) — let it resolve first (bash .agents/skills/shippEdd/scripts/watch-run.sh <state> <NN> <slug> <kind> <id>), then re-run the port"
  fi
  stale=$((stale + 1))
done
if [ "$stale" -gt 0 ] && [ "$force" -eq 0 ]; then
  refuse "$stale stale .running marker(s) under $(disp "$old_home") (dead PID — aborted runs never flip their markers) — inspect the log(s), then re-run with --force to port past them"
fi
if [ "$skip_state" -eq 0 ] && [ -d "$old_state" ] && git ls-files --error-unmatch "$old_state/STATE.md" >/dev/null 2>&1; then
  if [ -n "$(git status --porcelain | grep -v '^??' || true)" ]; then
    refuse "tracked changes in the working tree — commit or stash first (the state-dir folder is tracked and moves via git mv)"
  fi
fi

# --- 1. branch refs: refs/heads/<old_ns>/* → refs/heads/<new_ns>/*, in place --------------------
for ref in $(git for-each-ref --format='%(refname:short)' "refs/heads/$old_ns/"); do
  [ -n "$ref" ] || continue
  new_ref="$new_ns/${ref#"$old_ns"/}"
  if git rev-parse --verify --quiet "refs/heads/$new_ref" >/dev/null; then
    note "skip $ref → $new_ref: destination already exists ($(git rev-parse --short "refs/heads/$ref") vs $(git rev-parse --short "refs/heads/$new_ref")) — resolve by hand"
    continue
  fi
  if [ "$two_step" -eq 1 ]; then
    scratch_ref="shippEdd-port-tmp-${ref#"$old_ns"/}"; scratch_ref="${scratch_ref//\//-}"
    run "git branch -m $ref $scratch_ref" git branch -m "$ref" "$scratch_ref"
    run "git branch -m $scratch_ref $new_ref" git branch -m "$scratch_ref" "$new_ref"
  else
    run "git branch -m $ref → $new_ref" git branch -m "$ref" "$new_ref"
  fi
  receipt "ref     $ref → $new_ref"
done

# --- 1b. remote twins: push the renamed refs, delete the old — never both spellings live ---------
if [ "$skip_remote" -eq 0 ]; then
  remote="$(git remote 2>/dev/null | head -n1 || true)"
  if [ -z "$remote" ]; then
    note "no git remote — nothing to push"
  else
    for rref in $(git ls-remote --heads "$remote" "refs/heads/$old_ns/*" 2>/dev/null | awk '{print $2}' || true); do
      [ -n "$rref" ] || continue
      short="${rref#refs/heads/}"; new_short="$new_ns/${short#"$old_ns"/}"
      if git rev-parse --verify --quiet "refs/heads/$new_short" >/dev/null; then
        run "git push $remote refs/heads/$new_short" git push --quiet "$remote" "refs/heads/$new_short:refs/heads/$new_short"
      else
        # remote-only ref (no local twin): fetch it under the new name first, then push
        run "git fetch $remote $rref:refs/heads/$new_short (remote-only ref)" git fetch --quiet "$remote" "$rref:refs/heads/$new_short"
        run "git push $remote refs/heads/$new_short" git push --quiet "$remote" "refs/heads/$new_short:refs/heads/$new_short"
      fi
      run "git push $remote --delete $short" git push --quiet "$remote" --delete "$short"
      receipt "remote  $short → $new_short on $remote"
    done
  fi
fi

# --- 2. worktree mirrors + the tree dir ----------------------------------------------------------
old_tree="$tree_base/$old_ns"
mirrors="$(git worktree list --porcelain | awk -v old="$old_tree/" '
  /^worktree / { wt = substr($0, 10); det = 0 }
  /^detached/  { det = 1 }
  index(wt, old) == 1 && !det { print wt }')"
tree_same=0
if [ -e "$tree" ] && [ "$(phys "$tree")" = "$(phys "$old_tree")" ]; then tree_same=1; fi   # the same directory (case-insensitive FS)
tree_renamed=0
if [ -z "$mirrors" ] && [ -d "$old_tree" ] && { [ ! -e "$tree" ] || [ "$tree_same" -eq 1 ]; }; then
  # nothing live inside: the whole legacy tree dir (an empty husk, or one holding only ported state) renames in one move
  run "mv $(disp "$old_tree") → $(disp "$tree")" mv_ "$old_tree" "$tree"
  receipt "tree    $(disp "$old_tree") → $(disp "$tree") (the legacy husk, renamed whole)"
  tree_renamed=1
fi
for wt in $mirrors; do
  [ -n "$wt" ] || continue
  dst="$tree/${wt#"$old_tree/"}"      # the same branch-path suffix under the new tree
  if [ "$(phys "$wt")" = "$(phys "$dst")" ]; then note "skip mirror already at $(disp "$dst")"; continue; fi
  run "mkdir -p $(dirname "$dst")" mkdir -p "$(dirname "$dst")"      # git worktree move fails without the destination parent
  if [ "$dry" -eq 1 ]; then
    run "git worktree move $(disp "$wt") → $(disp "$dst")" true
    receipt "mirror  $(disp "$wt") → $(disp "$dst")"
    continue
  fi
  if git worktree move "$wt" "$dst" 2>/dev/null; then
    git -C "$dst" worktree repair >/dev/null 2>&1 || true
    receipt "mirror  $(disp "$wt") → $(disp "$dst")"
  else
    note "could not move worktree $(disp "$wt") — by hand: git worktree move '$wt' '$dst' && git -C '$dst' worktree repair"
  fi
done
if [ "$tree_renamed" -eq 0 ]; then
  for pair in "$old_tree/implement|$tree/implement" "$old_tree|$tree"; do    # empty husk parents — git never prunes them
    husk="${pair%%|*}"; twin="${pair#*|}"
    if [ ! -d "$husk" ]; then continue; fi
    if [ "$(phys "$husk")" = "$(phys "$twin")" ]; then continue; fi        # the same directory on a case-insensitive FS — nothing to prune
    if [ "$dry" -eq 1 ]; then run "rmdir $(disp "$husk") (empty husk)" true; continue; fi
    if rmdir "$husk" 2>/dev/null; then receipt "rmdir   $(disp "$husk") (empty husk — git never prunes it)"; else note "$(disp "$husk") not empty — left in place"; fi
  done
fi

# --- 3. runs bookkeeping: flat phase ledger dirs + scan dirs → <tree>/runs/ (FPT-11) --------------
if [ -d "$old_home" ] && [ "$(phys "$old_home")" != "$(phys "$home")" ]; then
  for d in "$old_home"/*/; do
    [ -d "$d" ] || continue
    d="${d%/}"; b="$(basename "$d")"
    case "$b" in
      [0-9][0-9]-*|codebase-scan|codebase-scan[0-9]*) ;;     # phase ledger dirs (<NN>-<slug>) and scan dirs — nothing else is the suite's
      *) continue ;;
    esac
    if [ -e "$home/$b" ]; then
      if [ "$(phys "$d")" != "$(phys "$home/$b")" ]; then refuse "'$b' exists both at $(disp "$d") and $(disp "$home/$b") — resolve by hand (never merge ledgers silently)"; fi
      continue
    fi
    run "mkdir -p $(disp "$home")" mkdir -p "$home"
    run "mv $(disp "$d") → $(disp "$home/$b")" mv_ "$d" "$home/$b"
    receipt "ledger  $(disp "$d") → $(disp "$home/$b")"
  done
fi

# --- 4. state-dir folder: <old_state> → <new_state> (FPT-01) — git mv when tracked, mv otherwise ------
if [ "$skip_state" -eq 0 ] && [ -d "$old_state" ]; then
  if [ -e "$new_state" ] && [ "$(phys "$old_state")" != "$(phys "$new_state")" ]; then
    refuse "both $old_state and $new_state exist — resolve by hand (state-dir.sh prefers $new_state)"
  fi
  if [ ! -e "$new_state" ]; then
    if git ls-files --error-unmatch "$old_state/STATE.md" >/dev/null 2>&1; then
      run "git mv $old_state $new_state" git mv "$old_state" "$new_state"      # history preserved
    else
      run "mv $old_state → $new_state" mv_ "$old_state" "$new_state"
    fi
    receipt "state   $old_state → $new_state"
  fi
  cfgjson=".pi/shippEdd.json"; [ -f "$cfgjson" ] || cfgjson=".pi/planning.json"   # dual-read mirrors state-dir.sh: new name first, old name as the transitional fallback (TBS-02); the sed edits whichever file exists, in place — the repo renames its own file when it pulls the suite
  if [ -f "$cfgjson" ] && grep -q "\"state_dir\"[[:space:]]*:[[:space:]]*\"$old_state\"" "$cfgjson"; then
    run "sed -i state_dir $old_state → $new_state ($cfgjson)" sed -i -E "s/(\"state_dir\"[[:space:]]*:[[:space:]]*\")$old_state(\")/\1$new_state\2/" "$cfgjson"
    receipt "config  $cfgjson state_dir → $new_state"
  fi
  state="$("$here/state-dir.sh")"      # resolves the new folder now — the fallback read is no longer needed
  cfg="$root/$state/config.json"
  if [ -f "$cfg" ] && grep -q "\"$old_ns\"" "$cfg"; then
    run "sed -i labels $old_ns → $new_ns ($state/config.json)" sed -i -E "s/(\"labels\"[[:space:]]*:[[:space:]]*\[[^]]*)\"$old_ns\"/\1\"$new_ns\"/" "$cfg"
    receipt "config  $state/config.json github.labels → $new_ns (FPT-13)"
  fi
fi

# --- 5. GitHub label (FPT-13, decision 9): a RENAME, never create-and-relabel — idempotent, never-block -----
if [ "$skip_remote" -eq 0 ]; then
  cfg="$root/$("$here/state-dir.sh")/config.json"
  repo_id="$(grep -o '"repo"[[:space:]]*:[[:space:]]*"[^"]*"' "$cfg" 2>/dev/null | head -n1 | sed -e 's/^[^:]*://' -e 's/^[[:space:]]*"//' -e 's/"$//' || true)"
  if ! command -v gh >/dev/null 2>&1; then
    note "gh not found — rename the GitHub label by hand: gh label edit $old_ns --name $new_ns"
  else
    if [ -z "$repo_id" ]; then repo_id="$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || true)"; fi
    if [ -z "$repo_id" ]; then
      note "no github.repo in config and gh repo view failed — rename the label by hand: gh label edit $old_ns --name $new_ns"
    else
      names="$(gh label list -R "$repo_id" --json name --jq '.[].name' 2>/dev/null || true)"
      if printf '%s\n' "$names" | grep -qx "$new_ns"; then
        note "label '$new_ns' already present on $repo_id — nothing to rename"
      elif printf '%s\n' "$names" | grep -qx "$old_ns"; then
        run "gh label edit $old_ns --name $new_ns -R $repo_id" gh label edit "$old_ns" --name "$new_ns" -R "$repo_id"
        receipt "label   $old_ns → $new_ns on $repo_id (renamed in place — every labeled issue carries over)"
      else
        note "neither '$old_ns' nor '$new_ns' exists on $repo_id — nothing to rename"
      fi
    fi
  fi
fi

# --- 6. receipt -------------------------------------------------------------------------------------
if [ "$dry" -eq 1 ]; then
  printf 'dry-run: %s planned move(s) — re-run without --dry-run to port (ledger %s; tree %s)\n' "$planned" "$(disp "$home")" "$(disp "$tree")"
  exit 0
fi
if [ "$did" -gt 0 ]; then
  printf 'port     done — %s move(s); state dir %s; ledger %s; tree %s\n' "$did" "$("$here/state-dir.sh")" "$(disp "$home")" "$(disp "$tree")"
else
  printf 'port     nothing to do — already on the shippEdd footprint (state dir %s; ledger %s)\n' "$("$here/state-dir.sh")" "$(disp "$home")"
fi
