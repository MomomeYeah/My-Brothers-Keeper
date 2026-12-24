#!/bin/bash
# usage: bash scripts/sheet.sh <sheet name> shot,shot,...   Joins test pictures into one (shots/act-one).
cd "$(dirname "$0")/../act-one"; ../tools/godot/Godot_v4.8-stable_win64_console.exe --headless --path . -s tests/sheet.gd -- "$(cygpath -m "$PWD/../shots/act-one")" "$1" "$2" 2>&1 | grep -i "error" | head -1
