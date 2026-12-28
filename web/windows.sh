#!/bin/bash
# Baut Everyward.exe (ohne Installation, alles in einer Datei) und packt sie: bash web/windows.sh -> web/zwischen/Everyward-windows.zip
# Braucht windows_release_x86_64.exe aus Godots Export-Vorlagen in web/vorlagen (offizielles Paket 4.8-stable).
cd "$(dirname "$0")/.."; Z=web/zwischen/windows; mkdir -p $Z; rm -f $Z/* web/zwischen/Everyward-windows.zip
${GODOT:-/c/Godot/Godot_v4.8-stable_win64_console.exe} --headless --path . --export-release Windows $Z/Everyward.exe 2>&1 | grep -iE "error|warn"; [[ -f $Z/Everyward.exe ]] || exit 1
cp web/quelle/licenses.txt $Z/; (cd $Z && 7z a -tzip -mx=5 ../Everyward-windows.zip . > /dev/null 2>&1) || powershell -NoProfile -Command "Compress-Archive -Path '$Z/*' -DestinationPath web/zwischen/Everyward-windows.zip"; ls -la $Z web/zwischen/Everyward-windows.zip
