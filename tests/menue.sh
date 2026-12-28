#!/bin/bash
# Menue, Fotomodus, Reisen, gemalte Welt, Galerie und lebende Gemaelde. Gleichzeitig, wenn mindestens 10 GB Grafikspeicher frei sind, sonst nacheinander
cd "$(dirname "$0")/.."; F=0; P=(); mkdir -p shots; T=${TEILE:-menue reisen malen durch}; FREI=$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits 2>/dev/null | head -1 | tr -d '\r'); L=()
eins() { pwsh -NoProfile -File tests/abseits.ps1 150 C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --windowed --position -6000,0 --resolution 1600x900 ${R:+--rendering-method $R} -s tests/menue.gd -- $1 > shots/menue_$1.log 2>&1; }
for t in $T; do L+=(shots/menue_$t.log); if (( ${FREI:-0} > 10000 )); then eins $t & P+=($!); else eins $t || F=1; fi; done
for p in ${P[@]}; do wait $p || F=1; done
grep -q "SCRIPT ERROR" ${L[@]} && F=1; grep -hE "^ok|FEHLER|ERROR|Ordnung" -A1 ${L[@]} | grep -v "^--" ; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
