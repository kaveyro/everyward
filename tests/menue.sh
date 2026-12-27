#!/bin/bash
# Menue, Rundflug-Abbruch, Fotomodus und Reisen, beide Teile gleichzeitig
cd "$(dirname "$0")/.."; F=0; P=(); mkdir -p shots
for t in menue reisen; do timeout 110 /c/Godot/Godot_v4.8-stable_win64_console.exe --path . --windowed --position -6000,0 --resolution 1600x900 ${R:+--rendering-method $R} -s tests/menue.gd -- $t > shots/menue_$t.log 2>&1 & P+=($!); done
for p in ${P[@]}; do wait $p || F=1; done; grep -hE "^ok|FEHLER|ERROR|Ordnung" -A1 shots/menue_{menue,reisen}.log | grep -v "^--" ; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
