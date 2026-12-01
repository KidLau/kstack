#!/usr/bin/env bash
# Install kstack into GitHub Copilot's user folder. No arguments needed:
#   skills -> ~/.copilot/skills/          (all 57)
#   agents -> ~/.copilot/agents/*.agent.md (kid-agent, comment-reviewer)
# Re-running is safe: files that already exist are left untouched.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_SKILLS="$SRC_DIR/skills"
SRC_AGENTS="$SRC_DIR/agents"

SKILLS_ROOT="$HOME/.copilot/skills"
AGENTS_ROOT="$HOME/.copilot/agents"

[ -d "$SRC_SKILLS" ] || { echo "Error: source skills dir missing: $SRC_SKILLS" >&2; exit 1; }

echo "Skills -> $SKILLS_ROOT"
echo "Agents -> $AGENTS_ROOT"
mkdir -p "$SKILLS_ROOT"

installed=0; skipped=0
for d in "$SRC_SKILLS"/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  dest="$SKILLS_ROOT/$name"
  if [ -e "$dest" ]; then
    echo "  skip   $name (exists)"
    skipped=$((skipped + 1))
    continue
  fi
  cp -R "$d" "$dest"
  echo "  +      $name"
  installed=$((installed + 1))
done
echo "Skills: $installed installed, $skipped skipped."

convert_agent() {
  # Rewrite a kstack agent definition into Copilot's custom-agent frontmatter.
  local src="$1" dst="$2" name="$3"
  local desc
  desc="$(sed -n 's/^description:[[:space:]]*//p' "$src" | head -n 1)"
  {
    echo "---"
    echo "name: $name"
    echo "description: $desc"
    # Keep subagents out of the top-level agent picker; they are delegates of kid-mode.
    echo "user-invocable: false"
    if [ "$name" = "comment-reviewer" ]; then
      echo "tools: ['read', 'search']"
    fi
    echo "---"
    awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$src"
  } > "$dst"
}

mkdir -p "$AGENTS_ROOT"
for src in "$SRC_AGENTS"/*.md; do
  [ -f "$src" ] || continue
  name="$(basename "$src" .md)"
  dest="$AGENTS_ROOT/$name.agent.md"
  if [ -e "$dest" ]; then
    echo "  skip   agent $name (exists)"
    continue
  fi
  convert_agent "$src" "$dest" "$name"
  echo "  +      agent $name"
done

echo "Done. In chat, type /kid-mode to start."
