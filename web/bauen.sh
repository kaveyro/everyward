#!/bin/bash
# Baut die Browserfassung nach web/seite. bash web/bauen.sh [daten]   daten: auch die Weltdaten neu packen (etwa 50 s)
# Braucht Godots Export-Vorlagen web_nothreads_*.zip in web/vorlagen (offizielles Paket 4.8-stable).
cd "$(dirname "$0")/.."; G=${GODOT:-/c/Godot/Godot_v4.8-stable_win64_console.exe}; Z=web/zwischen/export; mkdir -p web/seite $Z
if [[ $1 == daten || ! -f web/zwischen/daten.bin ]]; then python web/packen.py || exit 1; fi
rm -f web/seite/daten*.bin; split -b 20000000 -d -a 1 --additional-suffix=.bin web/zwischen/daten.bin web/seite/daten      # keine Datei ueber 25 MB, sonst nehmen manche Anbieter die Seite nicht
$G --headless --path . --export-release Web $Z/index.html 2>&1 | grep -E "ERROR|rror:" ; [[ -f $Z/index.pck ]] || exit 1
cp $Z/index.html $Z/index.js web/seite/; cp $Z/index.audio*.js $Z/index*.png web/seite/ 2>/dev/null; cp web/quelle/{start.js,entpacken.js,licenses.txt} data/fraunces.woff2 web/seite/; cp docs/title.jpg web/seite/title.jpg
rm -rf web/seite/showcase; mkdir -p web/seite/showcase; cp web/quelle/showcase/index.html docs/schau/* web/seite/showcase/      # Vorstellungsseite, Bilder aus web/schau.sh
gzip -9 -n -c $Z/index.wasm > web/seite/index.wasm.gz.bin & gzip -9 -n -c $Z/index.pck > web/seite/index.pck.gz.bin; wait
g() { stat -c %s web/seite/$1; }; sed -i "s|<script src=\"start.js\">|<script>window.PAKETE = {wasm: $(g index.wasm.gz.bin), pck: $(g index.pck.gz.bin), daten: [$(cd web/seite; stat -c %s daten?.bin | paste -sd,)], shader: $(g shader.bin)};</script>\n&|" web/seite/index.html
[[ -f web/seite/shader.bin ]] || echo "ACHTUNG: shader.bin fehlt, node web/shader.mjs laufen lassen"; touch web/seite/.nojekyll; ls -la web/seite | awk '{print $5, $9}'; du -sh web/seite
