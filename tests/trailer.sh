#!/bin/bash
# Nimmt Einstellungen aus tests/trailer.gd auf, hoechstens drei zugleich: [FPS=60 RES=1920x1080 X="stil=0"] bash tests/trailer.sh kreis pagode ...   -> shots/tr_<name>.mp4, Bogen shots/tr_<name>.jpg
cd "$(dirname "$0")/.."; F=${FPS:-10}
for q in "$@"; do (N=$q$P; pwsh -NoProfile -File tests/abseits.ps1 ${T:-600} C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --windowed --position -6000,0 --resolution ${RES:-960x540} --write-movie shots/tr_$N.avi --fixed-fps $F -s tests/trailer.gd -- nimm=$q $X > shots/tr_$N.log 2>&1
  grep -E "SCRIPT ERROR|rror:" -A2 shots/tr_$N.log | head -6; B=$(awk '/^BILD0/{print $2+0}' shots/tr_$N.log); ffmpeg -y -v error -i shots/tr_$N.avi -vf "trim=start_frame=$B,setpts=PTS-STARTPTS" -af "atrim=start=$(awk "BEGIN{print $B/$F}"),asetpts=PTS-STARTPTS" -c:a aac -b:a 192k -c:v libx264 -preset fast -crf ${CRF:-14} -pix_fmt yuv420p shots/tr_$N.mp4; rm -f shots/tr_$N.avi
  ffmpeg -y -v error -i shots/tr_$N.mp4 -vf "fps=${S:-1},scale=${B2:-480}:-2,tile=${W:-5}x${Z:-1}" -frames:v 1 shots/tr_$N.jpg) & [[ $(jobs -r | wc -l) -ge 3 ]] && wait -n; done; wait
