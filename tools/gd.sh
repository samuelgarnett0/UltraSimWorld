#!/bin/bash
# Runs Godot with a software Vulkan driver for headless screenshots.
export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}
G=${GODOT:-/home/user/tools/godot}
exec xvfb-run -a -s "-screen 0 2400x2200x24" "$G" --path "$(dirname "$0")/.." --audio-driver Dummy ${FPS:+--fixed-fps $FPS} "$@"
