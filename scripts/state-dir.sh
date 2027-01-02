#!/usr/bin/env bash
# shippEdd state-dir resolver.
# Precedence: $PLANNING_DIR env -> .pi/shippEdd.json "state_dir" (transitional
# fallback: .pi/planning.json — TBS-02) -> the default
# folder: .shippEdd when it exists (or when nothing does — a fresh repo gets it),
# else a legacy .planning when that is what exists on disk (FPT-01, phase 13 /
# decision 1: the rename with a fallback read, so the default-reliant live repos
# keep working un-migrated; scripts/port-to-shippEdd.sh migrates on demand).
# Prints exactly one line: the state dir path, relative to the repo root.
set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root"

if [ -n "${PLANNING_DIR:-}" ]; then
  printf '%s\n' "$PLANNING_DIR"
  exit 0
fi

# The harness config file: .pi/shippEdd.json — renamed from .pi/planning.json in
# phase 15 (todo 36, TBS-01: phase 12 decision 16 / FPT-02's "keeps its name"
# clause is superseded on the record). The old name is read as a TRANSITIONAL
# fallback (TBS-02): consumers whose state_dir / models.* pins still sit under
# .pi/planning.json (snappEdd, stevedore, touchstone) keep resolving until each
# renames its own file — the fallback is a transition, never a permanent
# dual-read. The new name wins when both exist; a file without a state_dir key
# falls through to the next candidate.
for cfg in .pi/shippEdd.json .pi/planning.json; do
  [ -f "$cfg" ] || continue
  dir="$(grep -o '"state_dir"[[:space:]]*:[[:space:]]*"[^"]*"' "$cfg" \
    | head -n1 \
    | sed -e 's/^[^:]*://' -e 's/[[:space:]]*"//' -e 's/"$//' || true)"
  if [ -n "$dir" ]; then
    printf '%s\n' "$dir"
    exit 0
  fi
done

if [ -d .shippEdd ] || [ ! -d .planning ]; then
  printf '%s\n' '.shippEdd'   # the default (FPT-01): present, or nothing legacy exists
else
  printf '%s\n' '.planning'   # legacy fallback read: the old default is what exists on disk
fi
