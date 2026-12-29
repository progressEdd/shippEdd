#!/usr/bin/env bash
# shippEdd runs-placement resolver (DISP-02/03/04/05; FPT-03/04/11/12). One config
# source — <state>/config.json's "runs" section + the sibling "disposition" and
# "archive_cadence" keys — plus the repo's worktree topology. Absent config =
# documented defaults, never a guess beyond them (the absent-means-default law).
#
# Usage: runs-dir.sh <what>   — prints exactly one line:
#   home          the runs ledger root (markers, logs, prompt files, ledgers) —
#                 <tree>/runs, absolute (FPT-11): runs/<NN>-<slug>/… and runs/codebase-scan<k>/
#   mode          work-context mode: "worktrees" | "branch"
#   worktree-base the folder the shippEdd tree lives in — run worktrees are created
#                 under it at <base>/shippEdd/<kind>/phase-…, so mirrors nest inside
#                 the tree (FPT-05), absolute
#   display       "relative" | "absolute" — how receipts and docs print paths
#   disposition   "pr" | "auto-merge" — how merge-back lands finished work
#   archive-cadence  N — review's archive offer fires every N shipped phases
#   harness       the harness dispatch.sh spawns headlessly — absent = pi (todo 21)
#
# The tree (phase 13, decisions 2/4/6/7): ONE on-disk shippEdd/ tree per repo —
# under the detected worktrees folder for worktrees-mode repos, at the repo root
# for branch-mode repos — holding the run-kind mirrors (implement/, research/,
# scan/ … at the exact branch path) and the ledger (runs/). runs.dir names the
# TREE BASE (FPT-12): the folder the tree lives in; the ledger always resolves at
# <dir>/shippEdd/runs/. The flat tmp default is retired (FPT-03).
# Documented defaults (absent config): tree base = the detected worktrees folder,
# else the repo root; mode auto-detect (worktrees iff git worktree list reports a
# linked worktree, else branch); display relative; disposition pr; archive-cadence 5.
# Guard (DISP-02, hardened FPT-04): a ledger or tree base resolving inside the
# state dir is refused — compared lexically (./, ../, // normalized; symlinks are
# not chased — every default and wizard-written config is lexical) and
# case-insensitively, so a case-variant state_dir spelling on a case-insensitive
# filesystem cannot slip per-run state under the state dir. Nothing per-run may
# ever land under the state dir.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
state="$("$here/state-dir.sh")"

runs_cfg() {  # runs_cfg <key> — prints the "runs.<key>" string value, or nothing
  [ -f "$root/$state/config.json" ] || return 0
  grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$root/$state/config.json" \
    | head -n1 | sed -e 's/^[^:]*://' -e 's/[[:space:]]*"//' -e 's/"$//' || true
}
runs_flag() {  # runs_flag <key> — exit 0 iff "<key>": true is set
  [ -f "$root/$state/config.json" ] && grep -q "\"$1\"[[:space:]]*:[[:space:]]*true" "$root/$state/config.json"
}
disposition_cfg() {  # top-level "disposition" — merge-back's landing mode
  [ -f "$root/$state/config.json" ] || return 0
  grep -o '"disposition"[[:space:]]*:[[:space:]]*"[^"]*"' "$root/$state/config.json" \
    | head -n1 | sed -e 's/^[^:]*://' -e 's/[[:space:]]*"//' -e 's/"$//' || true
}
archive_cadence_cfg() {  # top-level "archive_cadence" — review's archive-offer cadence
  [ -f "$root/$state/config.json" ] || return 0
  grep -o '"archive_cadence"[[:space:]]*:[[:space:]]*[0-9][0-9]*' "$root/$state/config.json" \
    | head -n1 | sed -e 's/^[^:]*://' -e 's/[[:space:]]//g' || true
}
harness_cfg() {  # top-level "harness" — which harness dispatch spawns headlessly (todo 21)
  [ -f "$root/$state/config.json" ] || return 0
  grep -o '"harness"[[:space:]]*:[[:space:]]*"[^"]*"' "$root/$state/config.json" \
    | head -n1 | sed -e 's/^[^:]*://' -e 's/[[:space:]]*"//' -e 's/"$//' || true
}

mode_cfg="$(runs_cfg mode)"
dir_cfg="$(runs_cfg dir)"

# --- worktree topology: the detected worktrees folder is the default tree base ----
linked="$(git worktree list --porcelain 2>/dev/null | awk '/^worktree /{n++} END{print n+0}')"
detected=""
if [ "$linked" -ge 2 ]; then
  # first LINKED worktree (entry 2+ of the porcelain list); its dirname is the worktrees folder
  first="$(git worktree list --porcelain | awk 'f&&/^worktree /{print substr($0,10);exit} /^worktree /{f=1}')"
  [ -n "$first" ] && detected="$(dirname "$first")"
fi

# --- the tree, its base, and the ledger (FPT-03/05/11/12; decisions 2/4/6/7) --------
# runs.dir = the tree BASE (FPT-12) — the folder the shippEdd/ tree lives in; absent →
# the detected worktrees folder (worktrees mode), else the repo root (branch mode).
if [ -n "$dir_cfg" ]; then
  case "$dir_cfg" in
    /*) tree_base="$dir_cfg" ;;
    *)  tree_base="$root/$dir_cfg" ;;
  esac
elif [ -n "$detected" ]; then
  tree_base="$detected"
else
  tree_base="$root"
fi
tree="$tree_base/shippEdd"   # capital-E on disk (decisions 4/5); the .shippEdd state dir differs by its dot — no collision, even case-insensitively
home="$tree/runs"            # the ledger root (decision 7 / FPT-11): a dedicated subdir, never the tree root — phase dirs never sit beside run-kind namespaces
base="$tree_base"            # worktree-base: dispatch-plan.sh mints mirrors at <base>/<branch path>, and the branch path begins with the tree's own name — so mirrors nest inside the tree with zero change to that formula (FPT-05)

# --- guard: nothing per-run may live under the state dir (DISP-02; hardened FPT-04) --
lexnorm() {  # lexical absolute path: collapses . and .., drops duplicate slashes (no symlink chase)
  local p="$1" out="" seg
  case "$p" in /*) ;; *) p="$PWD/$p" ;; esac
  IFS='/' read -r -a lex_segs <<< "${p#/}"
  for seg in ${lex_segs[@]+"${lex_segs[@]}"}; do
    case "$seg" in
      ''|.) ;;
      ..)   out="${out%/*}"; [ -z "$out" ] && out=/ ;;
      *)    out="$out/$seg" ;;
    esac
  done
  printf '%s' "${out:-/}"
}
under() {  # under <path> <dir> — exit 0 iff <path> is <dir> or lies beneath it (case-insensitive, lexical)
  local p a
  p="$(lexnorm "$1")"; a="$(lexnorm "$2")"; a="${a%/}"
  case "${p,,}/" in "${a,,}/"*) return 0 ;; esac
  return 1
}
for guard_name in home worktree-base; do
  case "$guard_name" in home) guard_val="$home" ;; *) guard_val="$base" ;; esac
  if under "$guard_val" "$root/$state"; then
    echo "runs-dir: $guard_name '$guard_val' resolves inside the state dir '$state' — nothing per-run may live there (DISP-02)" >&2
    exit 1
  fi
done

# --- mode (unchanged semantics) ---------------------------------------------------------
if [ -n "$mode_cfg" ]; then
  mode="$mode_cfg"
elif [ "$linked" -ge 2 ]; then
  mode="worktrees"
else
  mode="branch"
fi

case "${1:?usage: runs-dir.sh home|mode|worktree-base|display|disposition|archive-cadence}" in
  home)          printf '%s\n' "$home" ;;
  mode)          printf '%s\n' "$mode" ;;
  worktree-base) printf '%s\n' "$base" ;;
  display)       if runs_flag absolute_paths; then echo absolute; else echo relative; fi ;;
  disposition)   d="$(disposition_cfg)"; printf '%s\n' "${d:-pr}" ;;
  archive-cadence)
    c="$(archive_cadence_cfg)"
    case "${c:-}" in ''|0|*[!0-9]*) c=5 ;; esac   # absent, 0, or garbage = documented default 5 (decision 8)
    printf '%s\n' "$c" ;;
  harness)
    # Loud on a corrupt config (gh-mirror's law — a silent harness=pi from a
    # broken file is banned); only this query guards: the other queries keep
    # their documented absent-means-default silence (unchanged behavior).
    if [ -f "$root/$state/config.json" ]; then
      o="$(grep -o '{' "$root/$state/config.json" | wc -l || true)"   # 08-06 deviation: pipefail+set -e would kill the script at a brace-less file before the loud message
      c="$(grep -o '}' "$root/$state/config.json" | wc -l || true)"
      if [ "$o" -eq 0 ] || [ "$o" -ne "$c" ]; then
        echo "runs-dir: $state/config.json exists but is unreadable or not JSON — the harness query refuses to guess (fix the file or remove the harness key; absent = pi)" >&2
        exit 1
      fi
    fi
    h="$(harness_cfg)"
    printf '%s\n' "${h:-pi}" ;;
  *) echo "unknown query: $1 (want home|mode|worktree-base|display|disposition|archive-cadence|harness)" >&2; exit 1 ;;
esac
