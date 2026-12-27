#!/bin/bash
# usage: bash scripts/hidden.sh <command> ...   Runs a command where its windows can't be seen or touch your keyboard and mouse.
# The test runners start themselves through this. SHOW=1, or --big in EXTRA, runs it in the open instead.
export HIDDEN=1
if [ -n "${SHOW:-}" ] || [[ "${EXTRA:-}" == *--big* ]]; then exec "$@"; fi
here="$(cd "$(dirname "$0")" && pwd)"
export APPDATA="$(cygpath -w "$here/../tools/test-user")"; mkdir -p "$APPDATA"   # Godot keeps saves here, so the real ones aren't touched
exe="$(cygpath -w "$(command -v "$1")")"; shift
exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$here/hidden.ps1")" "$exe" "$@"
