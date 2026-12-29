#!/usr/bin/env bash
# shippEdd state-dir resolver.
# Precedence: $PLANNING_DIR env -> .pi/planning.json "state_dir" -> the default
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

if [ -f .pi/planning.json ]; then
  dir="$(grep -o '"state_dir"[[:space:]]*:[[:space:]]*"[^"]*"' .pi/planning.json \
    | head -n1 \
    | sed -e 's/^[^:]*://' -e 's/[[:space:]]*"//' -e 's/"$//' || true)"
  if [ -n "$dir" ]; then
    printf '%s\n' "$dir"
    exit 0
  fi
fi

if [ -d .shippEdd ] || [ ! -d .planning ]; then
  printf '%s\n' '.shippEdd'   # the default (FPT-01): present, or nothing legacy exists
else
  printf '%s\n' '.planning'   # legacy fallback read: the old default is what exists on disk
fi
