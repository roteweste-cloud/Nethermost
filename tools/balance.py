"""Fasst die Messungen aus balance.sh zusammen: python tools/balance.py <Ordner>"""
import json, sys
from pathlib import Path
from collections import Counter, defaultdict
g = defaultdict(list); geg = defaultdict(lambda: [0, 0, 0, 0, ""]); karten = defaultdict(lambda: [0, 0, 0.0]); alle = []
for f in Path(sys.argv[1]).glob("lauf_*.json"):
    d = json.loads(f.read_text(encoding="utf-8")); g[d["adern"]] += d["runs"]
    if d["adern"] != "alle":
        for n, v in d["protokoll"]["gegner"].items():
            for i in range(4): geg[n][i] += v[i]
            geg[n][4] = v[4]
tiefe = lambda r: r["sohle"] - 1 + min(r["etage"], 14) / 15
print(f"{'Vorliebe':16} {'Runs':>5} {'S1 %':>6} {'S2 %':>6} {'S3 %':>6} {'S4 %':>6} {'Tiefe':>6} {'Deck':>5}")
for v, l in sorted(g.items(), key=lambda x: -sum(map(tiefe, x[1])) / len(x[1])):
    n = len(l); q = [100 * sum(r["sohle"] > s for r in l) / n for s in (1, 2, 3, 4)]
    print(f"{v:16} {n:5} {q[0]:6.1f} {q[1]:6.1f} {q[2]:6.1f} {q[3]:6.1f} {sum(map(tiefe, l)) / n:6.2f} {sum(r['deck'] for r in l) / n:5.1f}", end="   ")
    s = defaultdict(list); [s[r["schluss"]].append(tiefe(r)) for r in l if r["schluss"]]; print("  ".join(f"{k} {sum(x) / len(x):.2f}" for k, x in sorted(s.items())))
print("Traenke je Abstieg: %.1f" % (sum(r.get("traenke", 0) for l in g.values() for r in l) / max(sum(map(len, g.values())), 1)))
print("\nGegner (nur gezielte Decks): Kaempfe, Lebensverlust, Tode %, Zuege")
for n, v in sorted(geg.items(), key=lambda x: (x[0][0], x[1][4], -x[1][2] / x[1][0])):
    if v[0] >= 12 and n[0] in "1234": print(f"  {n:44} {v[4]:9} {v[0]:5} {v[1] / v[0]:6.1f} {100 * v[2] / v[0]:6.1f} {v[3] / v[0]:5.1f}")
print("\nKarten: Tiefe der gezielten Decks mit der Karte minus ohne (gleiche Vorliebe, ab Etage 6)")
wirkung = {}
for v, l in g.items():
    if v == "alle": continue
    l = [r for r in l if r["sohle"] > 1 or r["etage"] >= 6]
    for k in {k for r in l for k in r["karten"]}:
        m = [tiefe(r) for r in l if k in r["karten"]]; o = [tiefe(r) for r in l if k not in r["karten"]]
        if len(m) > 15 and len(o) > 15: wirkung.setdefault(k, []).append((sum(m) / len(m) - sum(o) / len(o), len(m)))
z = sorted(((sum(a * b for a, b in x) / sum(b for _, b in x), sum(b for _, b in x), k) for k, x in wirkung.items()), reverse=True); print("  " + ", ".join(f"{k} {a:+.2f} ({n})" for a, n, k in z))
r = defaultdict(list); s = [x for l in g.values() for x in l if x["sohle"] > 1 or x["etage"] >= 6]
for x in s:
    for k in x["relikte"]: r[k].append(tiefe(x))
print("\nRelikte (Tiefe im Schnitt): " + ", ".join(f"{k} {sum(x) / len(x):.2f}" for k, x in sorted(r.items(), key=lambda y: -sum(y[1]) / len(y[1]))))
