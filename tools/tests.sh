#!/bin/sh
# Alle Regeltests gleichzeitig, ohne Fenster. Ende 0 = alles gut
cd "$(dirname "$0")/.."; T=$(mktemp -d)
for t in ${*:-regeln lauf}; do timeout 300 sh tools/godot.sh --headless --path . --script res://tests/$t.gd > "$T/$t" 2>&1 & done; wait
for t in ${*:-regeln lauf}; do grep -q "^TESTS" "$T/$t" || echo "FEHLER  $t lief nicht durch" >> "$T/$t"; done
cat "$T"/* | grep -E '^(TESTS|FEHLER|   )|ERROR|at:.*\.gd' | head -80; grep -qE "FEHLER|ERROR" "$T"/*; r=$?; rm -rf "$T"; [ $r -ne 0 ]
