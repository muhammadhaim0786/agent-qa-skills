#!/usr/bin/env bash
# Usage: ./install.sh
# Copies every AgentQASkills skill folder into ~/.claude/skills/ for Claude Code.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"
TARGET_DIR="$HOME/.claude/skills"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Could not find skills directory at $SOURCE_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"

count=0
for skill_dir in "$SOURCE_DIR"/*; do
  if [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]]; then
    skill_name="$(basename "$skill_dir")"
    rm -rf "$TARGET_DIR/$skill_name"
    cp -R "$skill_dir" "$TARGET_DIR/$skill_name"
    echo "Installed $skill_name"
    count=$((count + 1))
  fi
done

if [[ "$count" -eq 0 ]]; then
  echo "No skills were installed." >&2
  exit 1
fi

echo "Done. Installed $count skills into $TARGET_DIR"
