#!/usr/bin/env bash
# Install kstack into an agent harness's user (personal) skill folder.
# Default harness: GitHub Copilot in VS Code.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_SKILLS="$SRC_DIR/skills"
SRC_AGENTS="$SRC_DIR/agents"

HARNESS="copilot"
INSTALL_AGENTS=1
PROJECT=0
FORCE=0

usage() {
  cat <<EOF
Install kstack into an agent harness. By default this installs everything:
all 57 skills plus the two subagents (kid-agent, comment-reviewer).

Usage: ./install.sh [options]

Options:
  --harness NAME   Target harness: copilot | claude | codex   (default: copilot)
  --no-agents      Skip the two subagents (skills only)
  --project        Install into the current project instead of the user folder
  --force          Overwrite existing skills/agents with the same name
  --help           Show this help

Default locations (user folder):
  copilot   ~/.copilot/skills/          agents: ~/.copilot/agents/*.agent.md
  claude    ~/.claude/skills/           agents: ~/.claude/agents/*.md
  codex     ~/.agents/skills/           agents: not supported (skills only)

Project locations (with --project, relative to the current directory):
  copilot   .github/skills/  agents: .github/agents/
  claude    .claude/skills/  agents: .claude/agents/
  codex     .agents/skills/  agents: not supported

Examples:
  ./install.sh                       # Copilot: all skills + both agents
  ./install.sh --no-agents           # skills only
  ./install.sh --harness claude      # Claude, full install
  ./install.sh --project --force     # full install into current project
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      [ "$#" -ge 2 ] || { echo "Error: --harness needs a value" >&2; exit 1; }
      HARNESS="$2"; shift 2 ;;
    --agents) INSTALL_AGENTS=1; shift ;;
    --no-agents) INSTALL_AGENTS=0; shift ;;
    --project) PROJECT=1; shift ;;
    --force) FORCE=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Error: unknown option '$1'" >&2; usage >&2; exit 1 ;;
  esac
done

case "$HARNESS" in
  copilot)
    if [ "$PROJECT" -eq 1 ]; then SKILLS_ROOT="$PWD/.github/skills"; AGENTS_ROOT="$PWD/.github/agents"
    else SKILLS_ROOT="$HOME/.copilot/skills"; AGENTS_ROOT="$HOME/.copilot/agents"; fi ;;
  claude)
    if [ "$PROJECT" -eq 1 ]; then SKILLS_ROOT="$PWD/.claude/skills"; AGENTS_ROOT="$PWD/.claude/agents"
    else SKILLS_ROOT="$HOME/.claude/skills"; AGENTS_ROOT="$HOME/.claude/agents"; fi ;;
  codex)
    [ "$PROJECT" -eq 1 ] && SKILLS_ROOT="$PWD/.agents/skills" || SKILLS_ROOT="$HOME/.agents/skills"
    AGENTS_ROOT="" ;;
  *)
    echo "Error: unsupported harness '$HARNESS' (copilot|claude|codex)" >&2; exit 1 ;;
esac

[ -d "$SRC_SKILLS" ] || { echo "Error: source skills dir missing: $SRC_SKILLS" >&2; exit 1; }

echo "Harness : $HARNESS"
echo "Target  : $SKILLS_ROOT"
mkdir -p "$SKILLS_ROOT"

installed=0; skipped=0
for d in "$SRC_SKILLS"/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  dest="$SKILLS_ROOT/$name"
  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    echo "  skip   $name (exists; use --force to overwrite)"
    skipped=$((skipped + 1))
    continue
  fi
  rm -rf "$dest"
  cp -R "$d" "$dest"
  echo "  +      $name"
  installed=$((installed + 1))
done
echo "Skills: $installed installed, $skipped skipped."

tools_line() {
  # Optional tool restriction for the read-only reviewer agent.
  [ "$1" = "comment-reviewer" ] || return 0
  case "$HARNESS" in
    copilot) echo "tools: ['read', 'search']" ;;
    claude)  echo "tools: Read, Grep, Glob" ;;
  esac
}

convert_agent() {
  # Rewrite a kstack agent definition into the target harness frontmatter.
  local src="$1" dst="$2" name="$3"
  local desc
  desc="$(sed -n 's/^description:[[:space:]]*//p' "$src" | head -n 1)"
  {
    echo "---"
    echo "name: $name"
    echo "description: $desc"
    tools_line "$name"
    # Keep subagents out of the top-level agent picker; they are delegates of kid-mode.
    echo "user-invocable: false"
    echo "---"
    awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$src"
  } > "$dst"
}

if [ "$INSTALL_AGENTS" -eq 1 ]; then
  if [ -z "$AGENTS_ROOT" ]; then
    echo " Agents : skipped (agent conversion not supported for $HARNESS)"
  else
    echo " Agents : $AGENTS_ROOT"
    mkdir -p "$AGENTS_ROOT"
    for src in "$SRC_AGENTS"/*.md; do
      [ -f "$src" ] || continue
      name="$(basename "$src" .md)"
      case "$HARNESS" in
        copilot) dest="$AGENTS_ROOT/$name.agent.md" ;;
        claude)  dest="$AGENTS_ROOT/$name.md" ;;
      esac
      if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
        echo "  skip   agent $name (exists; use --force to overwrite)"
        continue
      fi
      convert_agent "$src" "$dest" "$name"
      echo "  +      agent $name"
    done
  fi
fi

echo "Done. In chat, type /kid-mode to start."
