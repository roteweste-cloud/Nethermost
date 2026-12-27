#!/bin/sh
# Verschiebt die juengsten Gemini-Downloads in zeitlicher Reihenfolge ins Projekt: holen.sh <Zielordner unter art_raw/gemini> <name1> <name2> ...
Z="$(dirname "$0")/../../art_raw/gemini/$1"; shift; mkdir -p "$Z"; D="$HOME/Downloads"
n=$(ls "$D"/Gemini_Generated_Image_* 2>/dev/null | wc -l)
[ "$n" -eq $# ] || { echo "Erwartet $# Bilder, gefunden $n. Nichts verschoben."; ls -ltr "$D"/Gemini_Generated_Image_* 2>/dev/null; exit 1; }
ls -tr "$D"/Gemini_Generated_Image_* | while read -r f; do mv "$f" "$Z/$1.${f##*.}"; echo "$1 <- $(basename "$f")"; shift; done
