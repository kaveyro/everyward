#!/bin/bash
# Menue, Fotomodus, Reisen, gemalte Welt und Galerie. Nacheinander, denn mehrere Fenster zugleich sprengen den Grafikspeicher
cd "$(dirname "$0")/.."; F=0; mkdir -p shots
for t in menue reisen malen; do pwsh -NoProfile -File tests/abseits.ps1 110 C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --windowed --position -6000,0 --resolution 1600x900 ${R:+--rendering-method $R} -s tests/menue.gd -- $t > shots/menue_$t.log 2>&1 || F=1; done
grep -hE "^ok|FEHLER|ERROR|Ordnung" -A1 shots/menue_{menue,reisen,malen}.log | grep -v "^--" ; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
