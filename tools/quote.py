"""Kurzfassung einer oder mehrerer Messungen aus balance.sh: python tools/quote.py <Ordner> [Ordner ...]
Wie oft faellt Waechter 1, 2, 3 (mit Streubreite), und was kostet ein leichter Kampf, ein schwerer, ein Brocken, ein Waechter?"""
import json, sys, math
from pathlib import Path
from collections import defaultdict
HELD = {a: h for h, l in {"marthe": "risse stuetzen staub", "jost": "glut meiler rauch", "hedwig": "mass peilung festpunkt", "pirmin": "schwarm lockruf kaefig"}.items() for a in l.split()}
gesamt = defaultdict(list)
for o in sys.argv[1:]:
    r = defaultdict(list); k = defaultdict(lambda: [0] * 7); s = 0
    for f in sorted(Path(o).glob("lauf_*.json")):
        d = json.loads(f.read_text(encoding="utf-8")); h = HELD.get(d["adern"].split("+")[0], "alle"); r[h] += d["runs"]; s += d["ms"]
        for n, v in d["protokoll"]["gegner"].items():
            q = k[(n.split()[0], v[4])]; q[0] += v[0]; q[1] += v[1]; q[2] += v[2]; q[3] += v[3]; q[5] += v[5]; q[6] += v[6]
    n = sum(map(len, r.values()))
    print(f"== {Path(o).name}   {n} Abstiege, {s / max(n, 1) / 1000:.1f} s je Abstieg")
    for h, l in sorted(r.items()):
        gesamt[h] += l; m = len(l); z = "  ".join(f"W{i} {100 * p:5.1f} +-{196 * math.sqrt(max(p * (1 - p), .01) / m):3.0f}" for i in (1, 2, 3) for p in [sum(x["waechter"] >= i for x in l) / m])
        print(f"  {h:7} {m:4}  {z}   Brocken {sum(x['brocken'] for x in l) / m:.1f}  Relikte {sum(len(x['relikte']) for x in l) / m:.1f}  Deck {sum(x['deck'] for x in l) / m:.0f}")
    for i in "123":
        t = []
        for a in ("leicht", "kampf", "brocken", "waechter"):
            v = k.get((i, a))
            if v and v[0]: t.append(f"{a} {100 * v[1] / v[5]:4.1f}% tot {100 * v[2] / v[0]:4.1f}% {v[3] / v[0]:4.1f}Z" + (f" lang {v[6]}" if v[6] else ""))
        print(f"  Sohle {i}: " + "  |  ".join(t))
