#!/bin/bash
# Alle Browsertests, je zwei gleichzeitig und unsichtbar: bash tests/browseralle.sh [adresse]
cd "$(dirname "$0")/.."; U="${1:-http://localhost:8426/index.html}?args=melden"; F=0; mkdir -p shots
b() { node tests/browser.mjs "$U$1" --ablauf=tests/$2.mjs --vorab=tests/lauscher.js --grenze=100 "${@:4}" > shots/$3.log 2>&1; }
b "" bedienung b_maus & A=$!; b "" finger b_finger --handy --gross=844x390 & B=$!; wait $A || F=1; wait $B || F=1
b "&ohnemaus" bedienung b_ohnemaus & A=$!; b "" sonder b_sonder & B=$!; wait $A || F=1; wait $B || F=1; b "" karte b_karte --grenze=120 || F=1
b ",moment=2-4" moment b_moment24 --grenze=150 || F=1; b ",moment=7" moment b_moment7 --grenze=150 || F=1      # einzeln, sie messen die Bildrate
for f in maus finger ohnemaus sonder karte moment24 moment7; do echo "== $f: $(grep -c ^ok shots/b_$f.log) ok"; grep -E "bereit|FEHLER|ZEIT|fps" shots/b_$f.log; done; [[ $F == 0 ]] && echo ALLES GUT || echo FEHLGESCHLAGEN; exit $F
