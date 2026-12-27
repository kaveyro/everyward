#!/bin/bash
# Legt web/seite als einzelnen Commit auf den Zweig gh-pages. Der alte Stand der Seite wird ersetzt, der Quelltext nicht beruehrt.
set -e; cd "$(dirname "$0")/.."; Z=$(git remote get-url origin); N=$(git config user.name); M=$(git config user.email); T=$(mktemp -d); cp -r web/seite/. "$T"; cd "$T"
git init -q -b gh-pages; git config user.name "$N"; git config user.email "$M"; git config core.autocrlf false; git add -A; git commit -q -m "Everyward browser build"; git push -f "$Z" gh-pages; cd /; rm -rf "$T"
