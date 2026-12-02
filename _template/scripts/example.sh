#!/usr/bin/env bash
# Example helper script. Use scripts for steps that should be deterministic
# rather than re-derived by the agent each time. Paths are relative to the
# skill directory.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <arg>" >&2
  exit 1
fi

echo "example.sh received: $1"
