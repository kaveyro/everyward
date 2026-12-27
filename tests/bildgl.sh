#!/bin/bash
cd "$(dirname "$0")/.."; pwsh -NoProfile -File tests/abseits.ps1 ${T:-110} C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --rendering-method gl_compatibility --windowed --position -6000,0 --resolution ${RES:-1920x1080} --disable-vsync -s tests/bild.gd -- "$@" 2>&1 | grep -vE "^$|^Godot|^Vulkan|OpenGL|gdscript_|^   at: push" | cut -c1-300 | awk '!s[$0]++' | head -${Z:-60}
