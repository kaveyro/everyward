#!/bin/bash
# Vergleich beider Renderer: links Vulkan, rechts der Browser-Renderer. bash tests/web.sh [nur]   nur: rechts allein neu rechnen
cd "$(dirname "$0")/.."; G="pwsh -NoProfile -File tests/abseits.ps1 90 C:/Godot/Godot_v4.8-stable_win64_console.exe"
A=(n:0,0,12,-190,0,6 no:4,100,14,-510,40,2 o:1,480,16,-690,55,5 so:5,1000,5,-520,100,10 s:2,1235,24,-310,190,4 sw:6,1070,20,150,225,4 w:3,740,26,440,262,3 nw:7,310,20,320,312,6)
v() { $G --path . $3 --windowed --position -6000,0 --resolution 960x540 --disable-vsync -s tests/bild.gd -- "${@:4}" > shots/web_$1.log 2>&1; }
if [[ $1 != nur ]]; then v v "" "--rendering-method forward_plus" "${A[@]/#/v_}" & fi
v g "" "--rendering-method gl_compatibility" "${A[@]/#/g_}" & wait; grep -hE "ERROR|Bild ms" shots/web_g.log | cut -c1-200 | head -${Z:-12}
I=(); L=""; F=""; n=0; for x in n no o so s sw w nw; do for r in v g; do I+=(-i shots/${r}_$x.jpg); F+="[$n]scale=640:360[a$n];"; L+="$((n%4*640))_$((n/4*360))|"; n=$((n+1)); done; done
V=""; for ((i=0;i<n;i++)); do V+="[a$i]"; done; ffmpeg -y -v error "${I[@]}" -filter_complex "$F${V}xstack=inputs=$n:layout=${L%|}" shots/web.jpg
