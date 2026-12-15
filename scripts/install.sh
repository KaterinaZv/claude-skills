#!/usr/bin/env bash
# Install skills (and optionally rules) without the plugin marketplace.
#
# Usage:
#   ./scripts/install.sh                      # all skills -> ~/.claude/skills (global)
#   ./scripts/install.sh --plugin unity       # only one plugin's skills
#   ./scripts/install.sh --project ../MyGame  # into <project>/.claude/skills
#   ./scripts/install.sh --rules              # also copy rules/CLAUDE.md to ~/.claude/CLAUDE.md (backs up existing)
#   ./scripts/install.sh --link               # symlink instead of copy (updates with git pull)

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$HOME/.claude"
PLUGIN=""
RULES=0
LINK=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --plugin)  PLUGIN="$2"; shift 2 ;;
    --project) TARGET="$(cd "$2" && pwd)/.claude"; shift 2 ;;
    --rules)   RULES=1; shift ;;
    --link)    LINK=1; shift ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

mkdir -p "$TARGET/skills"

for plugin_dir in "$REPO_DIR"/plugins/*/; do
  name="$(basename "$plugin_dir")"
  [[ -n "$PLUGIN" && "$PLUGIN" != "$name" ]] && continue
  for skill_dir in "$plugin_dir"skills/*/; do
    skill="$(basename "$skill_dir")"
    dest="$TARGET/skills/$skill"
    rm -rf "$dest"
    if [[ $LINK -eq 1 ]]; then
      ln -s "${skill_dir%/}" "$dest"
    else
      cp -R "${skill_dir%/}" "$dest"
    fi
    echo "✓ $name/$skill -> $dest"
  done
done

if [[ $RULES -eq 1 ]]; then
  if [[ -f "$TARGET/CLAUDE.md" ]]; then
    backup="$TARGET/CLAUDE.md.bak.$(date +%Y%m%d%H%M%S)"
    cp "$TARGET/CLAUDE.md" "$backup"
    echo "ℹ existing CLAUDE.md backed up to $backup"
  fi
  cp "$REPO_DIR/rules/CLAUDE.md" "$TARGET/CLAUDE.md"
  echo "✓ rules/CLAUDE.md -> $TARGET/CLAUDE.md"
fi

echo "Done. Restart Claude Code to pick up new skills."
