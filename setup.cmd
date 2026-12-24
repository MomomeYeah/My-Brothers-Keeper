@echo off
rem Downloads Godot 4.8 into tools\godot and prepares the project. Safe to run again.
setlocal
cd /d "%~dp0"
set "NAME=Godot_v4.8-stable_win64.exe.zip"
set "URL=https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip"
set "HASH=a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001"
set "GODOT=tools\godot\Godot_v4.8-stable_win64_console.exe"
if exist "%GODOT%" goto prepare
if not exist tools\godot mkdir tools\godot
echo Downloading Godot 4.8 (67 MB)...
"%SystemRoot%\System32\curl.exe" -L --fail -o "tools\%NAME%" "%URL%"
if errorlevel 1 goto nodownload
"%SystemRoot%\System32\certutil.exe" -hashfile "tools\%NAME%" SHA256 | "%SystemRoot%\System32\findstr.exe" /i "%HASH%" >nul
if errorlevel 1 goto badfile
"%SystemRoot%\System32\tar.exe" -xf "tools\%NAME%" -C tools\godot
if errorlevel 1 goto badfile
del "tools\%NAME%"
rem This empty file makes Godot keep its editor settings in tools\godot
type nul > tools\godot\_sc_
:prepare
echo Preparing the game. The first time takes a few minutes...
"%GODOT%" --headless --path act-one --import >tools\import.log 2>&1
if not exist act-one\.godot\imported goto noimport
"%GODOT%" --headless --path prototypes --import >>tools\import.log 2>&1
echo Ready. Run play.cmd to start the game.
if not "%~1"=="nopause" pause
exit /b 0
:nodownload
echo The download failed. Check the internet connection and run this again.
goto stop
:badfile
echo The downloaded file is not what was expected, so it was not used. Run this again to retry.
del "tools\%NAME%" 2>nul
goto stop
:noimport
echo Godot could not prepare the project. The details are in tools\import.log
:stop
if not "%~1"=="nopause" pause
exit /b 1
