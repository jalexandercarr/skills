#!/usr/bin/env bash
# Symlinks each skill in skills/ into one or more agent skill directories,
# so edits here are picked up immediately by every agent. Use this for local
# development; others can install the repo as a plugin instead (see README).
#
# usage: scripts/install.sh [target-dir ...]
# Default targets: ~/.claude/skills (Claude Code) and ~/.agents/skills (Codex CLI and other Agent Skills tools).
# Override with arguments or SKILL_TARGETS="dir1 dir2".
set -euo pipefail
shopt -s nullglob

readonly REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly DEFAULT_TARGETS="$HOME/.claude/skills $HOME/.agents/skills"

"$REPO_ROOT/scripts/validate.sh"

if [[ $# -gt 0 ]]; then
  targets=("$@")
else
  read -r -a targets <<< "${SKILL_TARGETS:-$DEFAULT_TARGETS}"
fi

for target in "${targets[@]}"; do
  mkdir -p "$target"
  for skill_file in "$REPO_ROOT"/skills/*/SKILL.md; do
    skill_dir="$(dirname "$skill_file")"
    skill="$(basename "$skill_dir")"

    link="$target/$skill"
    if [[ -e "$link" && ! -L "$link" ]]; then
      echo "SKIP: $link exists and is not a symlink" >&2
      continue
    fi
    ln -sfn "$skill_dir" "$link"
    echo "linked $link -> $skill_dir"
  done
done
