#!/bin/bash
# bash blender/gelaende.sh          rechnet fehlende Wahrheiten gleichzeitig
# bash blender/gelaende.sh sued     rechnet nur diese neu, der Rest kommt aus blender/tmp_*.npz
cd "$(dirname "$0")/.."; B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"
for t in nord ost sued west nordost suedost suedwest nordwest; do
  if [[ " $* " == *" $t "* || ! -f blender/tmp_$t.npz ]]; then "$B" -b --factory-startup --python blender/gelaende.py -- $t 2>&1 | grep -E "Error|line" & fi
done; wait
"$B" -b --factory-startup --python blender/gelaende.py -- fertig 2>&1 | grep -E "Hoehen|Error|line"
