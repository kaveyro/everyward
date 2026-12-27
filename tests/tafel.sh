#!/bin/bash
# Uebersicht aus shots/*.jpg: bash tests/tafel.sh a b c d ... (je zwei nebeneinander)
cd "$(dirname "$0")/../shots"; I=(); F=""; n=0; for x in "$@"; do I+=(-i $x.jpg); F+="[$n]scale=960:540[v$n];"; n=$((n+1)); done
L=""; V=""; for ((i=0;i<n;i++)); do V+="[v$i]"; L+="$((i%2*960))_$((i/2*540))|"; done; ffmpeg -y -v error "${I[@]}" -filter_complex "$F${V}xstack=inputs=$n:layout=${L%|}:fill=black" ueb.jpg
