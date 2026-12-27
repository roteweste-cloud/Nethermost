#!/bin/sh
# Sechs simulierte Laufbahnen gleichzeitig: kampagne.sh <Ordner> [Abstiege]. Danach liegen dort die Ausbauten nach 10, 25 und 50 Abstiegen.
cd "$(dirname "$0")/.."; mkdir -p "$1"; rm -f "$1"/ausbau_*.dat
(for v in "risse+stuetzen 1000" "stuetzen+staub 2000" "risse+staub 3000" "risse+stuetzen 4000" "stuetzen+staub 5000" "risse+staub 6000"; do set -- "$1" "${2:-50}" $v; timeout 110 sh tools/godot.sh --headless --path . --script res://tests/kampagne.gd -- $3 $4 $2 "$1" 2>&1 | grep -vE "^Godot|^$" & done; wait) | sort
