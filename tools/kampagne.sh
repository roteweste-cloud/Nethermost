#!/bin/sh
# Simulierte Laufbahnen, eine je Figur und zwei mehr fuer Marthe: kampagne.sh <Ordner> [Abstiege] [Art]. Danach liegen dort die Ausbauten nach 1, 10, 25 und 50 Abstiegen.
# Wie viel sie bringen, misst zum Beispiel: FAKTOR="1 1 <Ordner>/ausbau_glut+meiler_25.dat" SEGEN=1 BIS=3 tools/balance.sh <Ausgabe> 100 plan glut+meiler
cd "$(dirname "$0")/.."; mkdir -p "$1"; rm -f "$1"/ausbau_*.dat
(for v in "risse+stuetzen 1000" "glut+meiler 2000" "mass+festpunkt 3000" "schwarm+lockruf 4000" "stuetzen+staub 5000" "risse+staub 6000"; do set -- "$1" "${2:-50}" "${3:-plan}" $v; timeout ${ZEIT:-240} sh tools/godot.sh --headless --path . --script res://tests/kampagne.gd -- $4 $5 $2 "$1" $3 2>&1 | grep -vE "^Godot|^$" & done; wait) | sort
