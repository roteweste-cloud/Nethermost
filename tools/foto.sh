#!/bin/sh
# tools/foto.sh <Zielordner> <Breite>x<Hoehe> gegner=... schritte=...   (Angaben siehe tests/foto.gd)
cd "$(dirname "$0")/.."; Z=$(cygpath -m "$1"); G=$2; shift 2; mkdir -p "$Z"
timeout 25 sh tools/godot.sh --path . --windowed --resolution $G --position 60,60 --disable-vsync --max-fps 60 --script res://tests/foto.gd -- "$Z" "$@" 2>&1 | grep -E "ERROR|FPS|at:|WARN" | head -30
