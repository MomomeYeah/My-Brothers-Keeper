@echo off
cd /d "%~dp0"
if not exist tools\godot\Godot_v4.8-stable_win64.exe goto setup
if not exist prototypes\.godot\imported goto setup
start "" "tools\godot\Godot_v4.8-stable_win64.exe" --path prototypes
exit /b 0
:setup
echo Run setup.cmd first.
pause
exit /b 1
