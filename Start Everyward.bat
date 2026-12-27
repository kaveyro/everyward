@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "C:\Godot\Godot_v4.8-stable_win64.exe" (echo Godot 4.8 is missing in C:\Godot & pause & exit /b 1)
if not exist ".godot\imported" (echo First start, preparing files ... & "C:\Godot\Godot_v4.8-stable_win64_console.exe" --headless --path . --import >nul 2>&1)
start "" "C:\Godot\Godot_v4.8-stable_win64.exe" --path .
