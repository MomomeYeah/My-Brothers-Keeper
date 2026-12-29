#!/bin/bash
# usage: bash scripts/test.sh name:part ...   (see docs/testing.md)   Sections run one after another, with a rest between, so as not to strain the computer. Don't run two of these at once. Any script error fails the section.
[ -n "${HIDDEN:-}" ] || exec bash "$(dirname "$0")/hidden.sh" bash "$0" "$@"
cd "$(dirname "$0")/../act-one"; S="$(cygpath -m "$PWD/../shots/act-one")"; mkdir -p "$S"
[ -n "${SHOW:-}" ] || [[ "${EXTRA:-}" == *--big* ]] || CAP="--max-fps 30"
G=../tools/godot/Godot_v4.8-stable_win64_console.exe
timeout 60 $G --headless --path . --import >/dev/null 2>&1
# silent, so that testing never disturbs anyone. SOUND=1 lets it be heard, for work on the sounds themselves.
Q="--audio-driver Dummy"; [ -n "${SOUND:-}" ] && { Q=""; EXTRA="${EXTRA:-} --sound"; }
# quick load check first, so a typo fails in seconds
bad=0; for m in $(printf '%s\n' "${@%%:*}" | sort -u); do timeout 40 $G --headless --path . -- --bot=$([ $m = ascent ] && echo ascent || echo game) --part=0 --shots="$S" > "$S/load_$m.log" 2>&1; sleep 3; done
for m in $(printf '%s\n' "${@%%:*}" | sort -u); do if grep -qE 'SCRIPT ERROR|SHADER ERROR|Parse Error' "$S/load_$m.log"; then bad=1; echo "LOAD FAILED $m"; grep -A3 -E 'SCRIPT ERROR|SHADER ERROR|Parse Error' "$S/load_$m.log" | head -12; fi; done
[ $bad = 1 ] && exit 1
for t in "$@"; do timeout ${LIMIT:-110} $G $Q ${CAP:-} ${NOWINDOW:+--headless} --windowed --path . -- ${EXTRA:-} --speed=${SPEED:-1} --bot=${t%%:*} --part=${t##*:} --shots="$S" > "$S/${t/:/_}.log" 2>&1; sleep ${REST:-5}
L="$S/${t/:/_}.log"; r=FAILED; grep -q 'BOT.*PASS' "$L" && ! grep -qE 'SCRIPT ERROR|SHADER ERROR' "$L" && r=passed
echo "== $t $r, $(grep -c '^  ok' "$L") checks, min fps $(grep -oE '\([0-9]+ fps' "$L" | tr -dc '0-9\n' | sort -n | head -1)"; grep -A4 -E 'FAIL|SCRIPT ERROR|SHADER ERROR' "$L" | head -14; done
