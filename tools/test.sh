#!/bin/bash
# Headless playthrough suites, run side by side. Each gets its own save folder.
cd "$(dirname "$0")/.."; G=${GODOT:-/home/user/tools/godot}; S=${@:-move bump drive interiors honest property crime fight escape story}
one(){ D=$(mktemp -d); L=$(mktemp); mkdir -p "$D"; SUITE=$1 XDG_DATA_HOME=$D timeout ${T:-75} "$G" --headless ${FIXED:+--fixed-fps 60} --path . res://tests/play.tscn >"$L" 2>&1 & P=$!; while kill -0 $P 2>/dev/null; do sleep .4; grep -q "Parse Error" "$L" && kill $P; done; wait $P; R=$?; grep -E "FAIL|RESULT|LOG|SCRIPT ERROR|Error:" -A1 "$L" | grep -vE '^--|^$' | awk '!s[$0]++' | head -${N:-24}; [ $R = 124 ] && echo "TIMEOUT [$1]"; E=$(grep -c "^ERROR:" "$L"); [ "$E" -gt 0 ] && { echo "FAIL [$1] the engine complained $E times: $(grep "^ERROR:" "$L" | sort | uniq -c | sort -rn | head -2 | cut -c1-140 | tr "\n" " ")"; }; rm -rf "$L" "$D"; }
i=0; for s in $S; do one $s & i=$((i+1)); [ $((i%4)) = 0 ] && wait; done; wait
