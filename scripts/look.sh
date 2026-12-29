#!/bin/bash
# usage: look.sh <sheet name> part:shot,shot ...   Pictures of the new look. A load check comes first so slips fail in seconds.
[ -n "${HIDDEN:-}" ] || exec bash "$(dirname "$0")/hidden.sh" bash "$0" "$@"
cd "$(dirname "$0")/../act-one"; S="$(cygpath -m "$PWD/../shots/act-one")"; G=../tools/godot/Godot_v4.8-stable_win64_console.exe; out=$1; shift; mkdir -p "$S/new"
E='SCRIPT ERROR|SHADER ERROR|Parse Error'
timeout 30 $G --headless --path . -- --bot=game --part=0 --look=new --shots="$S/new" > "$S/new/load.log" 2>&1
if grep -qE "$E" "$S/new/load.log"; then grep -A2 -E "$E" "$S/new/load.log" | head -14; exit 1; fi
for a in "$@"; do timeout 90 $G --audio-driver Dummy --max-fps 30 --windowed --path . -- --bot=game --part=${a%%:*} --speed=${SPEED:-1} --look=new --shots="$S/new" > "$S/new/${a%%:*}.log" 2>&1; sleep 5; done
names=""; for a in "$@"; do p=${a%%:*}; grep -hE -A2 "$E|FAIL" "$S/new/$p.log" | head -8; grep -hE "BOT|bench" "$S/new/$p.log"; for k in $(echo ${a##*:} | tr , ' '); do cp "$S/new/game_$k.png" "$S/game_n_$k.png" && names="$names,n_$k"; done; done
bash ../scripts/sheet.sh $out ${names#,}
