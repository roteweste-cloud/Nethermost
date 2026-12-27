#!/bin/sh
# Misst Ausbau-Dateien (tests/teile.gd) gegeneinander: teile.sh <Ordner> <Runs> <Vorliebe> <Leben> <Schaden> <Datei> [Datei ...]. Zeigt Tiefe und Siegquoten bis Sohle 4.
cd "$(dirname "$0")/.."; O=$1; N=$2; V=$3; L=$4; D=$5; shift 5; mkdir -p "$O/aus"; rm -f "$O"/aus/*.json
for t in "$@"; do [ -f "$O/$t.dat" ] || { echo "fehlt: $t.dat"; exit 1; }; done
for t in "$@"; do for h in 0 1; do echo "$t:$h"; done; done | xargs -P 7 -I{} sh -c 't=${1%:*}; h=${1#*:}; timeout 100 sh tools/godot.sh --headless --path . --script res://tests/messe.gd -- plan '$V' $((9000+h*'$N'/2)) '$((N/2))' "'$O'/aus/$t.$h.json" '$L' '$D' "'$O'/$t.dat" 4 2>&1 | grep -A3 "SCRIPT ERROR" | head -4' _ {}
python - "$O" <<'P'
import json,sys,glob,os,collections
g=collections.defaultdict(list)
for f in glob.glob(sys.argv[1]+'/aus/*.json'): g[os.path.basename(f).rsplit('.',2)[0]]+=json.load(open(f,encoding='utf-8'))['runs']
for k,l in sorted(g.items(),key=lambda x:sum(r['sohle']-1+min(r['etage'],14)/15 for r in x[1])/len(x[1])):
    n=len(l); print(f"{k:16} {n:4} Tiefe {sum(r['sohle']-1+min(r['etage'],14)/15 for r in l)/n:.2f}  S1-3 "+" ".join(f"{100*sum(r['sohle']>s for r in l)/n:3.0f}" for s in (1,2,3)))
P
