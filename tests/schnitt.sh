#!/bin/bash
# Schneidet den Trailer aus shots/tr_*.mp4 (tests/trailer.sh) mit shots/trailer.wav (blender/trailermusik.py) und Schrift aus Chrome: bash tests/schnitt.sh [ziel]
cd "$(dirname "$0")/.."; O=${1:-shots/trailer.mp4}; H=${H:-1080}
cat > shots/schrift.py <<'P'
import html
# Beginn, Ende, Art, Zeilen
T = [(0, 3.7, "g d", "This world only exists<br>where you walk."), (4.6, 8.4, "g", "Every direction becomes<br>a different one."), (17.5, 20.7, "g", "Get close,<br>and it wakes up."), (29.35, 32.8, "g", "Painted live,<br>in ten styles."), (33.7, 36.5, "g", "Walk into a painting."), (38.9, 40.8, "g", "Out into its world."),
  (41.4, 44.3, "g", "Fly up. It’s a planet."), (45.3, 48.7, "g", "Dive in. It’s hollow."), (50.2, 58.4, "e", '<b>EVERYWARD</b><i>Free, in your browser. Nothing to install.</i><u>kaveyro.github.io/everyward</u>')]
R = ["East,The Awakening", "Southeast,The Afterglow", "South,The Embers", "Southwest,The Abyss", "West,The Deep", "Northwest,The Dream", "North,The Silence", "Northeast,The Thaw"]
T += [(1.35 + 2 * k, 3.05 + 2 * k, "r", "<b>%s</b><i>%s</i>" % tuple(r.split(","))) for k, r in enumerate(R)]
S = "".join('<div class="%s" style="left:%dpx;top:%dpx"><p>%s</p></div>' % (a, k % 2 * 1920, k // 2 * 1080, z) for k, (_, _, a, z) in enumerate(T))
open("shots/schrift.html", "w", encoding="utf8").write('''<!doctype html><meta charset=utf8><style>@font-face{font-family:F;src:url(../data/fraunces.woff2);font-weight:100 900}*{margin:0}body{width:3840px;font-family:F;color:#fff}div{position:absolute;width:1920px;height:1080px;overflow:hidden}p{position:absolute;text-shadow:0 3px 26px rgba(4,6,16,.75),0 0 70px rgba(4,6,16,.6),0 2px 4px rgba(4,6,16,.6)}
.g p{left:120px;bottom:150px;font-size:86px;line-height:1.12;font-weight:500;letter-spacing:.005em}.d p{color:#23262f;text-shadow:0 0 14px rgba(255,255,255,.95),0 0 46px rgba(255,255,255,.9),0 0 90px rgba(255,255,255,.7)}.r p{right:120px;bottom:150px;text-align:right}.r b{display:block;font-size:34px;font-weight:500;letter-spacing:.22em;margin-right:-.22em;text-transform:uppercase}.r i{font-style:normal;font-size:40px;opacity:.92}
.e p{left:0;right:0;top:120px;text-align:center}.e b{display:block;font-size:176px;font-weight:400;letter-spacing:.17em;margin-right:-.17em}.e i{display:block;font-style:normal;font-size:50px;margin-top:14px}.e u{display:block;text-decoration:none;font-size:62px;font-weight:600;margin-top:26px}</style>''' + S)
open("shots/schrift.txt", "w").write("\n".join("%g %g" % x[:2] for x in T) + "\n")
P
python shots/schrift.py; n=$(grep -c . shots/schrift.txt); W=$(cygpath -m "$PWD")
"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --allow-file-access-from-files --user-data-dir="$(cygpath -m "$(mktemp -d)")" --hide-scrollbars --default-background-color=00000000 --window-size=3840,$(( (n+1)/2*1080 )) --virtual-time-budget=3000 --screenshot="$W/shots/schrift.png" "file:///$W/shots/schrift.html" 2>/dev/null
# Abschnitt: Aufnahme, ab, Dauer im Trailer, Tempo
E=("kreis 0.1 17 1" "sonne 0.8 2 1" "horn 0.3 2 1" "baum 0.6 2 1" "leviathan 1.9 2 1" "schiff 0.4 2 1" "pagode 2.2 2 1" "stile 0.5 4 1" "galerie 0.1 8 2" "planet 2.2 3.5 2" "planet 16 4.5 2" "ende 0 9 1")
I=(); F=""; C=""; k=0
for x in "${E[@]}"; do read a b d v <<< "$x"; I+=(-i shots/tr_$a.mp4); q=$(awk "BEGIN{print $d*$v}")
  F+="[$k:v]$([[ $a == galerie ]] && echo "select=not(eq(n\\,$(cat shots/schwarz.txt))),setpts=N/30/TB,")trim=start=$b:duration=$q,setpts=(PTS-STARTPTS)/$v,fps=60,scale=-2:1080,setsar=1,format=yuv420p[v$k];"
  if [[ $v == 1 ]]; then F+="[$k:a]atrim=start=$b:duration=$q,asetpts=PTS-STARTPTS,aformat=sample_rates=48000:channel_layouts=stereo,apad=whole_dur=$d,afade=t=out:st=$(awk "BEGIN{print $d-0.12}"):d=0.12[a$k];"; else F+="anullsrc=r=48000:cl=stereo,atrim=duration=$d[a$k];"; fi; C+="[v$k][a$k]"; k=$((k+1)); done
I+=(-loop 1 -framerate 60 -t 58.6 -i shots/schrift.png -i shots/trailer.wav); F+="${C}concat=n=$k:v=1:a=1[v][a];[$k:v]format=rgba,split=$n"; for ((j=0;j<n;j++)); do F+="[s$j]"; done; F+=";"; L=v; j=0
while read a b; do a=${a//$'\r'/}; b=${b//$'\r'/}; F+="[s$j]crop=1920:1080:$((j%2*1920)):$((j/2*1080)),trim=start=$a:end=$b,$([[ $a == 0 ]] || echo "fade=t=in:st=$a:d=0.3:alpha=1,")fade=t=out:st=$(awk "BEGIN{print $b-0.3}"):d=0.3:alpha=1[t$j];[$L][t$j]overlay=eof_action=pass:enable='between(t,$a,$b)'[o$j];"; L=o$j; j=$((j+1)); done < shots/schrift.txt
F="${F}[$L]fade=t=out:st=57.4:d=0.6,scale=-2:$H,format=yuv420p[V];[a]volume=${WELT:-0.35}[w];[$((k+1)):a]aresample=48000[m];[w][m]amix=inputs=2:normalize=0:duration=longest,atrim=end=58,alimiter=limit=0.93,loudnorm=I=-14:TP=-1.2:LRA=11[A]"
ffmpeg -y -v error "${I[@]}" -filter_complex "$F" -map "[V]" -map "[A]" -t 58 -c:v libx264 -preset ${PRE:-slow} -crf ${CRF:-18} -maxrate 28M -bufsize 56M -profile:v high -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 256k -ar 48000 -movflags +faststart "$O"; ls -la "$O"
