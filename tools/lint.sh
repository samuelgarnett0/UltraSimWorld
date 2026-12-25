#!/bin/bash
# Fast parse check of every script; prints only problems. Re-imports first so new class_names resolve.
cd "$(dirname "$0")/.."; G=${GODOT:-/home/user/tools/godot}
timeout 50 "$G" --headless --path . --import >/dev/null 2>&1
timeout 50 "$G" --headless --path . -s res://tools/lint.gd 2>&1 | grep -E 'Parse Error|Compile Error|reload|BAD|SHADER' | grep -vE 'depended scripts' | head -${1:-30}
