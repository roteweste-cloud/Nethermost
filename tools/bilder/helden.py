"""Schneidet alle neun Bilder einer Figur im selben Massstab: python tools/bilder/helden.py jost
Stand, Schlag und Abwehr, je drei Stufen. Alle bekommen dieselbe Hoehe ueber dem Boden, sonst waechst oder schrumpft die Figur beim Wechsel der Haltung.
hof = Ausschnitt mit gemaltem Lichthof (links, oben, rechts, unten als Anteil), loch = eingeschlossener Papiergrund, zum Beispiel zwischen Rauch und Koerper, blau = Hedwigs hellblaue Risse leuchten statt oranger Glut"""
import sys
import cv2
import numpy as np
import freistellen as f
D = {"jost": {"stand": "", "stand_2": "_2", "stand_3": ("_3", {"hof": (.02, .5, .2, .8)}), "schlag": "_schlag", "schlag_2": "_schlag_2", "schlag_3": ("_schlag_3", {"hof": (.76, .3, 1, .64)}),
    "abwehr_1b": ("_abwehr", {"loch": True}), "abwehr_2": ("_abwehr_2", {"loch": True}), "abwehr_3": ("_abwehr_3", {"loch": True, "hof": (.84, .05, 1, .3)})},
    "hedwig": {d: (q, {"loch": True, "blau": True}) for d, q in [("stand", ""), ("stand_2", "_2"), ("stand_3", "_3"), ("schlag", "_schlag"), ("schlag_2", "_schlag_2"), ("schlag_3", "_schlag_3"), ("abwehr", "_abwehr"), ("abwehr_2", "_abwehr_2"), ("abwehr_3", "_abwehr_3")]}}
HOCH = 1000
def loecher(fg, d, h, b):
    g = cv2.morphologyEx(((d < 5.5) & (fg > 0)).astype(np.uint8), cv2.MORPH_OPEN, np.ones((9, 9), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(g)
    for k in range(1, n):
        if st[k, 4] > h * b * .00035: fg[cv2.dilate((l == k).astype(np.uint8), np.ones((13, 13), np.uint8)) * (d < 9) > 0] = 0
    return fg
def blau(im):
    """Risse, Auge und Einglas: helles Tuerkisblau mit sattem Kern. Der Mantel ist dunkler und violetter, das Papier hat keine Farbe"""
    hsv = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255
    g = ((t > 84) & (t < 106) & (s > .22) & (v > .78)).astype(np.float32); return np.clip(cv2.GaussianBlur(g, (0, 0), 1.6) * .9 + cv2.GaussianBlur(g, (0, 0), 9) * 1.1, 0, 1)
def saum(c, a):
    """Der gemalte Leuchtrand am Lot verliert beim Freistellen seine Farbe und saehe aus wie ein Aufkleber: blasse Kante wieder hellblau, dazu leuchtet sie"""
    hsv = cv2.cvtColor(np.clip(c, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255
    nah = cv2.dilate((a < .3).astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25))) > 0; m = (nah & (a > .05) & (v > .66) & ((s < .1) | ((t > 78) & (t < 112) & (s < .6)))).astype(np.uint8)
    n, l, st, _ = cv2.connectedComponentsWithStats(m, connectivity=8); gut = st[:, 4] > 900; gut[0] = False; m = cv2.GaussianBlur(gut[l].astype(np.float32), (0, 0), 1.2)[..., None]
    return c * (1 - m) + np.clip(c * np.array([1.0, .82, .42], np.float32), 0, 255) * m, m[..., 0]
def schneide(im, hof=False, loch=False, blau_=False):
    alt = f.maske
    if loch: f.maske = lambda i, h=False: (lambda q: (loecher(q[0], q[1], *i.shape[:2]), q[1]))(alt(i, h))
    try: c, a = f.frei(im, hof)
    finally: f.maske = alt
    if not blau_: return c, a, f.glut(im) * a
    c, m = saum(c, a); return c, a, np.maximum(blau(im), m * .8) * a
def figur(n):
    l = {}
    for datei, q in D[n].items():
        q, o = q if isinstance(q, tuple) else (q, {}); p = f.ROH / f"gemini/{n}/{datei}.jpeg"
        if p.exists(): c, a, g = schneide(f.lies(p), **{{"blau": "blau_"}.get(k, k): v for k, v in o.items()}); ys, xs = np.where(a > .1); l[n + q] = [c, a, g, ys.min(), ys.max(), xs.min(), xs.max()]
    hoch = max(q[4] - q[3] for q in l.values()) + 24; s = HOCH / hoch
    for name, (c, a, g, y0, y1, x0, x1) in l.items():
        unten = y1 + 12; oben = unten - hoch; x0 = max(x0 - 12, 0); x1 += 12; rand = max(-oben, 0); zu = max(unten - a.shape[0], 0)
        c, a, g = [np.pad(q, ((rand, zu), (0, 0)) + ((0, 0),) * (q.ndim - 2))[oben + rand:unten + rand, x0:x1] for q in (c, a, g)]; gr = (round(c.shape[1] * s), HOCH)
        pm = cv2.resize(np.dstack([c * a[..., None], a * 255]), gr, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3)
        f.schreib(f.Z / f"{name}.png", np.clip(np.dstack([pm[..., :3] / al, pm[..., 3:]]), 0, 255).astype(np.uint8)); f.schreib(f.Z / f"{name}_glut.png", np.clip(cv2.resize(g, (gr[0] // 2, gr[1] // 2), interpolation=cv2.INTER_AREA) * 255, 0, 255).astype(np.uint8))
        fuss = pm[int(HOCH * .93):, :, 3].sum(0); xs = np.where(fuss > 0)[0]; print(name, gr, f"Fuesse von {xs.min() / gr[0]:.3f} bis {xs.max() / gr[0]:.3f}")
if __name__ == "__main__":
    for q in sys.argv[1:]: figur(q)
