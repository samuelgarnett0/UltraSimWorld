#!/bin/bash
# tools/errs.sh suite [seconds]: runs a suite and counts every kind of error it prints
cd "$(dirname "$0")/.."; D=$(mktemp -d); L=$(mktemp); SUITE=$1 XDG_DATA_HOME=$D timeout ${2:-90} ${GODOT:-/home/user/tools/godot} --headless --fixed-fps ${FPS:-60} --path . res://tests/play.tscn >"$L" 2>&1; grep -E "ERROR|WARNING" "$L" | cut -c1-170 | sort | uniq -c | sort -rn | head -12; grep -m1 -A9 "ERROR" "$L" | cut -c1-160; rm -rf "$D" "$L"
