#!/bin/bash
# tools/shot.sh <scene> <resolution> [timeout]  - stops as soon as a script error or shader error appears
cd "$(dirname "$0")/.."; L=$(mktemp)
timeout ${3:-55} tools/gd.sh "$1" --resolution "$2" >"$L" 2>&1 & P=$!
while kill -0 $P 2>/dev/null; do sleep 0.5; if grep -qE 'SCRIPT ERROR|SHADER ERROR' "$L"; then sleep 1; kill $P; break; fi; done
wait $P; grep -E 'ERROR|WARN|at:|\[[0-9]\]|LOG' "$L" | grep -vE 'RID|leaked|ObjectDB|resources still' | head -${N:-14}; rm "$L"
