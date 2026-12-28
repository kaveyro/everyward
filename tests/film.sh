#!/bin/bash
# bash tests/film.sh [ab,bis ...]   Entwurf mit 10 Bildern/s, Abschnitte aus data/rundflug.json laufen gleichzeitig (hoechstens 4), Bilderbogen in shots/bogen.jpg. S=Bilder je Sekunde, Z=Zeilen je Abschnitt, W=Spalten
# bash tests/film.sh fertig         30 Bilder/s mit Ton nach docs/rundflug.mp4
cd "$(dirname "$0")/.."; G="pwsh -NoProfile -File tests/abseits.ps1 3600 C:/Godot/Godot_v4.8-stable_win64_console.exe"
if [[ $1 == fertig ]]; then O=shots/film30.avi; rm -f $O; ${G/ 240 / 3600 } --path . --windowed --position -6000,0 --resolution 1920x1080 --write-movie $O --fixed-fps 30 -- film 2>&1 | grep -E "ERROR|SCRIPT" | head
  ffmpeg -y -v error -i $O -c:v h264_nvenc -preset p7 -cq 22 -b:v 0 -maxrate 50M -bufsize 80M -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart docs/rundflug.mp4; ls -la docs/rundflug.mp4; exit; fi
F=$(C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --path . --quit-after 3 2>&1 | grep -A1 "SCRIPT ERROR"); [[ $F ]] && { echo "$F"; exit 1; }
rm -f shots/teil*.avi shots/teil*.log shots/bogen*.jpg; n=0; I=""
for x in "$@"; do ${G/3600/240} --path . --windowed --position -6000,0 --resolution ${R:-960x540} --write-movie shots/teil$n.avi --fixed-fps 10 -- film ab=${x%,*} bis=${x#*,} $A > shots/teil$n.log 2>&1 & n=$((n+1)); [[ $(jobs -r | wc -l) -ge 4 ]] && wait -n; done; wait
grep -hE "SCRIPT ERROR|SHADER ERROR|Parse Error|at: .*gd:" shots/teil?.log | sort | uniq -c | head -20
for ((k=0;k<n;k++)); do [[ -s shots/teil$k.avi ]] && ffmpeg -y -v error -i shots/teil$k.avi -vf "fps=${S:-1/3},scale=${B:-480}:-1,tile=${W:-4}x${Z:-4}" -frames:v 1 shots/bogen$k.jpg && I+="-i shots/bogen$k.jpg "; done
[[ $n -gt 1 ]] && ffmpeg -y -v error $I -filter_complex vstack=$n shots/bogen.jpg || cp shots/bogen0.jpg shots/bogen.jpg
