"""Zerlegt das Bild der Figurenwahl fuer die Bewegung: python tools/bilder/wahlbild.py
wahl_c3 ist das gemalte Bild, wahl_ruhig dasselbe ohne Voegel, Kaefig, Lot, Fluegel, Schal, Zopf, Rockzipfel und Rauch (Geminis Bildbearbeitung). Der Unterschied der beiden ergibt die Teile: kunst/wahl/*.png.
Unter ihnen steht in kunst/ort/wahl.jpg der ruhige Grund, wahl_maske kennt nur noch, was stehen bleibt. Die gedruckten Orte (Bildpunkte im grossen Bild) gehoeren nach ansicht/wahl_leben.gd"""
import cv2
import numpy as np
from freistellen import W, lies, schreib
ROH = next(p for p in (W / "art_raw", W.parents[2] / "art_raw") if (p / "gemini/feinschliff").exists())      # im Worktree liegen nicht alle Rohbilder
F = 1.6      # die Umrisse sind in einer 1600 breiten Ansicht abgelesen
TEILE = {
    "vogel_0": [(138, 362), (138, 340), (180, 290), (192, 264), (212, 258), (232, 263), (244, 281), (243, 292), (228, 330), (238, 352), (225, 362)],
    "vogel_3": [(236, 326), (262, 290), (271, 262), (282, 245), (318, 243), (338, 262), (338, 322), (326, 346), (285, 348)],
    "vogel_2": [(398, 20), (472, 20), (474, 74), (462, 90), (418, 92), (398, 78)],
    "vogel_5": [(486, 272), (516, 224), (516, 196), (540, 190), (568, 208), (568, 232), (553, 256), (546, 270), (548, 288), (510, 286)],
    "vogel_6": [(538, 280), (556, 256), (590, 212), (592, 190), (632, 188), (630, 214), (624, 240), (612, 258), (616, 272), (578, 274)],
    "vogel_7": [(613, 262), (628, 240), (642, 200), (644, 172), (690, 172), (690, 226), (682, 244), (674, 260), (630, 262)],
    "flieger": [(772, 160), (770, 118), (806, 118), (816, 150), (836, 184), (902, 232), (884, 242), (832, 212), (828, 228), (792, 230), (786, 200), (780, 178)],
    "flieger_l": [(728, 104), (746, 106), (790, 140), (796, 172), (772, 172), (742, 148)],
    "flieger_r": [(812, 190), (814, 158), (846, 92), (884, 76), (898, 90), (890, 160), (858, 186), (836, 196)],
    "vogel_4": [(584, 338), (590, 326), (614, 322), (642, 342), (674, 372), (700, 428), (684, 434), (652, 398), (640, 402), (634, 422), (616, 420), (618, 404), (604, 378), (602, 350)],
    "kaefig": [(576, 322), (600, 322), (600, 340), (606, 380), (640, 400), (640, 528), (536, 528), (536, 400), (570, 380), (570, 340)],
    "lot": [(955, 226), (978, 226), (982, 372), (1026, 432), (966, 592), (905, 440), (948, 380)],
    "fluegel_l": [(222, 276), (226, 180), (270, 100), (330, 66), (372, 100), (378, 150), (352, 200), (358, 250), (330, 240), (270, 280)],
    "fluegel_r": [(466, 262), (462, 236), (490, 180), (472, 130), (478, 78), (512, 70), (526, 130), (520, 190), (500, 218), (480, 256)],
    "zopf": [(276, 612), (280, 566), (330, 540), (370, 500), (392, 494), (392, 530), (340, 578), (300, 600)],
    "schal": [(158, 646), (190, 592), (222, 586), (284, 610), (330, 578), (350, 578), (330, 640), (240, 640), (170, 650)],
    "rock": [(154, 790), (170, 744), (200, 700), (276, 704), (274, 768), (240, 806), (196, 808)]}
SITZT = {"vogel_0", "vogel_3", "vogel_5", "vogel_6", "vogel_7"}
DUNKEL = {"vogel_4", "kaefig"}      # heben sich kaum vom Grund ab
def flaeche(p): m = np.zeros((1600, 2560), np.uint8); cv2.fillPoly(m, [np.round(np.array(p) * F * 16).astype(np.int32)], 1, shift=4); return m
def weich(a, s): return cv2.GaussianBlur(a.astype(np.float32), (0, 0), s)
def ruhig(o):
    """Bringt wahl_ruhig genau auf das gemalte Bild"""
    q = lies(ROH / "gemini/feinschliff/wahl_ruhig.jpeg"); s = cv2.SIFT_create(6000); (k1, d1), (k2, d2) = [s.detectAndCompute(cv2.cvtColor(i, cv2.COLOR_BGR2GRAY), None) for i in (o, q)]
    m = [a for a, b in cv2.BFMatcher().knnMatch(d1, d2, k=2) if a.distance < .7 * b.distance]; t, _ = cv2.estimateAffine2D(np.float32([k1[i.queryIdx].pt for i in m]), np.float32([k2[i.trainIdx].pt for i in m]), ransacReprojThreshold=1.5)
    q = cv2.warpAffine(q, t, (2560, 1600), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)
    return cv2.inpaint(q, cv2.dilate(flaeche([(957, 236), (975, 236), (975, 298), (957, 298)]), np.ones((3, 3), np.uint8)), 7, cv2.INPAINT_TELEA)      # ein Rest der Lotkette
def ab(n, a, c, luft=24):
    ys, xs = np.where(a > .02); y0, y1, x0, x1 = max(ys.min() - luft, 0), min(ys.max() + luft, 1600), max(xs.min() - luft, 0), min(xs.max() + luft, 2560); schreib(W / f"kunst/wahl/{n}.png", np.dstack([c, a * 255])[y0:y1, x0:x1].clip(0, 255).astype(np.uint8)); print(f'"{n}": Vector2({x0}, {y0}),   # {x1 - x0} x {y1 - y0}')
def haupt():
    o = lies(ROH / "gemini/belohnung/wahl_c3.jpeg"); q = ruhig(o); of, qf = o.astype(np.float32), q.astype(np.float32); d = np.abs(np.dstack([weich(of[..., i], .8) - weich(qf[..., i], .8) for i in range(3)])).max(2); weg = np.zeros((1600, 2560), np.uint8); ton = cv2.cvtColor(o, cv2.COLOR_BGR2HSV); vor = np.zeros_like(weg); lag = np.zeros(weg.shape, np.float32)
    for n, p in TEILE.items():
        f = flaeche(p); m = ((d > (13 if n in DUNKEL else 22)) & (f > 0)).astype(np.uint8); 
        if n == "kaefig": m[(ton[..., 0] > 78) & (ton[..., 0] < 112) & (ton[..., 1] > 70)] = 0      # der blaugruene Fels zwischen den Staeben
        else: m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
        if n in ("kaefig", "flieger_l", "fluegel_l", "fluegel_r"): m[cv2.dilate(vor, np.ones((3, 3), np.uint8)) > 0] = 0      # was schon zu einem Vogel gehoert
        if n in SITZT:      # der Schatten auf dem Balken bleibt nicht am Vogel haengen
            ys = np.where(m.any(1))[0]; unten = np.zeros_like(m); unten[int(ys[0] + (ys[-1] - ys[0]) * .66):] = 1; m[(unten > 0) & (ton[..., 2] < 118) & (ton[..., 1] < 175)] = 0
        k, l, st, _ = cv2.connectedComponentsWithStats(m)
        for i in range(1, k):
            if st[i, 4] < (st[1:, 4].max() if n in SITZT else 90): m[l == i] = 0      # an einem Vogel haengt nichts Loses
        k, l, st, _ = cv2.connectedComponentsWithStats(1 - m, connectivity=4)      # Loecher schliessen, beim Kaefig nur kleine
        for i in range(1, k):
            if st[i, 4] < (30 if n == "kaefig" else 60 if n == "lot" else 4000): m[l == i] = 1
        if n.startswith("vogel") or n in ("flieger", "lot"): m[(ton[..., 0] > 80) & (ton[..., 0] < 112) & (ton[..., 1] > 70) & (ton[..., 2] > 58)] = 0
        lag = np.maximum(lag, cv2.dilate(flaeche(p) & (cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((61, 61), np.uint8))) if n == "kaefig" else m, np.ones((5, 5), np.uint8)) * (.62 if n in SITZT or n == "vogel_2" else 1.))      # huepft ein Vogel weg, bleibt etwas Schein stehen statt eines dunklen Umrisses
        weg |= m; vor |= m if n.startswith("vogel") or n == "flieger" else 0; a = np.clip(weich(m, .9) * 1.5 - .25, 0, 1); kern = cv2.erode(m, np.ones((3, 3), np.uint8)).astype(np.float32); s = np.clip(weich(kern, .8), 0, 1)[..., None]
        nah = weich(kern, 2)[..., None]; fuell = np.dstack([weich(of[..., i] * kern, 2) for i in range(3)]) / np.maximum(nah, 1e-3); ab(n, a, np.where(kern[..., None] > 0, of, of * s + np.where(nah > .02, fuell, of) * (1 - s)))      # am Rand kein Grund im Teil
    r = flaeche([(1318, 446), (1322, 372), (1366, 300), (1460, 250), (1540, 180), (1600, 160), (1600, 360), (1530, 370), (1430, 420), (1404, 424), (1390, 392), (1356, 400), (1354, 446)]); rauch = np.clip((weich(d, 1.2) - 7) / 70, 0, 1) * weich(r, 3)
    ab("rauch", rauch, np.where(rauch[..., None] > .06, (of - qf * (1 - rauch[..., None])) / np.maximum(rauch, .06)[..., None], of), 30)
    w = np.maximum(weich(cv2.dilate(weg | flaeche([(576, 236), (600, 236), (600, 345), (576, 345)]), np.ones((11, 11), np.uint8)), 2), weich(cv2.dilate((rauch > .02).astype(np.uint8), np.ones((11, 11), np.uint8)), 3)); w = np.clip(w * 1.3, 0, 1)[..., None]
    cv2.imencode(".jpg", (of * (1 - w) + qf * w).clip(0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90])[1].tofile(str(W / "kunst/ort/wahl.jpg"))
    # Maske: wo ein Teil lag, gehoert der Grund nur noch dann zur Figur, wenn sie dort selbst zu sehen ist (Pirmins Scheitel, Marthes Nacken)
    b, g, r_ = [np.clip((cv2.resize(lies(ROH / "gemini/belohnung/wahl_maske.jpeg"), (2560, 1600), interpolation=cv2.INTER_AREA)[..., i].astype(np.float32) / 255 - .3) / .4, 0, 1) for i in range(3)]
    hell = q.max(2); rest = np.zeros((1600, 2560), np.uint8)
    for p, t in [([(376, 104), (374, 84), (420, 68), (474, 84), (480, 104)], hell > 125), ([(352, 600), (340, 560), (380, 486), (400, 486), (400, 600)], hell > 105)]: rest |= flaeche(p) & t.astype(np.uint8)
    rest = cv2.morphologyEx(rest, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8)); bleibt = 1 - np.clip(weich(cv2.dilate(weg, np.ones((7, 7), np.uint8)) * (1 - rest), 1.2), 0, 1); bleibt[flaeche([(362, 150), (476, 150), (494, 168), (494, 246), (365, 250)]) > 0] = 1
    je = {"marthe": g * (1 - r_), "jost": g * r_, "hedwig": b, "pirmin": r_ * (1 - g)}; je = {k: cv2.GaussianBlur(cv2.dilate(cv2.resize(v * bleibt, (1280, 800), interpolation=cv2.INTER_AREA), np.ones((3, 3), np.uint8)), (0, 0), .8) for k, v in je.items()}
    for v in je.values():      # Kruemel, die zwischen den Teilen uebrig bleiben
        k, l, st, _ = cv2.connectedComponentsWithStats((v > .02).astype(np.uint8))
        for i in range(1, k):
            if st[i, 4] < 400: v[l == i] = 0
    lag = np.clip(cv2.GaussianBlur(cv2.resize(lag, (1280, 800), interpolation=cv2.INTER_AREA), (0, 0), 1.6), 0, 1)      # in der Deckkraft steht, wo ein bewegliches Teil lag: dort leuchtet kein Rand
    schreib(W / "kunst/ort/wahl_maske.png", np.clip(np.dstack([je["hedwig"], np.maximum(je["jost"], je["pirmin"]), np.maximum(je["marthe"], je["pirmin"]), 1 - .8 * lag]) * 255, 0, 255).astype(np.uint8))
if __name__ == "__main__": haupt()
