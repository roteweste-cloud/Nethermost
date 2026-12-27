#!/bin/sh
# tools/schau.sh <Zielordner> <Breite>x<Hoehe> geraet=pad bilder="titel;kaue;..."   (Angaben siehe tests/schau.gd)
cd "$(dirname "$0")/.."; Z=$(cygpath -m "$1"); G=$2; shift 2; mkdir -p "$Z"
timeout 100 sh tools/godot.sh --path . --windowed --resolution $G --position 60,60 --disable-vsync --max-fps 60 --script res://tests/schau.gd -- "$Z" "$@" 2>&1 | grep -E "ERROR|at:|WARN|Bild fehlt" | sort | uniq -c | sort -rn | head -30
