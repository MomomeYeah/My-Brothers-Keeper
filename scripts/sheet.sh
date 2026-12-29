#!/bin/bash
# usage: bash scripts/sheet.sh <sheet name> shot,shot,...   Joins test pictures into one (shots/game).
cd "$(dirname "$0")/../game"; ../tools/godot/Godot_v4.8-stable_win64_console.exe --headless --path . -s tests/sheet.gd -- "$(cygpath -m "$PWD/../shots/game")" "$1" "$2" 2>&1 | grep -i "error" | head -1
