"""Baut die Kartenrahmen und die Zeichen der Kartenart nach kunst/karte/: python tools/bilder/rahmen.py [ha ss gesprengt ...]
Aufteilung in Einheiten von 156 x 218, dieselben Zahlen stehen in ansicht/karte.gd. Gezeichnet wird vierfach.
Je Rang und Kartenart entstehen Lagen, die das Spiel uebereinander legt:
  email_<rang>          handgemalte Emaille in Neutralgrau, das Spiel toent sie (zweifarbige Karten in zwei Haelften)
  rahmen_<rang>_<art>   handgemaltes Blech, Silber, Messing, Namensband, Textfeld und Schatten, schon in Farbe
  ader_<rang>_<art>     handgemalte metallische Risse in Silber (s) bzw. Gold (k)
Rang g = Blech (keine Risse), h = Emaille (keine Risse), s = leichte Risse mit Silber, k = mehrere Risse mit Gold, l = gesprengt wie bisher.
Art a = Angriff (Ecke ab, Unterkante schraeg), h = Handgriff (Bogen), s = Schicht (Stufen), x = Fluch, Schutt und Funde (gerade).
Die legendaeren Lagen haben rundherum M Einheiten Luft. Die drei Zeichen (art_*.png) sind in jedem Rang gleich."""
import sys
import cv2
import numpy as np
from freistellen import ROH, W, lies, schreib
cv2.setNumThreads(2)
F, M = 4, 26; B, H = (156 + 2 * M) * F, (218 + 2 * M) * F; Z = W / "kunst/karte"
yy, xx = np.mgrid[:H, :B].astype(np.float32); X, Y = xx / F - M, yy / F - M
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
def poly(l): m = np.zeros((H, B), np.uint8); cv2.fillPoly(m, [np.round((np.array(l, float) + M) * F * 16).astype(np.int32)], 255, cv2.LINE_AA, 4); return m.astype(np.float32) / 255
def acht(x0, y0, x1, y1, e): return [(x0 + e, y0), (x1 - e, y0), (x1, y0 + e), (x1, y1 - e), (x1 - e, y1), (x0 + e, y1), (x0, y1 - e), (x0, y0 + e)]
def recht(x0, y0, x1, y1): return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
def weich(m, w): return cv2.GaussianBlur(m, (0, 0), w * F)
def rand(m, k=5): return np.clip(m - cv2.erode(m, np.ones((k, k), np.uint8)), 0, 1)
def rausch(saat, gr, winkel=None, lang=6):
    n = np.random.default_rng(saat).normal(size=(H, B)).astype(np.float32)
    if winkel is None: n = cv2.GaussianBlur(n, (0, 0), gr)
    else: k = int(gr * lang) | 1; q = np.zeros((k, k), np.float32); c = k // 2; d = np.array([np.cos(winkel), np.sin(winkel)]) * c; cv2.line(q, tuple(np.round(c - d).astype(int).tolist()), tuple(np.round(c + d).astype(int).tolist()), 1, max(int(gr), 1)); n = cv2.filter2D(n, -1, q / q.sum())
    return n / n.std()
def facetten(saat, zelle):
    """Flache Farbflaechen wie Pinselfacetten: Voronoizellen mit verzogenen Raendern, je Zelle ein Wert von -1 bis 1"""
    r = np.random.default_rng(saat); n = max(int(H * B / (zelle * F) ** 2), 4); s = np.full((H, B), 255, np.uint8); s[r.integers(0, H, n), r.integers(0, B, n)] = 0
    _, l = cv2.distanceTransformWithLabels(s, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); w = r.uniform(-1, 1, l.max() + 1).astype(np.float32)[l]
    return cv2.GaussianBlur(cv2.remap(w, xx + rausch(saat + 1, 7) * 5, yy + rausch(saat + 2, 7) * 5, cv2.INTER_NEAREST, borderMode=cv2.BORDER_REFLECT), (0, 0), .9)
def verlauf(w, farben): p = np.clip((w + 1) / 2, 0, 1) * (len(farben) - 1); i = np.minimum(p.astype(int), len(farben) - 2); t = (p - i)[..., None]; f = np.array(farben, np.float32); return f[i] * (1 - t) + f[i + 1] * t
TOENE = {"messing": "8a5a1e b07c2c cb9a40 e6bf68", "tafel": "0c1a22 11232d 152a35 1a313c", "nacht": "090d12 0c1117 10161d 141b23", "blech": "55575a 6c6d6f 7e7e7d 979590", "fels": "0b1519 152830 21404a 3c626b", "email": "8c8c8c b0b0b0 c8c8c8 e2e2e2"}
_G = W / "art_raw/gemini/karten"
_TEX = {}
def _lade_karte(im):
    """Passt eine gemalte Kartentextur auf (156*F, 218*F) an und polstert sie in (H, B)"""
    q = cv2.resize(im[..., ::-1].astype(np.float32) / 255.0, (156 * F, 218 * F), interpolation=cv2.INTER_AREA)
    return np.pad(q, ((M * F, M * F), (M * F, M * F), (0, 0)), mode="reflect")
def _quadrant(im, r, c):
    h, w = im.shape[:2]; y0 = int(h * (.05 if r == 0 else .55)); y1 = int(h * (.45 if r == 0 else .95)); x0 = int(w * (.05 if c == 0 else .55)); x1 = int(w * (.45 if c == 0 else .95))
    return im[y0:y1, x0:x1]
def _hand_stoff(art):
    if art in _TEX: return _TEX[art]
    if art == "blech" and (_G / "blech_g.jpg").exists():
        c = _lade_karte(lies(_G / "blech_g.jpg")) * 1.18
    elif art == "email" and (_G / "email_neutral.jpg").exists():
        q = _lade_karte(lies(_G / "email_neutral.jpg")); g = q.mean(-1, keepdims=True)
        g = np.clip((g - g.mean()) * 1.15 + 0.72, 0.38, 0.96); c = np.repeat(g, 3, axis=-1)
    elif art in ("tafel", "silber", "messing", "nacht") and (_G / "tafel_metall.jpg").exists():
        tm = lies(_G / "tafel_metall.jpg")
        pos = {"tafel": (0, 0), "silber": (0, 1), "messing": (1, 0), "nacht": (1, 1)}[art]
        q = _lade_karte(_quadrant(tm, *pos))
        if art == "tafel": c = np.clip(q * 0.42, 0.03, 0.24)
        elif art == "nacht": c = np.clip(q * 0.50, 0.04, 0.30)
        elif art == "silber": c = np.clip(q * 1.05, 0.25, 0.96)
        else: c = np.clip(q * 1.08, 0.18, 0.98)
    else:
        return None
    _TEX[art] = c.astype(np.float32); return _TEX[art]
def stoff(art, saat=1):
    h = _hand_stoff(art)
    if h is not None: return h
    f = facetten(saat, 40) * .42 + facetten(saat + 9, 20) * .26 + rausch(saat + 5, 2.2, -.7, 9) * .11 + rausch(saat + 8, 60) * .15
    if art == "fels": f = facetten(saat, 17) * .62 + facetten(saat + 9, 8) * .4 + rausch(saat + 5, 2.2, -.7, 9) * .08
    c = verlauf(f, [rgb(q) for q in TOENE[art].split()])
    if art == "blech": r = np.clip((rausch(saat + 3, 26) * .6 + facetten(saat + 4, 6) * .6 - 1.15) * 4, 0, 1)[..., None] * .85; c = c * (1 - r) + verlauf(facetten(saat + 6, 5), [rgb("6d3517"), rgb("9a5226"), rgb("b36a34")]) * r
    return c
def handrisse(dunkel, hell, pfad, maske, hof=0.38, boost=1.18, kerbe_r=4.6):
    """Legt handgemalte metallische Risse (Silber oder Gold) auf die Karte: dunkle Kerbe in dunkel, farbiges Metall in hell"""
    raw = cv2.resize(lies(pfad)[..., ::-1].astype(np.float32) / 255.0, (156 * F, 218 * F), interpolation=cv2.INTER_AREA)
    raw = np.pad(raw, ((M * F, M * F), (M * F, M * F), (0, 0)), mode="constant", constant_values=0.0)
    v = raw.max(-1); kern = np.clip((v - 0.06) / 0.22, 0.0, 1.0) * maske
    kerbe = cv2.dilate((kern > 0.16).astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (int(kerbe_r * F) | 1, int(kerbe_r * F) | 1))).astype(np.float32)
    kerbe = weich(kerbe, 0.8) * maske
    dunkel.leg(np.float32([0.025, 0.025, 0.035]), kerbe, 0.88)
    # Leichter metallischer Schein um die hellsten Stellen + die gemalten Risse selbst in echter Farbe
    hell_kern = np.clip((v - 0.30) / 0.70, 0.0, 1.0) * maske
    rgb_boost = np.clip(raw * boost, 0.0, 1.0)
    hell.leg(rgb_boost, weich(hell_kern, 2.4) * maske, hof)
    hell.leg(rgb_boost, np.clip(kern * 1.45, 0.0, 1.0))
def kante(m, breit, kraft=1.0, hohl=False):
    """Angeschraegte Kante, Licht von links oben, als Faktor"""
    d = np.minimum(cv2.distanceTransform((m > .5).astype(np.uint8), cv2.DIST_L2, 5) / F, breit); d = cv2.GaussianBlur(d, (0, 0), 1.6); l = (cv2.Sobel(d, -1, 1, 0) * .55 + cv2.Sobel(d, -1, 0, 1) * .85) * F / 8 * (-1 if hohl else 1); return np.clip(1 + l * .85 * kraft, .3, 2.0)
class Lage:
    def __init__(s): s.c = np.zeros((H, B, 3), np.float32); s.a = np.zeros((H, B), np.float32)
    def leg(s, farbe, m, st=1.0): m = np.clip(m * st, 0, 1); a = m + s.a * (1 - m); s.c = np.where(a[..., None] > 1e-4, (farbe * m[..., None] + s.c * (s.a * (1 - m))[..., None]) / np.maximum(a, 1e-4)[..., None], 0); s.a = a
    def schatten(s, m, dx=1.5, dy=2.5, w=2.5, st=.6): s.leg(np.zeros(3, np.float32), weich(cv2.warpAffine(m, np.float32([[1, 0, dx * F], [0, 1, dy * F]]), (B, H)), w), st)
    def platte(s, m, farbe, breit=2.5, kraft=1.0, schatten=.6, hohl=False):
        if schatten: s.schatten(m, st=schatten)
        s.leg(np.clip(farbe * kante(m, breit, kraft, hohl)[..., None], 0, 1), m)
    def stanze(s, m): s.a = s.a * (1 - m)
    def schreib(s, n, ganz=False):
        q = np.dstack([s.c[..., ::-1], s.a]); q = q if ganz else q[M * F:-M * F, M * F:-M * F]; schreib(Z / f"{n}.png", np.clip(q * 255 + .5, 0, 255).astype(np.uint8))
def fenster(art, e=0.0):
    x0, x1, y0, y1 = 9.5 - e, 146.5 + e, 40 - e, 134 + e
    if art == "a": return [(x0, y0 + 9), (x0 + 9, y0), (x1, y0), (x1, y1 - 17), (x0 + 62, y1), (x0, y1)]
    if art == "h": return [(x0, y1), (x0, y0 + 26)] + [(78 - (68.5 + e) * np.cos(w), y0 + 26 - 26 * np.sin(w)) for w in np.linspace(0, np.pi, 40)] + [(x1, y1)]
    if art == "s": return [(x0, y0 + 16), (x0 + 13, y0 + 16), (x0 + 13, y0 + 8), (x0 + 28, y0 + 8), (x0 + 28, y0), (x1 - 28, y0), (x1 - 28, y0 + 8), (x1 - 13, y0 + 8), (x1 - 13, y0 + 16), (x1, y0 + 16), (x1, y1), (x0, y1)]
    return recht(x0, y0, x1, y1)
def ast(r, p, w, lang, zack=.55, schritt=5.0, zweig=.22, tiefe=2):
    """Ein Riss als Streckenzuege: laeuft von p in Richtung w und verzweigt sich"""
    o, l, weg = [], [tuple(p)], 0.0; p = np.array(p, float)
    while weg < lang:
        s = schritt * r.uniform(.6, 1.5); v = w + r.uniform(-zack, zack) * 1.5; p = p + s * np.array([np.cos(v), np.sin(v)]); weg += s; l.append(tuple(p))
        if tiefe and r.random() < zweig: o += ast(r, p, w + r.choice([-1, 1]) * r.uniform(.6, 1.2), (lang - weg) * r.uniform(.3, .7), zack, schritt * .8, zweig, tiefe - 1)
    return [(l, tiefe)] + o
def glutader(dunkel, hell, linien, breit, maske, hof=.55):
    """Leuchtender Riss: die Kerbe kommt in die eine Lage, Schein und heller Kern in die andere"""
    def zieh(f):
        m = np.zeros((H, B), np.uint8)
        for l, t in linien:
            n = len(l)
            for i in range(n - 1): d = f * breit * (.45 + .28 * t) * (1 - .6 * i / n) * F; cv2.line(m, *[tuple(int((q + M) * F * 16) for q in l[j]) for j in (i, i + 1)], 255, max(int(round(d)), 1), cv2.LINE_AA, 4)
        return m.astype(np.float32) / 255 * maske
    a, b, c = zieh(2.3), zieh(1.25), zieh(.45); dunkel.leg(np.float32([.03, .03, .04]), a, .9); hell.leg(np.float32([.9] * 3), weich(b, 3.2) * maske, hof); hell.leg(np.float32([.84] * 3), b); hell.leg(np.float32([1.35] * 3), c)
def einfach(rang, art, saat=5):
    e, g, ad = Lage(), Lage(), Lage(); um, fe, tf = poly(acht(0, 0, 156, 218, 9)), poly(fenster(art)), poly(recht(10, 139, 146, 208.5)); frei = um * (1 - fe) * (1 - tf)
    if rang == "g": g.platte(um, stoff("blech", saat), 3, .95, 0)
    else: e.platte(um, stoff("email", saat) * (.70 if rang == "k" else .86), 3, .95, 0)
    ra = {"g": "blech", "h": "blech", "s": "silber", "k": "messing"}[rang]; g.platte(poly(fenster(art, 2.0)), stoff(ra, saat + 3) * (.92 if rang in "sk" else .88), 1.3, .95, .35); g.stanze(fe)
    tief = cv2.warpAffine(fe, np.float32([[1, 0, 1.0 * F], [0, 1, 1.8 * F]]), (B, H)); g.leg(np.zeros(3, np.float32), fe * (1 - weich(tief, 1.3)), .75)      # Schatten des Rahmens auf dem Bild
    g.platte(poly(recht(8.4, 137.4, 147.6, 210.1)), stoff(ra, saat + 5) * (.92 if rang in "sk" else .88), 1.0, .95, 0); g.platte(tf, stoff("tafel", saat), 1.4, .8, 0, True)
    if rang == "s": handrisse(g, ad, _G / "risse_silber.jpg", frei, .48, 1.45, 3.6)
    if rang == "k": handrisse(g, ad, _G / "risse_gold.jpg", frei, .46, 1.20, 4.8)
    band = poly(recht(11, 19, 145, 19 + 18)); ad.stanze(band); g.platte(band, {"g": stoff("blech", saat + 11) * 1.12, "h": stoff("blech", saat + 11) * 1.18, "s": stoff("silber", saat + 11) * 1.05, "k": stoff("nacht", saat + 11) * 1.15}[rang], 1.5, .9, .5)
    if rang == "s": g.platte(rand(band, 5), stoff("silber", saat) * 1.12, .6, .5, 0)
    if rang == "k": g.platte(rand(band, 7), stoff("messing", saat) * 1.08, .6, .6, 0)
    return e, g, ad
# Grosse, unregelmaessige Bruchstuecke des gesprengten Rahmens und wohin sie treiben (x, y, Grad)
STUECK = [[(0, 60), (0, 9), (9, 0), (44, 0), (36, 9), (30, 17), (15, 20), (12, 40), (15, 52)], [(48, 0), (92, 0), (86, 10), (60, 14), (41, 10)], [(96, 0), (147, 0), (156, 9), (156, 38), (143, 33), (140, 17), (118, 14), (90, 11)], [(156, 42), (156, 96), (146, 88), (141, 66), (143, 37)], [(156, 101), (156, 150), (144, 146), (147, 118), (143, 92)], [(156, 155), (156, 209), (147, 218), (112, 218), (120, 209), (145, 207), (145, 150)], [(107, 218), (52, 218), (60, 209), (98, 211), (116, 209)], [(47, 218), (9, 218), (0, 209), (0, 162), (11, 158), (12, 206), (55, 209)], [(0, 157), (0, 112), (10, 104), (13, 128), (11, 153)], [(0, 107), (0, 65), (15, 57), (17, 78), (11, 99)]]
TREIB = [(-5, -5, 5), (-1, -7, -4), (6, -5, -6), (6.5, 0, 5), (4, 1, -3), (2, 2, 1), (0, 1.5, 0), (-2, 2, -1), (-3.5, 1, 3), (-6, -1, -5)]
LOCH = [(8, 14), (30, 6), (120, 9), (149, 17), (147, 150), (9, 150)]      # dahinter liegt das Bild, siehe legende.py
TAFEL = [(8, 152), (30, 149), (58, 153), (88, 149), (120, 153), (148, 150), (147, 209), (120, 212), (80, 210), (40, 212), (9, 209)]
BAND = {"a": [(10, 131), (142, 126), (152, 137), (139, 151), (14, 152), (6, 141)], "h": [(20, 131), (48, 127.5), (86, 126.5), (124, 127.5), (142, 131), (149, 139), (142, 148), (120, 151.5), (40, 152), (12, 149), (8, 140)], "s": [(10, 133), (26, 133), (26, 129.5), (40, 129.5), (40, 126.5), (128, 126.5), (128, 129.5), (140, 129.5), (140, 133), (149, 133), (149, 151), (10, 151)]}
def gesprengt(saat=77):
    h, e, ad = Lage(), Lage(), Lage(); r = np.random.default_rng(saat); hin, bi = poly(acht(3, 3, 153, 215, 9)), poly(LOCH)
    h.leg(np.clip(.52 + .10 * np.clip(rausch(saat, 30), -2, 2) + .35 * weich(hin, 2), 0, 1)[..., None] * np.ones(3, np.float32), hin); h.stanze(bi); st = []
    for q, (vx, vy, wk) in zip(STUECK, TREIB): q = np.array(q, float); mi = q.mean(0); a = np.radians(wk); d = q - mi; mi = mi + [vx, vy]; st.append((mi, poly(mi + np.stack([d[:, 0] * np.cos(a) - d[:, 1] * np.sin(a), d[:, 0] * np.sin(a) + d[:, 1] * np.cos(a)], 1))))
    for mi, m in st: h.schatten(m, st=.7)
    for i, (mi, m) in enumerate(st): e.platte(m, stoff("email", saat + i) * .8, 3.0, 1.35, 0); ad.leg(np.float32([.95] * 3), rand(m), .75); glutader(e, ad, ast(r, tuple(mi), r.uniform(0, 6), 26, .5, 5, .2, 1), 1.2, m, .4)
    h.schreib("legende_hinten", True); e.schreib("email_l", True); ad.schreib("ader_l", True)
    for art, b in BAND.items():
        g, ad = Lage(), Lage(); p, b = poly(TAFEL), poly(b); g.platte(p, stoff("nacht", saat) * 1.1, 1.6, 1.2, .8); g.platte(b, stoff("fels", saat + 11) * .8, 2.5, 1.4, .8); ad.leg(np.float32([1.0] * 3), rand(p) * (1 - b), .8); ad.leg(np.float32([1.0] * 3), rand(b), .8); g.schreib(f"rahmen_l_{art}", True); ad.schreib(f"ader_l_{art}", True)
def zeichen():
    """Die gemalten Zeichen aus der mittleren Reihe des Bogens, in Messing und mit dunkler Kontur"""
    im = lies(ROH / "gemini/karten/zeichen.jpeg"); hell = (cv2.GaussianBlur(im, (0, 0), 1.2).min(-1) > 226).astype(np.uint8); n, l, st, _ = cv2.connectedComponentsWithStats(hell, connectivity=4); m = np.where((st[:, 4] > 900)[l] & (hell > 0), 0, 1).astype(np.uint8)
    m = cv2.erode(m, np.ones((5, 5), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(m); m = ((st[:, 4] >= 4000)[l] & (m > 0)).astype(np.float32); a = cv2.GaussianBlur(m, (0, 0), 1.5); T = 2048 / 3
    for k, (n, br, w) in enumerate([("angriff", 1.05, 0), ("handgriff", .82, 6), ("schicht", 1.0, 0)]):
        y0, x0 = int(T * .96 + 30), int(k * T); q = a[y0:y0 + 640, x0:x0 + 682]; ys, xs = np.where(q > .3); s = np.s_[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; c, q = im[y0:y0 + 640, x0:x0 + 682][s].astype(np.float32), q[s]; h, b = q.shape; N = 256; f = N * .8 * br / b
        t = cv2.getRotationMatrix2D((b / 2, h / 2), w, f); t[0, 2] += N / 2 - b / 2; t[1, 2] += N / 2 - h / 2; pm = cv2.warpAffine(cv2.GaussianBlur(np.dstack([c * q[..., None], q * 255]), (0, 0), max(.5 / f - .5, .01)), t, (N, N), flags=cv2.INTER_LINEAR); q = pm[..., 3] / 255; c = pm[..., :3] / np.maximum(q, 1e-3)[..., None]
        ko = cv2.GaussianBlur(cv2.dilate(q, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17, 17))), (0, 0), .8); o = np.clip(c * 1.1, 0, 255) * q[..., None] + np.float32([20, 15, 10]) * (1 - q[..., None]); schreib(Z / f"art_{n}.png", np.dstack([o, np.maximum(ko, q) * 255]).clip(0, 255).astype(np.uint8))
def baue(was):
    if was in ("zeichen", "gesprengt", "schein"): globals()[was](); return
    rang, art = was; e, g, ad = einfach(rang, art); g.schreib(f"rahmen_{rang}_{art}")
    if was in ("ha", "ka"): e.schreib(f"email_{rang}")      # selten nimmt dieselbe Emaille wie haeufig
    if rang in "sk": ad.schreib(f"ader_{rang}_{art}")
def schein():
    """Schein hinter spielbaren Karten: weicher Umriss mit 24 Einheiten Rand, halbe Aufloesung"""
    um = poly(acht(0, 0, 156, 218, 9))[M * F:-M * F, M * F:-M * F]; s = np.pad(cv2.resize(um, (78 * F, 109 * F), interpolation=cv2.INTER_AREA), 24 * F // 2); s = np.clip(cv2.GaussianBlur(s, (0, 0), 6) * .75 + cv2.GaussianBlur(s, (0, 0), 14) * .75, 0, 1); schreib(Z / "schein.png", np.dstack([np.full(s.shape + (3,), 255), s * 255]).astype(np.uint8))
if __name__ == "__main__":
    from multiprocessing import Pool
    alles = ["zeichen", "gesprengt", "schein", "ga", "gh", "ha", "hh", "hs", "hx", "sa", "sh", "ss", "sx", "ka", "kh", "ks"]
    with Pool(5) as p: p.map(baue, sys.argv[1:] or alles, chunksize=1)
