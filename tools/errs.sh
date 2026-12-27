#!/bin/bash
# Only the files whose own text is wrong, leaving out everything that merely depends on them.
cd "$(dirname "$0")/.."; G=${GODOT:-/home/user/tools/godot}
timeout 60 "$G" --headless --path . -s res://tools/lint.gd 2>&1 | grep -A1 -E 'Parse Error|Compile Error' | paste - - - 2>/dev/null | grep -vE 'depended scripts|Could not resolve external|Could not parse global|Could not resolve class|have a set type|resolve script' | sed -E 's/ +/ /g' | sort -u | head -${1:-25}
