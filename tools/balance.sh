#!/bin/sh
# Balancemessung auf allen Kernen: balance.sh <Ausgabeordner> <Runs je Vorliebe> [art] [Vorlieben ...]
cd "$(dirname "$0")/.."; O="$1"; N=$2; A=${3:-plan}; [ $# -gt 3 ] && { shift 3; V="$*"; } || V="risse stuetzen staub risse+stuetzen stuetzen+staub risse+staub alle"
# FAKTOR="0.9 0.8" stellt Gegnerleben und Gegnerschaden fuer die Messung um
# ASPEKT=meilerbauer: mit welchem Startdeck, PAKET=5: so viele Runs je Prozess, AB=5000: erste Saat
# FRISCH=1 SEGEN=1 BIS=3: so, wie es jemand ohne Fortschritt erlebt, bis zum dritten Waechter. DRUCK=5: Tiefendruck
# ABSCHLAG=3: der Bot schlaegt am Fuellort schon ab drei Steinen ab (sonst 5, 9 = nie), MUT=9: er meidet Brocken (0 = nimmt jeden)
export OHNE FAKTOR ABSCHLAG ASPEKT FRISCH SEGEN BIS DRUCK MUT STELL; mkdir -p "$O"; rm -f "$O"/lauf_*.json; P=${PAKET:-25}; case "$A" in meister|experte) P=${PAKET:-6};; esac; T=$(((N+P-1)/P)); J=$((N/T)); L=""
for t in $(seq 0 $((T-1))); do for v in $V; do L="$L $v:$t"; done; done
echo $L | tr ' ' '\n' | xargs -P 7 -I{} sh -c 'v=${1%:*}; t=${1#*:}; timeout '${ZEIT:-100}' sh tools/godot.sh --headless --path . --script res://tests/messe.gd -- '$A' $v $(('${AB:-0}'+t*'$J')) '$J' "'$O'/lauf_${v}_$t.json" $FAKTOR 2>&1 | grep -A3 -E "SCRIPT ERROR|HAENGT" | cut -c1-400 | head -4' _ {}
n=$(ls "$O"/lauf_*.json | wc -l); s=$(echo $L | wc -w); [ "$n" -eq "$s" ] || echo "ACHTUNG: nur $n von $s Paketen sind fertig geworden (Zeitlimit), die Messung ist unvollstaendig"
python tools/balance.py "$O"
