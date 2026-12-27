#!/bin/sh
# Alle Tests gleichzeitig, ohne Fenster. Ende 0 = alles gut. Aufruf ohne Angabe: alles. Sonst z. B.: tools/tests.sh regeln "ablauf pad 1 6"
cd "$(dirname "$0")/.."; T=$(mktemp -d)
[ $# -eq 0 ] && set -- regeln lauf fortschritt uebersetzt "ablauf pad 1 5" "ablauf pad 101 5" "ablauf maus 1 5" "ablauf maus 101 5" "spiel 1 1" "spiel 50 1" "spiel 90 1"
n=0; for t in "$@"; do n=$((n+1)); ( set -- $t; d=$1; shift; timeout 110 sh tools/godot.sh --headless --path . --script res://tests/$d.gd -- "$@" > "$T/$n" 2>&1; grep -q "^TESTS" "$T/$n" || echo "FEHLER  $t lief nicht durch" >> "$T/$n" ) & done; wait
cat "$T"/* | grep -E '^(TESTS|FEHLER|   )|ERROR|at:.*\.gd' | head -80; grep -qE "FEHLER|ERROR" "$T"/*; r=$?; rm -rf "$T"; [ $r -ne 0 ]
