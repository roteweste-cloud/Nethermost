"""Schneidet die Bilder fuer 1.0 zu: 16 Gemaelde, Kaue mit beweglichen Teilen, Schacht, Faecherschrank, Gepaeckrolle, Kartentisch, Andenken.
Aufruf: python tools/bilder/bilder_1_0.py [aspekte|kaue|orte|andenken] ... ohne Angabe alles. Rohbilder aus art_raw/gemini/kaue, Prompts in prompts_1.0.md"""
import sys
import cv2
import numpy as np
from freistellen import W, lies, schreib
from bogen import gitter
R = W / "art_raw/gemini/kaue"; O = W / "kunst/ort"
ASPEKTE = {k: k for k in "sprengmeisterin hauerin wettergaengerin koehler glutwaechter meilerbauer rauchfaenger markscheiderin rechnerin weitseherin vogelwart brueter lockpfeifer kaefigbauer".split()} | {"zimmerfrau": "zimmerfrau_b", "absteckerin": "absteckerin_b"}
# Teile der Kaue: Ausschnitt im Rohbild 2688 x 1512 (links, oben, rechts, unten). Drehpunkt ist die Mitte oben
KOERBE = {"korb_1": (110, 0, 530, 590, 125, 298), "korb_2": (1430, 0, 1610, 510, 302, 394), "korb_3": (1490, 495, 1580, 690, 79, 120), "korb_4": (1870, 0, 2090, 590, 306, 446), "korb_5": (2130, 0, 2560, 610, 92, 332)}      # dazu Hoehe des Knotens und des Korbrands
def jpg(p, a, g=92): p.parent.mkdir(parents=True, exist_ok=True); cv2.imencode(".jpg", a, [cv2.IMWRITE_JPEG_QUALITY, g])[1].tofile(str(p))
def klein(a, b, h): return cv2.resize(a, (b, h), interpolation=cv2.INTER_AREA)
def aspekte():
    for k, d in ASPEKTE.items():
        a = lies(R / f"{d}.jpeg"); a = a[:, ::-1] if k == "koehler" else a     # Jost haelt die Waffe immer links im Bild, den Schild rechts
        jpg(W / f"kunst/aspekt/{k}.jpg", klein(a, 576, 768))
def ort(d, n): a = lies(R / f"{d}.jpeg"); h, b = a.shape[:2]; jpg(O / f"{n}.jpg", klein(a, 2048, round(2048 * h / b)))
def orte(): ort("schacht_c", "schacht"); ort("brett_c", "brett"); ort("gepaeck", "gepaeck"); ort("deck", "tisch"); jpg(O / "rast.jpg", klein(lies(R / "rast.jpeg"), 1920, 1200))
def kaue():
    """Beide Fassungen liegen punktgenau aufeinander. Wo sie sich unterscheiden, haengt ein Korb"""
    a, b = lies(R / "kaue_b.jpeg").astype(np.float32), lies(R / "kaue_leer.jpeg").astype(np.float32); ort("kaue_leer", "kaue"); s = 2048 / a.shape[1]; d = cv2.GaussianBlur(np.linalg.norm(a - b, axis=2), (0, 0), 1.2)
    for n, (x0, y0, x1, y1, knoten, rand) in KOERBE.items():
        q = d[y0:y1, x0:x1]; m = (q > 20).astype(np.uint8); m[:knoten] = 0; m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); z, l, st, _ = cv2.connectedComponentsWithStats(cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)), connectivity=8); m[l != 1 + st[1:, 4].argmax()] = 0
        u = m.copy(); u[:rand] = 0; cv2.fillConvexPoly(m, cv2.convexHull(cv2.findNonZero(cv2.morphologyEx(u, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8)))), 1)      # der Korb selbst ist eine geschlossene Form
        r = np.pad(1 - m, 1, constant_values=1); z, l, st, _ = cv2.connectedComponentsWithStats(r, connectivity=4)      # kleine Loecher in der Waesche und den Kettengliedern schliessen
        for i in range(1, z):
            if st[i, 4] < 160 or (st[i, 4] < 2500 and st[i, 1] > rand - 70): m[(l == i)[1:-1, 1:-1]] = 1
        w = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.1); w = np.clip((w - .3) / .6, 0, 1); c = a[y0:y1, x0:x1]; g = (round((x1 - x0) * s), round((y1 - y0) * s))
        pm = cv2.resize(np.dstack([c * w[..., None], w * 255]), g, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3); schreib(W / f"kunst/kaue/{n}.png", np.clip(np.dstack([pm[..., :3] / al, pm[..., 3:]]), 0, 255).astype(np.uint8))
def andenken():
    gitter(R / "andenken.jpeg", "grubenlampe sohlenglocke brockenzahn waechterhelm werkzeugbrett goldhammer pilzglas spieluhr holzbaer kleiner_meiler messrad sternmodell nistkasten goldkaefig bett hellebarde".split(), "andenken", 192, 4)
    for n in ("goldkaefig", "sternmodell", "messrad"):      # Grund, der zwischen Staeben und Ringen eingeschlossen war
        a = cv2.imdecode(np.fromfile(str(W / f"kunst/andenken/{n}.png"), np.uint8), cv2.IMREAD_UNCHANGED); h = cv2.cvtColor(a[..., :3], cv2.COLOR_BGR2HSV); w = cv2.dilate(((h[..., 1] < 45) & (h[..., 2] > 165)).astype(np.uint8), np.ones((2, 2), np.uint8)); a[w > 0, 3] = 0; schreib(W / f"kunst/andenken/{n}.png", a)
    a = cv2.imdecode(np.fromfile(str(W / "kunst/andenken/bett.png"), np.uint8), cv2.IMREAD_UNCHANGED); (W / "kunst/andenken/bett.png").unlink(); schreib(W / "kunst/weg/fuellort.png", a)      # das Bett ist das Zeichen des Nachtlagers
if __name__ == "__main__":
    for q in sys.argv[1:] or ["aspekte", "kaue", "orte", "andenken"]: globals()[q]()
