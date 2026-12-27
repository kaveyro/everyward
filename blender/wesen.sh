#!/bin/bash
# Baut die Netze. Gruppen laufen gleichzeitig: klein baum luft bau tier, mit 2 am Ende die der Mischwelten (wesen2.py)
cd "$(dirname "$0")/.."; B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"
for g in ${@:-klein baum luft bau tier klein2 baum2 luft2 bau2 tier2}; do N=""; [[ $g == *2 ]] && N=2; ("$B" -b --python-exit-code 1 --python blender/wesen${N}.py -- $g 2>&1 | grep -E "^NETZ|Error|line [0-9]+|error" > shots/wesen_$g.log) & done; wait
for g in ${@:-klein baum luft bau tier klein2 baum2 luft2 bau2 tier2}; do cat shots/wesen_$g.log; done
