#!/usr/bin/env bash
# Install Claude Code skills from this repo via symlinks.
#
# Usage:
#   install_claude_skills.sh                    # global install -> ~/.claude/skills/
#   install_claude_skills.sh /path/to/project   # project install -> <project>/.claude/skills/
#
# Each subdirectory of ai/skills/ that contains a SKILL.md is treated as a skill.
# Symlinks are created in the target directory; existing symlinks are updated.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/ai/skills"

if [[ $# -eq 0 ]]; then
    TARGET_DIR="$HOME/.claude/skills"
else
    TARGET_DIR="$1/.claude/skills"
fi

mkdir -p "$TARGET_DIR"

installed=0

for skill_dir in "$SKILLS_SRC"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    skill_name="$(basename "$skill_dir")"
    link="$TARGET_DIR/$skill_name"

    ln -sfn "$skill_dir" "$link"
    echo "Installed: $skill_name -> $link"
    installed=$((installed + 1))
done

echo ""
echo "$installed skill(s) installed to $TARGET_DIR"
