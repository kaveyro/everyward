#!/bin/bash
# Bilder und Filme der Vorstellungsseite nach docs/schau: bash web/schau.sh   Vorher tests/schau.gd (Bildpaare), tests/trailer.sh und tests/schnitt.sh laufen lassen.
cd "$(dirname "$0")/.."; Z=docs/schau; mkdir -p $Z; q="ffmpeg -y -v error -threads 4"
for i in 0 1 2 3 4 5 6 7; do for k in roh gemalt; do $q -i shots/schau_b${i}_$k.png -vf scale=1600:-2 -c:v libwebp -quality 74 $Z/$i$k.webp; done; done
$q -i shots/schau_innen_gemalt.png -vf scale=1600:-2 -c:v libwebp -quality 72 $Z/innen.webp; $q -ss 4.5 -i shots/tr_ende.mp4 -frames:v 1 -vf scale=1600:-2 -c:v libwebp -quality 78 $Z/planet.webp
$q -i docs/schools.jpg -vf scale=2000:-2 -c:v libwebp -quality 74 $Z/schulen.webp; $q -i docs/gallery.jpg -c:v libwebp -quality 78 $Z/galerie.webp
$q -ss 26.5 -i shots/trailer.mp4 -frames:v 1 -vf scale=1600:-2 -c:v libwebp -quality 76 $Z/poster.webp; $q -i shots/schau_b7_gemalt.png -vf "scale=1200:-2,crop=1200:630" -q:v 3 $Z/teilen.jpg
for x in pagode:1.2 sonne:1 leviathan:1.5 schiff:0 baum:1 horn:0; do n=${x%:*}; $q -ss ${x#*:} -t 2.9 -i shots/tr_$n.mp4 -an -vf "scale=960:-2,fps=30" -c:v libx264 -preset slow -crf 28 -pix_fmt yuv420p -movflags +faststart $Z/$n.mp4; $q -i $Z/$n.mp4 -frames:v 1 -c:v libwebp -quality 60 $Z/$n.webp; done
# unter 25 MB, damit auch Cloudflare Pages ihn nimmt
if [[ $1 != ohnefilm ]]; then for p in 1 2; do $q -i shots/trailer.mp4 -vf scale=1280:-2 -c:v libx264 -preset medium -b:v 3000k -maxrate 6M -bufsize 9M -pix_fmt yuv420p -pass $p -passlogfile shots/pass $([[ $p == 1 ]] && echo "-an -f null -" || echo "-c:a aac -b:a 128k -movflags +faststart $Z/trailer.mp4"); done; rm -f shots/pass*; fi
ls -la $Z
