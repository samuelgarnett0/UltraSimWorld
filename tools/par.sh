#!/bin/bash
# what's wrong with these scripts: first few parse errors in each
cd "$(dirname "$0")/.."; for f in "$@"; do timeout 40 tools/gd.sh --headless --check-only -s $f 2>&1 | grep -A1 "Parse Error" | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: Parse Error: //; s/at: GDScript::reload//' | grep -v "because of a parser\|Could not resolve\|Failed to" | head -${N:-12} & done; wait
