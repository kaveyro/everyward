#!/bin/bash
# Spieltest in acht Teilen gleichzeitig: Gehen und Richtungen, Fliegen und Kruemmung, Bauwerke, grosse Momente, Schiffsreise
cd "$(dirname "$0")/.."; F=0; P=()
for t in gehen fliegen bauten momente1 momente2 momente3 schiff1 schiff2; do timeout 100 /c/Godot/Godot_v4.8-stable_win64_console.exe --path . --headless -s tests/spiel.gd -- $t > shots/spiel_$t.log 2>&1 & P+=($!); done
for p in ${P[@]}; do wait $p || F=1; done; grep -hE "^ok|FEHLER|SCRIPT ERROR|Ordnung" shots/spiel_{gehen,fliegen,bauten,momente1,momente2,momente3,schiff1,schiff2}.log; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
