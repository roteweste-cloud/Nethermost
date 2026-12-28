#!/bin/sh
# Alle Tests gleichzeitig, ohne Fenster. Ende 0 = alles gut. Aufruf ohne Angabe: alles. Sonst z. B.: tools/tests.sh regeln "ablauf pad 1 6"
cd "$(dirname "$0")/.."; T=$(mktemp -d)
[ $# -eq 0 ] && set -- regeln gegner vorrat lauf fortschritt uebersetzt update "altstand tests/alt/0.1.1" "spiel pad 301 alt tests/alt/0.1.1 handel,mitten,kaue,weg,beute" "spiel maus 302 alt tests/alt/0.1.1 fund,rast,schluss,truhe,verwerfung,wende,auswahl" "ablauf pad 1 5" "ablauf pad 101 5" "ablauf maus 1 5" "ablauf maus 101 5" "spiel pad 1 1" "spiel pad 50 1 8" "spiel maus 90 1" "spiel maus 20 1 8"
n=0; for t in "$@"; do n=$((n+1)); ( set -- $t; d=$1; shift; timeout 110 sh tools/godot.sh --headless --path . --script res://tests/$d.gd -- "$@" > "$T/$n" 2>&1; grep -q "^TESTS" "$T/$n" || echo "FEHLER  $t lief nicht durch" >> "$T/$n" ) & done; wait
cat "$T"/* | grep -E '^(TESTS|FEHLER|   )|ERROR|at:.*\.gd' | grep -vE 'resources still in use at exit|core.(object.object|io.resource)\.cpp' | head -80; cat "$T"/* | grep -v 'resources still in use at exit' | grep -qE "FEHLER|ERROR"; r=$?; rm -rf "$T"; [ $r -ne 0 ]
