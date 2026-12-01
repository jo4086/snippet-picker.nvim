#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
export SNIPPET_PICKER_ROOT="$PWD"
profile="$(mktemp -d)"
trap 'rm -rf "$profile"' EXIT
export XDG_CONFIG_HOME="$profile/config" XDG_DATA_HOME="$profile/data"
export XDG_STATE_HOME="$profile/state" XDG_CACHE_HOME="$profile/cache"

run() {
  "${NVIM:-nvim}" --headless -u NONE -i NONE -n -l tests/run.lua "$@"
}

run missing.lua
run source.lua
run smoke.lua "${1:?Provide the LuaSnip checkout}" "${2:?Provide the Snacks.nvim checkout}"
run edge.lua "$1" "$2"
