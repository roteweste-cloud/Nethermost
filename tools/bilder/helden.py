"""Schneidet alle neun Bilder einer Figur im selben Massstab: python tools/bilder/helden.py jost
Stand, Schlag und Abwehr, je drei Stufen. Alle bekommen dieselbe Hoehe ueber dem Boden, sonst waechst oder schrumpft die Figur beim Wechsel der Haltung.
hof = Ausschnitt mit gemaltem Lichthof (links, oben, rechts, unten als Anteil), loch = eingeschlossener Papiergrund, zum Beispiel zwischen Rauch und Koerper"""
import sys
import cv2
import numpy as np
import freistellen as f
D = {"jost": {"stand": "", "stand_2": "_2", "stand_3": ("_3", {"hof": (.02, .5, .2, .8)}), "schlag": "_schlag", "schlag_2": "_schlag_2", "schlag_3": ("_schlag_3", {"hof": (.76, .3, 1, .64)}),
    "abwehr_1b": ("_abwehr", {"loch": True}), "abwehr_2": ("_abwehr_2", {"loch": True}), "abwehr_3": ("_abwehr_3", {"loch": True, "hof": (.84, .05, 1, .3)})}}
HOCH = 1000
def loecher(fg, d, h, b):
    g = cv2.morphologyEx(((d < 5.5) & (fg > 0)).astype(np.uint8), cv2.MORPH_OPEN, np.ones((9, 9), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(g)
    for k in range(1, n):
        if st[k, 4] > h * b * .00035: fg[cv2.dilate((l == k).astype(np.uint8), np.ones((13, 13), np.uint8)) * (d < 9) > 0] = 0
    return fg
def schneide(im, hof=False, loch=False):
    alt = f.maske
    if loch: f.maske = lambda i, h=False: (lambda q: (loecher(q[0], q[1], *i.shape[:2]), q[1]))(alt(i, h))
    try: c, a = f.frei(im, hof)
    finally: f.maske = alt
    return c, a, f.glut(im) * a
def figur(n):
    l = {}
    for datei, q in D[n].items():
        q, o = q if isinstance(q, tuple) else (q, {}); p = f.ROH / f"gemini/{n}/{datei}.jpeg"
        if p.exists(): c, a, g = schneide(f.lies(p), **o); ys, xs = np.where(a > .1); l[n + q] = [c, a, g, ys.min(), ys.max(), xs.min(), xs.max()]
    hoch = max(q[4] - q[3] for q in l.values()) + 24; s = HOCH / hoch
    for name, (c, a, g, y0, y1, x0, x1) in l.items():
        unten = y1 + 12; oben = unten - hoch; x0 = max(x0 - 12, 0); x1 += 12; rand = max(-oben, 0); zu = max(unten - a.shape[0], 0)
        c, a, g = [np.pad(q, ((rand, zu), (0, 0)) + ((0, 0),) * (q.ndim - 2))[oben + rand:unten + rand, x0:x1] for q in (c, a, g)]; gr = (round(c.shape[1] * s), HOCH)
        pm = cv2.resize(np.dstack([c * a[..., None], a * 255]), gr, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3)
        f.schreib(f.Z / f"{name}.png", np.clip(np.dstack([pm[..., :3] / al, pm[..., 3:]]), 0, 255).astype(np.uint8)); f.schreib(f.Z / f"{name}_glut.png", np.clip(cv2.resize(g, (gr[0] // 2, gr[1] // 2), interpolation=cv2.INTER_AREA) * 255, 0, 255).astype(np.uint8))
        fuss = pm[int(HOCH * .93):, :, 3].sum(0); xs = np.where(fuss > 0)[0]; print(name, gr, f"Fuesse von {xs.min() / gr[0]:.3f} bis {xs.max() / gr[0]:.3f}")
if __name__ == "__main__":
    for q in sys.argv[1:]: figur(q)
