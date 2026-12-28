"""Schneidet alle neun Bilder einer Figur im selben Massstab: python tools/bilder/helden.py jost
Stand, Schlag und Abwehr, je drei Stufen. Alle bekommen dieselbe Hoehe ueber dem Boden, sonst waechst oder schrumpft die Figur beim Wechsel der Haltung.
loch = eingeschlossener Papiergrund, zum Beispiel in den Kettengliedern, ab diesem Anteil am Bild, dunst = Rauch und Flammen mit weichem Rand, kette = Ausschnitt mit ausgebleichter Kette, kaefig = Ausschnitt, in dem Licht durchscheinen soll, dahinter blass Gemaltes, das fest bleibt, blau = Hedwigs hellblaue Risse leuchten statt oranger Glut"""
import sys
from concurrent.futures import ThreadPoolExecutor
import cv2
import numpy as np
import freistellen as f
ALLE = [(h + s, q + s) for h, q in (("stand", ""), ("schlag", "_schlag"), ("abwehr", "_abwehr")) for s in ("", "_2", "_3")]
RAUCH = {"stand": [(.52, 0, 1, .355, 0), (.33, .2, .53, .36, 2)], "schlag": [(0, 0, .67, .385, 0), (.15, .05, .64, .30, 1), (.64, .05, 1, .45, 1), (.757, .45, 1, .54, 1)], "abwehr": [(.2, 0, .7, .385, 0), (.06, .7, .26, .93, 2)]}
KETTE = {"stand": (.22, .15, .41, .38), "schlag": (.07, .23, .38, .48), "abwehr": None}
BLASS = {"stand_3": [(.235, .70, .315, .775), (.225, .785, .275, .83)], "schlag_3": [(.755, .64, .845, .715)]}
D = {"jost": {d: (q, {"loch": .00005, "fest": [(.43, .38, .58, .48)] + [q[:4] for q in RAUCH[d.split("_")[0]] if q[4]], "dunst": RAUCH[d.split("_")[0]]}) for d, q in ALLE},
    "hedwig": {d: (q, {"loch": .00001, "fest": [(.45, .15, .58 if "abwehr" in d else .68, .33)], "blau": True, "kette": KETTE[d.split("_")[0]]}) for d, q in ALLE},
    "pirmin": {d: (q, {"grob": True, "kaefig": [(.60, .56, 1, .96) if "schlag" in d else (.02, .605, .375, .96)] + BLASS.get(d, [])}) for d, q in ALLE}}
HOCH = 1000
# Fusspunkt je Haltung und ein paar Stellen im Rohbild, als Anteil: daraus werden die Zahlen fuer ansicht/figur.gd und daten/helden.gd. gesicht = links, oben, Breite
FUSS = {"jost": {"stand": .488, "schlag": .488, "abwehr": .488}, "hedwig": {"stand": .60, "schlag": .53, "abwehr": .50}, "pirmin": {"stand": .5, "schlag": .513, "abwehr": .504}}
STELLE = {"jost": {"licht": (.45, .60), "scheitel": .40, "gesicht": (.435, .385, .15)}, "hedwig": {"licht": (.52, .68), "scheitel": .165, "gesicht": (.425, .155, .19)}, "pirmin": {"licht": (.2, .8), "scheitel": .2, "gesicht": (.4, .25, .28)}}
def loecher(im, fg, d, ab, fest):
    """Eingeschlossenes Papier: fast die Farbe des Grunds, oder ebenso farblos und noch heller. In den Ausschnitten fest (Gesicht, weissgluehende Klinge) bleibt alles stehen, dort ist Weiss gemalt"""
    h, b = im.shape[:2]; lab = cv2.cvtColor(im.astype(np.float32) / 255, cv2.COLOR_BGR2LAB); r = h // 40; q = lab - np.median(np.concatenate([lab[:r].reshape(-1, 3), lab[:, :r].reshape(-1, 3)]), 0)
    m = ((d < 5.5) | ((q[..., 0] > -2) & (np.hypot(q[..., 1], q[..., 2]) < 7))) & (fg > 0)
    for k in fest: m[int(k[1] * h):int(k[3] * h), int(k[0] * b):int(k[2] * b)] = False
    g = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(g); gut = st[:, 4] > h * b * ab; gut[0] = False
    fg[(cv2.dilate(gut[l].astype(np.uint8), np.ones((9, 9), np.uint8)) > 0) & ((d < 11) | (q[..., 0] > -10))] = 0; return fg
def grobe(fg, d, h, b):
    """Pirmin: nur grosse Luecken zwischen Mantel und Kaefig, damit helle Federn stehen bleiben"""
    g = cv2.morphologyEx(((d < 5.5) & (fg > 0)).astype(np.uint8), cv2.MORPH_OPEN, np.ones((9, 9), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(g)
    for k in range(1, n):
        if st[k, 4] > h * b * .00035: fg[cv2.dilate((l == k).astype(np.uint8), np.ones((13, 13), np.uint8)) * (d < 9) > 0] = 0
    return fg
def blau(im):
    """Risse, Auge und Einglas: helles Tuerkisblau mit sattem Kern. Der Mantel ist dunkler und violetter, das Papier hat keine Farbe"""
    hsv = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255
    g = ((t > 84) & (t < 106) & (s > .22) & (v > .78)).astype(np.float32); return np.clip(cv2.GaussianBlur(g, (0, 0), 1.6) * .9 + cv2.GaussianBlur(g, (0, 0), 9) * 1.1, 0, 1)
def schein(im, c, a, wo, *zu):
    """Pirmins Kaefig: Zwischen den Staeben und als Hof darum ist helles Licht auf das Papier gemalt. Blasse Flaechen im Ausschnitt wo, die irgendwo in reines Papier uebergehen, werden zu durchscheinendem Licht:
    je naeher am Papier, desto durchsichtiger, und die Farbe wird so weit gesaettigt, dass beides zusammen wieder das Gemalte ergibt. zu = Ausschnitte im Kaefig, die blass gemalt, aber fest sind"""
    h, b = im.shape[:2]; lab = cv2.cvtColor(im.astype(np.float32) / 255, cv2.COLOR_BGR2LAB); r = h // 40; papier = np.median(np.concatenate([im[:r].reshape(-1, 3), im[:, :r].reshape(-1, 3)]), 0).astype(np.float32); pl = np.median(np.concatenate([lab[:r].reshape(-1, 3), lab[:, :r].reshape(-1, 3)]), 0)
    d = np.linalg.norm((lab - pl) * np.array([.55, 1, 1], np.float32), axis=2); y, x = np.mgrid[:h, :b]; box = (x > wo[0] * b) & (x < wo[2] * b) & (y > wo[1] * h) & (y < wo[3] * h)
    for q in zu: box &= ~((x > q[0] * b) & (x < q[2] * b) & (y > q[1] * h) & (y < q[3] * h))
    hell = (box & (lab[..., 0] > pl[0] - 30)).astype(np.uint8); hell = cv2.morphologyEx(hell, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(hell, connectivity=4); m = np.zeros((h, b), np.uint8)
    for i in range(1, n):
        if st[i, 4] > 60 and np.percentile(d[l == i], 8) < 13: m[l == i] = 1
    m = cv2.dilate(m, np.ones((5, 5), np.uint8)) & box.astype(np.uint8) & (lab[..., 0] > pl[0] - 42).astype(np.uint8); weich = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.0); dg = cv2.GaussianBlur(d, (0, 0), 1.2)
    v = np.clip((dg - 5) / 50, 0, 1); kern = (lab[..., 0] > pl[0] + 3).astype(np.uint8); v = np.maximum(v, cv2.GaussianBlur(cv2.morphologyEx(kern, cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)).astype(np.float32), (0, 0), 3))      # heller als Papier ist weisses Licht, keine Luecke
    farbe = np.clip(papier + (im.astype(np.float32) - papier) / np.maximum(v, .18)[..., None], 0, 255); w = weich[..., None]; return c * (1 - w) + farbe * w, a * (1 - weich) + v * weich, v * weich
def dunst(im, c, a, wo):
    """Rauch und Flammen laufen auf dem Papier blass aus. Blasses wird durchscheinend statt hell: je naeher am Papier, desto durchsichtiger, und die Farbe wird so weit gesaettigt, dass beides zusammen wieder das Gemalte ergibt.
    wo = Ausschnitte (links, oben, rechts, unten, warm). warm = 1 nur orange Flammen, 2 davon nur der aeusserste Rand, 0 nur kuehler Rauch"""
    h, b = im.shape[:2]; lab = cv2.cvtColor(cv2.GaussianBlur(im, (0, 0), 1.2).astype(np.float32) / 255, cv2.COLOR_BGR2LAB); r = h // 40; papier = np.median(np.concatenate([im[:r].reshape(-1, 3), im[:, :r].reshape(-1, 3)]), 0).astype(np.float32)
    pl = np.median(np.concatenate([lab[:r].reshape(-1, 3), lab[:, :r].reshape(-1, 3)]), 0); ab = lab - pl; d = np.linalg.norm(ab, axis=2); y, x = np.mgrid[:h, :b]; warm = ab[..., 2] > 2.5
    for l, o, re, u, w in wo:
        m = (x > l * b) & (x < re * b) & (y > o * h) & (y < u * h) & (ab[..., 0] > -34) & (warm if w else ~warm); weich = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.0)
        if w: k = (0, 71, 27)[w]; weich = weich * cv2.GaussianBlur(cv2.dilate((a < .3).astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))).astype(np.float32), (0, 0), 3)
        v = np.clip((d - 3) / (44 if w else 21), 0, 1); farbe = np.clip(papier + (im.astype(np.float32) - papier) / np.maximum(v, .25)[..., None], 0, 255); c = c * (1 - weich[..., None]) + farbe * weich[..., None]; a = a * (1 - weich) + np.minimum(a, v) * weich
    return c, a
def satt(c, kette):
    """Auf dunkler Buehne wirkt Ausgebleichtes wie ein Fehler: Der hintere Teil der Kette wird wieder Messing, die duennen Mantelspitzen wieder blau"""
    h, b = c.shape[:2]; hsv = cv2.cvtColor(np.clip(c, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255; y, x = np.mgrid[:h, :b]
    def tuche(c, m, f): m = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.0)[..., None]; return c * (1 - m) + c * np.array(f, np.float32) * m
    if kette: c = tuche(c, np.clip((.5 - s) / .2, 0, 1) * ((v > .3) & ((t < 40) | (s < .08)) & (x > kette[0] * b) & (x < kette[2] * b) & (y > kette[1] * h) & (y < kette[3] * h)), (.42, .68, .84))
    return tuche(c, np.clip((.42 - s) / .2, 0, 1) * ((t > 106) & (t < 130) & (s > .1) & (v > .45)), (.92, .66, .48))
def schneide(im, hof=False, loch=False, blau_=False, dunst_=None, kette=None, fest=(), grob=False, kaefig=None):
    m = f.maske
    if grob: m = lambda i, h=False: (lambda q: (grobe(q[0], q[1], *i.shape[:2]), q[1]))(f.maske(i, h))
    if loch: m = lambda i, h=False: (lambda q: (loecher(i, q[0], q[1], loch, fest), q[1]))(f.maske(i, h))
    c, a = f.frei(im, hof, ohne=m)
    if dunst_: c, a = dunst(im, c, a, dunst_)
    if kaefig: c, a, v = schein(im, c, a, *kaefig); return c, a, np.maximum(f.glut(im), v) * a
    if not blau_: return c, a, f.glut(im) * a
    return satt(c, kette), a, blau(im) * a
def figur(n):
    def eins(z):
        datei, (q, o) = z; c, a, g = schneide(f.lies(f.ROH / f"gemini/{n}/{datei}.jpeg"), **{{"blau": "blau_", "dunst": "dunst_"}.get(k, k): v for k, v in o.items()}); ys, xs = np.where(a > .1); return n + q, [c, a, g, ys.min(), ys.max(), xs.min(), xs.max()]
    with ThreadPoolExecutor(4) as pool: l = dict(pool.map(eins, D[n].items()))
    hoch = max(q[4] - q[3] for q in l.values()) + 24; s = HOCH / hoch
    for h in ("", "_schlag", "_abwehr"):      # alle Stufen einer Haltung im selben Ausschnitt, sonst springt der Koerper beim Wechsel
        q = [l[n + h + s_] for s_ in ("", "_2", "_3")]; links, rechts = min(k[5] for k in q), max(k[6] for k in q)
        for k in q: k[5:7] = links, rechts
    for name, (c, a, g, y0, y1, x0, x1) in l.items():
        unten = y1 + 12; oben = unten - hoch; x0 = max(x0 - 12, 0); x1 += 12; rand = max(-oben, 0); zu = max(unten - a.shape[0], 0)
        c, a, g = [np.pad(q, ((rand, zu), (0, 0)) + ((0, 0),) * (q.ndim - 2))[oben + rand:unten + rand, x0:x1] for q in (c, a, g)]; gr = (round(c.shape[1] * s), HOCH)
        pm = cv2.resize(np.dstack([c * a[..., None], a * 255]), gr, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3)
        f.schreib(f.Z / f"{name}.png", np.clip(np.dstack([pm[..., :3] / al, pm[..., 3:]]), 0, 255).astype(np.uint8)); f.schreib(f.Z / f"{name}_glut.png", np.clip(cv2.resize(g, (gr[0] // 2, gr[1] // 2), interpolation=cv2.INTER_AREA) * 255, 0, 255).astype(np.uint8))
        if name[-2:] in ("_2", "_3"): continue
        w, r = c.shape[1], 2048; h = (name.split("_") + ["stand"])[1]; fuss = (FUSS[n][h] * r - x0) / w; print(name, gr, f"fuss {fuss:.3f}")
        if h == "stand": q = STELLE[n]; print("  licht je hoch", [round((q["licht"][0] - FUSS[n][h]) * r / hoch, 3), round((q["licht"][1] * r - oben) / hoch - .985, 3)], "scheitel", round(.985 - (q["scheitel"] * r - oben) / hoch, 3), "kopf", [round((q["gesicht"][0] * r - x0) / w, 3), round((q["gesicht"][1] * r - oben) / hoch, 3), round(q["gesicht"][2] * r / w, 3)])
if __name__ == "__main__":
    for q in sys.argv[1:]: figur(q)
