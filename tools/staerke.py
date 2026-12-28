"""Wie viel staerker ist man nach 10, 25 und 50 Abstiegen? staerke.py <Ordner aus kampagne.sh> <Runs je Messung> [Adernpaar ...]
Eicht zuerst mit dem Stand nach dem ersten Abstieg (vorher gibt es keinen Staub): Tiefe gegen Gegnerstaerke (Leben x Schaden). Misst dann jeden Ausbau gegen 1.5fach starke Gegner und liest die Staerke an der Eichkurve ab."""
import sys, os, json, subprocess, math, concurrent.futures as cf
O, N = sys.argv[1], int(sys.argv[2]); ADERN = sys.argv[3:] or ["risse+stuetzen", "stuetzen+staub", "risse+staub"]; H = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(O + "/mess", exist_ok=True)
def lauf(a):
    v, stand, st, teil = a; f = f"{O}/mess/{v}_{stand}_{st}_{teil}.json"; q = str(math.sqrt(st))
    if stand == 1 and os.path.exists(f) and len(json.load(open(f, encoding="utf-8"))["runs"]) == N // 2: return lies(f)      # Eichung bleibt gueltig, solange sich nur der Fortschritt aendert (sonst Ordner mess leeren)
    for _ in range(2):
      if os.path.exists(f): os.remove(f)
      subprocess.run(["sh", "tools/godot.sh", "--headless", "--path", ".", "--script", "res://tests/messe.gd", "--", "plan", v, str(20000 + teil * N // 2), str(N // 2), f, q, q, f"{O}/ausbau_{v}_{stand}.dat", "4"], cwd=H, capture_output=True, timeout=110)
      if os.path.exists(f): break
    return lies(f)
def lies(f): return [r["sohle"] - 1 + min(r["etage"], 14) / 15 for r in json.load(open(f, encoding="utf-8"))["runs"]]
EICH = [1.0, 1.25, 1.5, 0.8]; jobs = [(v, 1, e, t) for v in ADERN for e in EICH for t in (0, 1)] + [(v, s, 1.5, t) for v in ADERN for s in (10, 25, 50) for t in (0, 1)]
with cf.ThreadPoolExecutor(7) as p: erg = dict(zip(jobs, p.map(lauf, jobs)))
tiefe = lambda v, s, e: sum(erg[(v, s, e, 0)] + erg[(v, s, e, 1)]) / N
for v in ADERN:
    k = sorted((e, tiefe(v, 1, e)) for e in EICH); z = [f"{v:15} Eichung " + " ".join(f"{e:.2f}:{t:.2f}" for e, t in k)]
    for s in (10, 25, 50):
        t = tiefe(v, s, 1.5); i = next((i for i in range(len(k) - 1) if k[i][1] >= t >= k[i + 1][1]), 0 if t > k[0][1] else len(k) - 2); (a, ta), (b, tb) = k[i], k[i + 1]
        g = math.exp(math.log(a) + (ta - t) / max(ta - tb, .05) * math.log(b / a)); z.append(f"nach {s}: Tiefe {t:.2f} = {100 * (1.5 / g - 1):+.0f} %")
    print("  ".join(z))
