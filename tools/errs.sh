#!/bin/bash
# Only the files whose own text is wrong, leaving out everything that merely depends on them.
cd "$(dirname "$0")/.."; G=${GODOT:-/home/user/tools/godot}
"$G" --headless --path . --import >/dev/null 2>&1; timeout 90 "$G" --headless --path . -s res://tools/lint.gd 2>&1 | grep -A1 -E 'Parse Error|Compile Error' | paste - - - 2>/dev/null | grep -vE 'depended scripts|Could not resolve external|Could not parse global|Could not resolve class|resolve script|GDScript::reload (res:[^)]*:0)' | sed -E 's/ +/ /g' | sort -u | head -${1:-25}
