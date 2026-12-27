#!/bin/bash
# Sucht einzelne schwarze Pixel (ungueltige Farbwerte): Punkte, die viel dunkler sind als ihre Umgebung.
cd "$(dirname "$0")/../shots"; for x in "$@"; do n=$(ffmpeg -v error -i $x.jpg -filter_complex "format=gray,split[a][b];[b]median=radius=3[c];[c][a]blend=all_expr='if(gt(A,70)*lt(B,12),255,0)'" -f rawvideo -pix_fmt gray - | tr -d '\000' | wc -c); echo "$x: $n verdaechtige Pixel"; done
