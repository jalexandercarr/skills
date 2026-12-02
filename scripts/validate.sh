#!/usr/bin/env bash
# Validates every skill in skills/ against the Agent Skills format:
#   - skills/<dir>/SKILL.md exists with YAML frontmatter
#   - `name` matches the directory, lowercase/digits/hyphens, <= 64 chars
#   - `description` is present and <= 1024 chars
# Also checks that every plugin manifest uses the same plugin name.
set -euo pipefail
shopt -s nullglob

readonly REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly SKILLS_DIR="$REPO_ROOT/skills"
readonly NAME_PATTERN='^[a-z0-9]+(-[a-z0-9]+)*$'
readonly MAX_NAME_LENGTH=64
readonly MAX_DESCRIPTION_LENGTH=1024
readonly PLUGIN_MANIFESTS=(
  "$REPO_ROOT/plugin.json"
  "$REPO_ROOT/.claude-plugin/plugin.json"
  "$REPO_ROOT/.claude-plugin/marketplace.json"
)

frontmatter_field() {
  local file="$1" field="$2"
  awk -v field="$field" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && index($0, field ":") == 1 { sub("^" field ":[ ]*", ""); print; exit }
  ' "$file"
}

# First top-level "name" value in a JSON file; good enough for our manifests.
json_name() {
  sed -n 's/^  "name": *"\([^"]*\)".*/\1/p' "$1" | head -n 1
}

errors=0
fail() { echo "ERROR: $*" >&2; errors=$((errors + 1)); }

skill_count=0
for dir in "$SKILLS_DIR"/*/; do
  skill="$(basename "$dir")"
  skill_file="$dir/SKILL.md"
  if [[ ! -f "$skill_file" ]]; then
    fail "$skill: missing SKILL.md"
    continue
  fi
  skill_count=$((skill_count + 1))

  name="$(frontmatter_field "$skill_file" name)"
  description="$(frontmatter_field "$skill_file" description)"

  [[ -z "$name" ]] && fail "$skill: frontmatter missing 'name'"
  [[ -n "$name" && "$name" != "$skill" ]] && fail "$skill: name '$name' must match directory name"
  [[ -n "$name" && ! "$name" =~ $NAME_PATTERN ]] && fail "$skill: name must be lowercase letters, digits, and single hyphens"
  (( ${#name} > MAX_NAME_LENGTH )) && fail "$skill: name exceeds $MAX_NAME_LENGTH chars"
  [[ -z "$description" ]] && fail "$skill: frontmatter missing 'description'"
  (( ${#description} > MAX_DESCRIPTION_LENGTH )) && fail "$skill: description exceeds $MAX_DESCRIPTION_LENGTH chars"
done

plugin_name=""
for manifest in "${PLUGIN_MANIFESTS[@]}"; do
  if [[ ! -f "$manifest" ]]; then
    fail "missing manifest ${manifest#"$REPO_ROOT"/}"
    continue
  fi
  name="$(json_name "$manifest")"
  plugin_name="${plugin_name:-$name}"
  [[ "$name" != "$plugin_name" ]] && fail "${manifest#"$REPO_ROOT"/}: name '$name' differs from '$plugin_name'"
done

if (( errors > 0 )); then
  echo "$errors error(s) found." >&2
  exit 1
fi
echo "OK: $skill_count skill(s) valid; plugin '$plugin_name'."
