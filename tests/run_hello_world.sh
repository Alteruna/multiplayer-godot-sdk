#!/usr/bin/env bash
# Runs examples/hello_world as host and client in two headless Godot instances and checks
# that each received the other's hello. Usage: tests/run_hello_world.sh <path to godot>
set -u
GODOT="$1"
PROJECT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$(mktemp -d)"

"$GODOT" --headless --import --path "$PROJECT" > "$OUT/import.txt" 2>&1 || true

timeout 20 "$GODOT" --headless --path "$PROJECT" -- host > "$OUT/host.txt" 2>&1 &
HOST_PID=$!
sleep 6
timeout 10 "$GODOT" --headless --path "$PROJECT" > "$OUT/client.txt" 2>&1
wait $HOST_PID

echo "--- host";   cat "$OUT/host.txt"
echo "--- client"; cat "$OUT/client.txt"

if grep -q "Hello world from client!" "$OUT/host.txt" && grep -q "Hello world from host!" "$OUT/client.txt"; then
    echo "PASS"
    exit 0
fi
echo "FAIL"; echo "--- import"; cat "$OUT/import.txt"
exit 1
