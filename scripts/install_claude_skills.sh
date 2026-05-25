#!/usr/bin/env bash
# Install Claude Code skills from this repo via symlinks.
#
# Usage:
#   install_claude_skills.sh                   # global install ->
#                                              # ~/.claude/skills/
#   install_claude_skills.sh /path/to/project  # project install ->
#                                              # <project>/.claude/skills/
#
# Each subdirectory of ai/skills/ that contains a SKILL.md is treated as a skill.
# Symlinks are created in the target directory; existing symlinks are updated.


#!/usr/bin/env bash

# Safer bash behavior:
# -e : exit on error
# -u : error on undefined vars
# pipefail : fail if pipe command fails
set -euo pipefail

# Get repo root relative to this script
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

SKILLS_SRC="$REPO_ROOT/ai/skills"

# Default install location unless custom path provided
if [[ $# -eq 0 ]]; then
    TARGET_DIR="$HOME/.claude/skills"
else
    TARGET_DIR="$1/.claude/skills"
fi

# Create destination directory if needed
mkdir -p "$TARGET_DIR"

installed=0

# Recursively find all SKILL.md files
while read -r skill_file; do

    # Get containing directory of SKILL.md
    skill_dir="$(dirname "$skill_file")"

    # Convert full path into relative path
    relative_path="${skill_dir#$SKILLS_SRC/}"

    target_path="$TARGET_DIR/$relative_path"

    mkdir -p "$target_path"

    dest_file="$target_path/SKILL.md"

    # Skip if source and destination are same file
    if [[ -e "$dest_file" ]] && \
       [[ "$(realpath "$skill_file")" == "$(realpath "$dest_file")" ]]; then

        echo "Skipping existing identical file: $relative_path"
        continue
    fi

    # Force overwrite existing file
    cp -f "$skill_file" "$dest_file"

    echo "Installed: $relative_path"

    ((installed++))

# Process substitution keeps loop in current shell
done < <(find "$SKILLS_SRC" -type f -name "SKILL.md")

echo "Installed $installed skills"
