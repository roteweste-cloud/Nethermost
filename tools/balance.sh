#!/bin/sh
# Balancemessung auf allen Kernen: balance.sh <Ausgabeordner> <Runs je Vorliebe> [art] [Vorlieben ...]
cd "$(dirname "$0")/.."; O="$1"; N=$2; A=${3:-plan}; [ $# -gt 3 ] && { shift 3; V="$*"; } || V="risse stuetzen staub risse+stuetzen stuetzen+staub risse+staub alle"
# FAKTOR="0.9 0.8" stellt Gegnerleben und Gegnerschaden fuer die Messung um
# ASPEKT=meilerbauer: mit welchem Startdeck, PAKET=5: so viele Runs je Prozess
# ABSCHLAG=3: der Bot schlaegt am Fuellort schon ab drei Steinen ab (sonst 5, 9 = nie)
export FAKTOR ABSCHLAG ASPEKT; mkdir -p "$O"; rm -f "$O"/lauf_*.json; P=${PAKET:-25}; [ "$A" = meister ] && P=${PAKET:-6}; T=$(((N+P-1)/P)); J=$((N/T)); L=""
for v in $V; do for t in $(seq 0 $((T-1))); do L="$L $v:$t"; done; done
echo $L | tr ' ' '\n' | xargs -P 7 -I{} sh -c 'v=${1%:*}; t=${1#*:}; timeout 100 sh tools/godot.sh --headless --path . --script res://tests/messe.gd -- '$A' $v $((t*'$J')) '$J' "'$O'/lauf_${v}_$t.json" $FAKTOR 2>&1 | grep -A3 "SCRIPT ERROR" | head -4' _ {}
n=$(ls "$O"/lauf_*.json | wc -l); s=$(echo $L | wc -w); [ "$n" -eq "$s" ] || echo "ACHTUNG: nur $n von $s Paketen sind fertig geworden (Zeitlimit), die Messung ist unvollstaendig"
python tools/balance.py "$O"
