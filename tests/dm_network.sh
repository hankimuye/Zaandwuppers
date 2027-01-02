#!/usr/bin/env bash
# Run after importing the project. Set GODOT and DM_PORT to override the defaults.
set -eu
cd "$(dirname "$0")/.."
logs=$(mktemp -d)
port=${DM_PORT:-24689}
engine=("${GODOT:-godot}" --headless --path project --disable-render-loop --single-threaded-scene)
export XDG_DATA_HOME="$logs/profile" GODOT_SILENCE_ROOT_WARNING=1
pids=()
cleanup() {
    for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
    echo "Logs in $logs"
}
trap cleanup EXIT
start_peer() {
    "${engine[@]}" --script ../tests/dm_network.gd -- "$1" "$port" >"$logs/$2" 2>&1 &
    pid=$!
    pids+=("$pid")
}
expect() {
    for ((attempt=0; attempt<450; attempt++)); do
        if grep -q "^$2" "$logs/$1"; then return; fi
        if grep -Eq '^FAIL|^SCRIPT ERROR|^ERROR:' "$logs/$1"; then break; fi
        sleep 0.1
    done
    cat "$logs/$1"
    exit 1
}
start_peer host host
host=$pid
expect host "DEATHMATCH READY"
start_peer guest guest
guest=$pid
expect host DUEL
start_peer overflow full
wait "$pid"
expect guest SCORE
expect guest LAUNCHERS
wait "$guest"
expect host VACANCY
start_peer replacement replacement
wait "$pid"
wait "$host"
port=$((port+1))
"${engine[@]}" -- --dedicated --players 2 --minutes 1 --map westhaven --recharge on --port "$port" >"$logs/server" 2>&1 &
pids+=("$!")
expect server "DEATHMATCH READY"
start_peer standalone first
first=$pid
start_peer standalone second
wait "$pid"
wait "$first"
if grep -E '^FAIL|^SCRIPT ERROR|^ERROR:|^WARNING:' "$logs"/{host,guest,full,replacement,server,first,second}; then exit 1; fi
grep -h '^PASS' "$logs"/{host,guest,full,replacement,first,second}
