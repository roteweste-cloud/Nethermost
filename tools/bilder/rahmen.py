"""Baut aus der gemalten leeren Marke (art_raw/gemini/kampf/karte_leer.jpeg) alle Kartenrahmen nach kunst/karte/rahmen_*.png.
Aufteilung in Einheiten von 156 x 218, dieselben Zahlen stehen in ansicht/karte.gd. Gezeichnet wird vierfach."""
import cv2
import numpy as np
from freistellen import ROH, W, frei, lies, schreib
F = 4; B, H = 156 * F, 218 * F
im = lies(ROH / "gemini/kampf/karte_leer.jpeg"); c, a = frei(im); ys, xs = np.where(a > .5); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; c, a = c[y0:y1, x0:x1].astype(np.float32), a[y0:y1, x0:x1]; h, b = a.shape
u = 767 / b    # die Masse unten sind in einer 767 breiten Vorlage abgelesen
def m(v): return v / u
# Nieten herausnehmen, damit die Raender schmaler werden koennen, und spaeter kleiner wieder einsetzen
niete = c[round(m(38)):round(m(68)), round(m(37)):round(m(67))].copy(); loch = np.zeros((h, b), np.uint8)
for x, y in [(51, 54), (713, 54), (51, 1041), (713, 1041)]: cv2.circle(loch, (round(m(x)), round(m(y))), round(m(19)), 255, -1)
c = cv2.inpaint(c.astype(np.uint8), loch, 9, cv2.INPAINT_TELEA).astype(np.float32)
# Stuecke der Vorlage (oben) auf die neue Aufteilung (unten) ziehen
SX, ZX = [0, 30, 76, 690, 737, 767], [0, 5, 9, 147, 151, 156]
SY, ZY = [0, 20, 80, 94, 162, 180, 620, 640, 1018, 1060, 1097], [0, 4, 17, 19, 37, 40, 132, 135, 209, 214, 218]
kx = np.interp(np.arange(B) / F, ZX, [m(v) for v in SX]).astype(np.float32); ky = np.interp(np.arange(H) / F, ZY, [m(v) for v in SY]).astype(np.float32); X, Y = np.meshgrid(kx, ky)
c = cv2.remap(cv2.GaussianBlur(c, (0, 0), .8), X, Y, cv2.INTER_AREA if False else cv2.INTER_LINEAR); a = cv2.remap(a, X, Y, cv2.INTER_LINEAR)
r = 4 * F; n = cv2.resize(niete, (r, r), interpolation=cv2.INTER_AREA); yy, xx = np.mgrid[:r, :r]; rund = np.clip((r / 2 - .6 - np.hypot(xx - r / 2 + .5, yy - r / 2 + .5)) + .5, 0, 1)[..., None]
for x, y in [(4.6, 212), (151.4, 212)]: X0, Y0 = round(x * F - r / 2), round(y * F - r / 2); c[Y0:Y0 + r, X0:X0 + r] = c[Y0:Y0 + r, X0:X0 + r] * (1 - rund) + n * rund
# Bildfenster ausstanzen, das Bild liegt dahinter
yy, xx = np.mgrid[:H, :B] / F; weiss = (c.min(-1) > 205) & (yy > 38) & (yy < 134); a = np.where(weiss, 0, a); a = np.where((yy > 41.5) & (yy < 130.5) & (xx > 10.8) & (xx < 145.2), 0, a); a = cv2.GaussianBlur(a.astype(np.float32), (0, 0), .7)
hsv = cv2.cvtColor(np.clip(c, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); feld = (yy > 134) & (yy < 209.5) & (xx > 9) & (xx < 147); band = (yy > 18.6) & (yy < 37.4) & (xx > 8.4) & (xx < 147.6)
email = (hsv[..., 0] > 82) & (hsv[..., 0] < 125) & ~feld; email = cv2.GaussianBlur(email.astype(np.float32), (0, 0), 1.0)[..., None]
def farbe(ton, satt, hell): q = hsv.copy(); q[..., 0] = (ton + (hsv[..., 0] - 101) * .5) % 180; q[..., 1] = np.clip(q[..., 1] * satt, 0, 255); q[..., 2] = np.clip(q[..., 2] * hell, 0, 255); return cv2.cvtColor(q.astype(np.uint8), cv2.COLOR_HSV2BGR).astype(np.float32) * email + c * (1 - email)
ADER = {"risse": farbe(5, 1.22, 1.72), "stuetzen": farbe(40, 1.0, 1.28), "staub": farbe(142, .92, 1.36), "allgemein": farbe(97, .95, 1.12), "muell": farbe(150, .3, .72), "fluch": farbe(168, 1.0, .62),
    "glut": farbe(20, 1.25, 1.95), "meiler": farbe(32, .72, .98), "rauch": farbe(116, .48, 1.75),
    "mass": farbe(110, 1.15, 1.35), "peilung": farbe(25, .85, 1.95), "festpunkt": farbe(172, 1.0, 1.55),
    "schwarm": farbe(23, 1.15, 1.75), "lockruf": farbe(74, 1.0, 1.4), "kaefig": farbe(166, .85, 1.15)}
# Name auf dunklem Grund: das Messingband wird je nach Rang gefaerbt
def rang(q, ton, satt, hell):
    z = cv2.cvtColor(np.clip(q, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); z[..., 0] = np.where(ton < 0, z[..., 0], ton); z[..., 1] = np.clip(z[..., 1] * satt, 0, 255); z[..., 2] = np.clip(z[..., 2] * hell, 0, 255); z = cv2.cvtColor(z.astype(np.uint8), cv2.COLOR_HSV2BGR).astype(np.float32); return np.where(band[..., None], z, q)
RANG = {"h": (105, .22, .80), "s": (-1, 1.05, 1.08), "k": (12, 1.25, 1.12)}
import sys      # rahmen.py [ader ...] schreibt nur die Rahmen, in denen eine davon vorkommt
def ab(n, q):
    if len(sys.argv) < 2 or any(w in n.split("_") for w in sys.argv[1:]): schreib(W / f"kunst/karte/rahmen_{n}.png", np.clip(np.dstack([q, a * 255]), 0, 255).astype(np.uint8))
zack = xx - 78 + (yy - 109) * -.22 + np.abs((yy / 13) % 2 - 1) * 9 - 4.5; teil = np.clip(zack * 2 + .5, 0, 1)[..., None]
for n, q in [(k, v) for k, v in ADER.items()] + [(f"{l}_{r_}", ADER[l] * (1 - teil) + ADER[r_] * teil) for l, r_ in [("risse", "stuetzen"), ("stuetzen", "staub"), ("risse", "staub"), ("glut", "meiler"), ("glut", "rauch"), ("meiler", "rauch"), ("mass", "peilung"), ("mass", "festpunkt"), ("peilung", "festpunkt"), ("schwarm", "lockruf"), ("schwarm", "kaefig"), ("lockruf", "kaefig")]]:
    for g, w in RANG.items():
        if n in ("muell", "fluch") and g != "h": continue
        ab(f"{n}_{g}", rang(q, *w))
# Schein hinter spielbaren Karten: weicher Umriss mit 24 Einheiten Rand, halbe Aufloesung
s = np.pad(cv2.resize(np.maximum(a, ((xx > 9) & (xx < 147) & (yy > 19) & (yy < 209)).astype(np.float32)), (B // 2, H // 2), interpolation=cv2.INTER_AREA), 24 * F // 2); s = np.clip(cv2.GaussianBlur(s, (0, 0), 6) * .75 + cv2.GaussianBlur(s, (0, 0), 14) * .75, 0, 1); schreib(W / "kunst/karte/schein.png", np.dstack([np.full(s.shape + (3,), 255), s * 255]).astype(np.uint8))
