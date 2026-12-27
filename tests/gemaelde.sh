#!/bin/bash
# Malt die Bilder der Galerie neu (data/galerie/*.webp aus ansichten.json), nacheinander: mehrere Fenster sprengen leicht den Grafikspeicher
cd "$(dirname "$0")/.."; g() { pwsh -NoProfile -File tests/abseits.ps1 110 C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --windowed --position -6000,0 --resolution ${RES:-1620x1080} --disable-vsync -s tests/gemaelde.gd -- "$@" 2>&1 | grep -E '^"|ERROR|rror:'; }
if [[ $# -gt 0 ]]; then g "$@"; else g male w; g male b; g male t o i; fi
