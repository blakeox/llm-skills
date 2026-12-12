#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bundled_args=()
if [[ $# -gt 0 && "$1" != --* ]]; then
    bundled_args=(--dest "$1")
    shift
else
    bundled_args=(--legacy-dir "${CODEX_HOME:-$HOME/.codex}/skills")
fi

python3 "$SCRIPT_DIR/validate-skill-bench.py"
python3 "$SCRIPT_DIR/sync-codex-skills.py" "${bundled_args[@]}" "$@"
