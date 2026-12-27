#!/bin/sh
# Balancemessung auf allen Kernen: balance.sh <Ausgabeordner> <Runs je Vorliebe> [art] [Vorlieben ...]
cd "$(dirname "$0")/.."; O="$1"; N=$2; A=${3:-plan}; [ $# -gt 3 ] && { shift 3; V="$*"; } || V="risse stuetzen staub risse+stuetzen stuetzen+staub risse+staub alle"
# FAKTOR="0.9 0.8" stellt Gegnerleben und Gegnerschaden fuer die Messung um
export FAKTOR; mkdir -p "$O"; rm -f "$O"/lauf_*.json; T=$(((N+49)/50)); J=$((N/T)); L=""
for v in $V; do for t in $(seq 0 $((T-1))); do L="$L $v:$t"; done; done
echo $L | tr ' ' '\n' | xargs -P 7 -I{} sh -c 'v=${1%:*}; t=${1#*:}; timeout 100 sh tools/godot.sh --headless --path . --script res://tests/messe.gd -- '$A' $v $((t*'$J')) '$J' "'$O'/lauf_${v}_$t.json" $FAKTOR 2>&1 | grep -A3 "SCRIPT ERROR" | head -4' _ {}
python tools/balance.py "$O"
