#!/bin/sh
# Baut karte.zip zum Hochladen nach barese.de/karte. Ziel als Argument, sonst der aktuelle Ordner.
set -e
ziel="$(cd "${1:-.}" && pwd)/karte.zip"
cd "$(dirname "$0")"
tmp="$(mktemp -d)"
mkdir "$tmp/karte"
cp -r index.html theke.html *.js style.css bilder fonts "$tmp/karte/"
rm -f "$ziel"
(cd "$tmp" && zip -qr "$ziel" karte)
rm -r "$tmp"
echo "$ziel"
