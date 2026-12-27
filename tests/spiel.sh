#!/bin/bash
# Spieltest in drei Teilen gleichzeitig: Gehen und Richtungen, Fliegen und Kruemmung, Bauwerke
cd "$(dirname "$0")/.."; F=0; P=()
for t in gehen fliegen bauten; do timeout 100 /c/Godot/Godot_v4.8-stable_win64_console.exe --path . --headless -s tests/spiel.gd -- $t > shots/spiel_$t.log 2>&1 & P+=($!); done
for p in ${P[@]}; do wait $p || F=1; done; grep -hE "^ok|FEHLER|SCRIPT ERROR|Ordnung" shots/spiel_{gehen,fliegen,bauten}.log; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
