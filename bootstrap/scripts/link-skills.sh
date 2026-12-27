#!/bin/sh
# shippEdd Claude skills-discovery linker (WIZ-05, todo 27). Mirrors skills from
# .agents/skills into .claude/skills as symlinks, so Claude Code — which
# discovers skills only under .claude/skills/ — sees them, while tools that
# read .agents/ directly (Cursor, Factory, ...) never do. Invoked two ways:
# the user-applied SessionStart entry in .claude/settings.json (never
# agent-written — CCS-04) and once by the bootstrap wizard on harness=claude
# hosts (WIZ-06). Always exits 0 — never break a session. Handles both layouts:
#   .agents/skills/<skill>/SKILL.md          -> .claude/skills/<skill>
#   .agents/skills/<pack>/<skill>/SKILL.md   -> .claude/skills/<skill>
#
# Usage: sh link-skills.sh   (no arguments)
# Root resolution: $CLAUDE_PROJECT_DIR when Claude Code exports it, else this
# script's own shipped location — .agents/skills/shippEdd/bootstrap/scripts/,
# three levels below .agents/skills, which sits two levels below the repo root.
root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../../.." && cd ../.. && pwd)}"
src_root="$root/.agents/skills"
dst_root="$root/.claude/skills"

[ -d "$src_root" ] || exit 0
mkdir -p "$dst_root"

# Drop links whose target no longer exists (skill removed or renamed upstream).
for link in "$dst_root"/*; do
  [ -L "$link" ] && [ ! -e "$link" ] && rm "$link"
done

cd "$src_root" || exit 0
for f in */SKILL.md */*/SKILL.md; do
  [ -e "$f" ] || continue
  rel=$(dirname "$f")
  name=$(basename "$rel")
  target="../../.agents/skills/$rel"
  dst="$dst_root/$name"

  if [ -L "$dst" ]; then
    [ "$(readlink "$dst")" = "$target" ] && continue
    echo "link-skills: skipping $rel, .claude/skills/$name already points to $(readlink "$dst")" >&2
    continue
  fi
  if [ -e "$dst" ]; then
    echo "link-skills: skipping $rel, .claude/skills/$name is a real directory" >&2
    continue
  fi
  ln -s "$target" "$dst"
done

exit 0
