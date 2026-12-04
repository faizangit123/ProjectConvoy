#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
test_data="$(mktemp -d)"
trap 'rm -rf -- "$test_data"' EXIT
export XDG_CACHE_HOME="$test_data/cache"
export XDG_CONFIG_HOME="$test_data/config"
export XDG_DATA_HOME="$test_data/data"
mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME"

run_godot() {
    local log="$test_data/godot.log"
    godot --headless --path "$project_root" "$@" > "$log" 2>&1 || {
        local status=$?
        cat "$log"
        return "$status"
    }
    if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:' "$log"; then
        cat "$log"
        return 1
    fi
    if [[ "$1" != "--editor" ]]; then
        cat "$log"
    fi
}

run_godot --editor --import
run_godot --quit-after 120
run_godot --script res://tests/campaign_smoke.gd
