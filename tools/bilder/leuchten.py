"""Malt die Glutkarten der Star-Monster, die nicht orange gluehen: python tools/bilder/leuchten.py
Je Figur Stellen als Ellipse in Anteilen des Bilds (Mitte x, y, Halbmesser x, y), dazu welche Farbe dort leuchtet. Der Shader nimmt die Farbe aus dem Bild (D: "bunt")."""
import cv2
import numpy as np
from freistellen import W, schreib
Z = W / "kunst/figur"
F = {"gelb": lambda t, s, v: (t > 13) & (t < 36) & (s > .28) & (v > .72), "gold": lambda t, s, v: (t > 12) & (t < 32) & (s > .5) & (v > .66), "tuerkis": lambda t, s, v: (t > 78) & (t < 102) & (s > .42) & (v > .28), "hell": lambda t, s, v: (s < .5) & (v > .68), "rot": lambda t, s, v: ((t < 12) | (t > 170)) & (s > .6) & (v > .6), "alles": lambda t, s, v: v > .3}
STELLEN = {
    "haustuer": [(.37, .235, .07, .06, "gelb"), (.585, .235, .07, .06, "gelb"), (.46, .33, .07, .08, "gold"), (.67, .47, .04, .06, "gold")],
    "haustuer_offen": [(.15, .20, .05, .06, "gelb"), (.26, .22, .04, .06, "gelb"), (.65, .295, .05, .05, "gelb"), (.22, .33, .05, .08, "gold")],
    "leerer_kittel": [(.445, .22, .075, .2, "tuerkis")],
    "steiger": [(.585, .125, .055, .03, "alles"), (.9, .1, .1, .12, "gold"), (.05, .22, .05, .02, "hell")],
    "karussell": [(.41, .405, .055, .045, "hell"), (.53, .385, .055, .045, "hell"), (.46, .04, .04, .05, "gold"), (.5, .23, .5, .14, "gold")],
    "buergermeister": [(.55, .42, .14, .2, "gold"), (.9, .28, .12, .1, "hell"), (.12, .63, .13, .1, "hell"), (.87, .72, .13, .1, "hell"), (.72, .11, .09, .05, "hell")],
    "grubenpferd": None}
for n, stellen in STELLEN.items():
    q = cv2.imdecode(np.fromfile(str(Z / f"{n}.png"), np.uint8), cv2.IMREAD_UNCHANGED); h, b = q.shape[:2]; hsv = cv2.cvtColor(q[..., :3], cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255; y, x = np.mgrid[:h, :b].astype(np.float32); g = np.zeros((h, b), np.float32)
    if stellen is None: stellen = [(.055, .45, .05, .07, "hell"), (.155, .47, .05, .06, "hell"), (.14, .78, .07, .06, "rot"), (.41, .85, .06, .06, "rot"), (.55, .94, .06, .05, "rot"), (.86, .96, .06, .05, "rot"), (.18, .215, .035, .03, "alles")]
    for cx, cy, rx, ry, f in stellen: innen = np.hypot((x / b - cx) / rx, (y / h - cy) / ry) < 1; g = np.maximum(g, (innen & F[f](t, s, v)).astype(np.float32) * (.55 if n == "buergermeister" and f == "hell" else 1.0))
    g = np.maximum(cv2.GaussianBlur(g, (0, 0), 1.6), cv2.GaussianBlur(g, (0, 0), 11) * .7) * (q[..., 3] / 255.0); schreib(Z / f"{n}_glut.png", np.clip(cv2.resize(g, (b // 2, h // 2), interpolation=cv2.INTER_AREA) * 255, 0, 255).astype(np.uint8)); print(n, f"{g.mean():.4f}")
