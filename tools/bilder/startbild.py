"""Zerlegt das Startbild fuer die Bewegung: python tools/bilder/startbild.py
titel_b ist das gemalte Bild, titel_ruhig derselbe Ausschnitt ohne Schal, Zopf, Rock, Mantel, Lot, Fluegel und Rauch (Geminis Bildbearbeitung). Der Unterschied der beiden ergibt die Teile: kunst/titel/*.png.
Unter ihnen steht in kunst/ort/titel.jpg der ruhige Grund. Die gedruckten Orte (Bildpunkte im Startbild) gehoeren nach ansicht/helden_am_schacht.gd"""
import cv2
import numpy as np
from freistellen import ROH, W, lies, schreib
X0, Y0, B, H = 300, 1100, 888, 500
# Umrisse in doppelter Groesse des Ausschnitts, grob um jedes Teil. voll = gehoert sicher dazu, auch wo beide Bilder gleich aussehen
TEILE = {
    "schal": [(300, 160), (296, 235), (240, 305), (135, 385), (80, 335), (100, 285), (200, 282), (228, 250), (185, 280), (165, 262), (60, 262), (52, 228), (150, 198), (215, 205), (270, 160)],
    "rock": [(253, 350), (300, 362), (362, 372), (362, 440), (355, 490), (318, 542), (285, 505), (245, 492), (180, 530), (150, 480), (150, 430), (200, 372)],
    "mantel": [(1036, 632), (1126, 638), (1140, 625), (1158, 690), (1196, 806), (1150, 790), (1110, 786), (1062, 832), (1046, 790), (1012, 802), (972, 790), (944, 735), (1000, 668), (1030, 632)],
    "lot": [(1018, 634), (1030, 652), (956, 694), (936, 744), (974, 790), (942, 872), (882, 800), (914, 758), (908, 700), (948, 656)],
    "fluegel_l": [(1300, 540), (1345, 546), (1378, 596), (1432, 604), (1434, 700), (1424, 780), (1444, 895), (1385, 850), (1322, 770), (1286, 640)],
    "fluegel_r": [(1484, 490), (1550, 522), (1604, 670), (1622, 852), (1566, 806), (1516, 706), (1440, 660), (1424, 604), (1474, 566)]}
VOLL = {"lot": [(928, 754), (964, 793), (942, 858), (896, 801)], "mantel": [(1040, 640), (1124, 642), (1146, 704), (1096, 712), (1064, 690), (1046, 706), (1016, 698)], "rock": [(262, 366), (354, 380), (350, 440), (322, 420), (290, 460), (262, 462)]}
KOERPER = [(1340, 552), (1362, 505), (1418, 503), (1446, 520), (1446, 556), (1432, 584), (1482, 592), (1508, 655), (1500, 740), (1335, 740), (1320, 690), (1345, 610), (1372, 588), (1348, 575)]      # Pirmin von hinten, bis zum Guertel
AUGE, PATCH = (933, 1252), (120, 90)      # das Auge im Abgrund
def flaeche(p): m = np.zeros((H, B), np.uint8); cv2.fillPoly(m, [np.round(np.array(p) * 8).astype(np.int32)], 1, shift=4); return m      # doppelte Groesse, vier Nachkommastellen
def ruhig(o):
    """Bringt titel_ruhig genau auf das gemalte Bild (es ist um Bruchteile eines Bildpunkts verschoben)"""
    q = cv2.resize(lies(ROH / "gemini/belohnung/titel_ruhig.jpeg"), (B, H), interpolation=cv2.INTER_AREA); s = cv2.SIFT_create(4000); (k1, d1), (k2, d2) = [s.detectAndCompute(cv2.cvtColor(i, cv2.COLOR_BGR2GRAY), None) for i in (o, q)]
    m = [a for a, b in cv2.BFMatcher().knnMatch(d1, d2, k=2) if a.distance < .7 * b.distance]; t, _ = cv2.estimateAffine2D(np.float32([k1[i.queryIdx].pt for i in m]), np.float32([k2[i.trainIdx].pt for i in m]), ransacReprojThreshold=1.5)
    return cv2.warpAffine(q, t, (B, H), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)
def haupt():
    bild = lies(ROH / "gemini/belohnung/titel_b.jpeg"); o = bild[Y0:Y0 + H, X0:X0 + B]; q = ruhig(o); of, qf = o.astype(np.float32), q.astype(np.float32)
    d = np.abs(cv2.GaussianBlur(of, (0, 0), .7) - cv2.GaussianBlur(qf, (0, 0), .7)).max(2); ton = cv2.cvtColor(o, cv2.COLOR_BGR2HSV); gold = (ton[..., 0] > 9) & (ton[..., 0] < 32) & (ton[..., 1] > 110) & (ton[..., 2] > 90); weg = np.zeros((H, B), np.uint8); teile = {}
    for n, p in TEILE.items():
        f = flaeche(p); sicher = (d > 34) & (f > 0); m = np.full((H, B), cv2.GC_BGD, np.uint8); m[(f > 0) & (d > 8)] = cv2.GC_PR_BGD; m[(f > 0) & (d > 20)] = cv2.GC_PR_FGD
        if n in VOLL: m[flaeche(VOLL[n]) > 0] = cv2.GC_FGD
        if n in ("lot", "fluegel_l", "fluegel_r"): m[(f > 0) & gold & (d > 9)] = cv2.GC_FGD
        elif n == "mantel": m[(f > 0) & (d > 9) & (ton[..., 0] > 98) & (ton[..., 0] < 125) & (ton[..., 1] > 130)] = cv2.GC_FGD
        elif n == "schal": m[(f > 0) & sicher & (((ton[..., 0] < 9) | (ton[..., 0] > 172)) & (ton[..., 1] > 140) | (ton[..., 1] < 60) & (ton[..., 2] > 120))] = cv2.GC_FGD
        else: m[(f > 0) & (d > 10) & (ton[..., 0] > 84) & (ton[..., 0] < 108) & (ton[..., 1] > 70)] = cv2.GC_FGD
        cv2.grabCut(o, m, None, np.zeros((1, 65)), np.zeros((1, 65)), 4, cv2.GC_INIT_WITH_MASK); m = ((m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)).astype(np.uint8); k, l, st, _ = cv2.connectedComponentsWithStats(m)
        for i in range(1, k):
            if st[i, 4] < (10 if n == "lot" else 60): m[l == i] = 0
        if n != "lot":      # kleine Loecher im Inneren schliessen
            k, l, st, _ = cv2.connectedComponentsWithStats(1 - m, connectivity=4)
            for i in range(1, k):
                if st[i, 4] < (80 if n == "mantel" else 25): m[l == i] = 1
        teile[n] = m; weg |= m
    rauch = np.zeros((H, B), np.float32); f = flaeche([(312, 0), (600, 0), (680, 90), (704, 262), (672, 268), (640, 274), (600, 268), (520, 220), (400, 225), (376, 150), (366, 82), (312, 60)]).astype(np.float32); rauch = np.clip((cv2.GaussianBlur(d, (0, 0), 1) - 5) / 62, 0, 1) * cv2.GaussianBlur(f, (0, 0), 2)
    def ab(n, a, c, luft=16):      # ringsum Luft, damit beim Wehen nichts abgeschnitten wird
        ys, xs = np.where(a > .02); y0, y1, x0, x1 = ys.min() - luft, ys.max() + luft, xs.min() - luft, xs.max() + luft; schreib(W / f"kunst/titel/{n}.png", cv2.copyMakeBorder(np.dstack([c, a * 255]), 32, 32, 32, 32, cv2.BORDER_CONSTANT)[y0 + 32:y1 + 32, x0 + 32:x1 + 32].clip(0, 255).astype(np.uint8)); print(f'"{n}": Vector2({X0 + x0}, {Y0 + y0}), {x1 - x0} x {y1 - y0}')
    for n, m in teile.items():
        a = np.clip(cv2.GaussianBlur(m.astype(np.float32), (0, 0), .8) * 1.5 - .25, 0, 1); kern = cv2.erode(m, np.ones((3, 3), np.uint8)).astype(np.float32); fuell = cv2.GaussianBlur(of * kern[..., None], (0, 0), 2) / np.maximum(cv2.GaussianBlur(kern, (0, 0), 2), 1e-3)[..., None]; s = np.clip(cv2.GaussianBlur(kern, (0, 0), .8), 0, 1)[..., None]
        ab(n, a, np.where(kern[..., None] > 0, of, of * s + np.where(cv2.GaussianBlur(kern, (0, 0), 2)[..., None] > .02, fuell, of) * (1 - s)))
    m = np.full((H, B), cv2.GC_BGD, np.uint8); f = flaeche(KOERPER); m[f > 0] = cv2.GC_PR_FGD; m[cv2.erode(f, np.ones((9, 9), np.uint8)) > 0] = cv2.GC_FGD; cv2.grabCut(q, m, None, np.zeros((1, 65)), np.zeros((1, 65)), 4, cv2.GC_INIT_WITH_MASK)
    ab("pirmin", np.clip(cv2.GaussianBlur(((m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)).astype(np.float32), (0, 0), .8) * 1.5 - .25, 0, 1), qf, 2)
    c = np.where(rauch[..., None] > .06, (of - qf * (1 - rauch[..., None])) / np.maximum(rauch, .06)[..., None], of); ab("rauch", rauch, c)
    w = np.maximum(cv2.GaussianBlur(cv2.dilate(weg, np.ones((9, 9), np.uint8)).astype(np.float32), (0, 0), 1.5), np.clip(cv2.GaussianBlur(cv2.dilate((rauch > .02).astype(np.uint8), np.ones((9, 9), np.uint8)).astype(np.float32), (0, 0), 3), 0, 1)); w = np.clip(w * 1.3, 0, 1); w *= np.clip(np.arange(H) / 14., 0, 1)[:, None]
    neu =  (of * (1 - w[..., None]) + qf * w[..., None]).clip(0, 255).astype(np.uint8); ex, ey = AUGE[0] - X0, AUGE[1] - Y0; loch = np.zeros((H, B), np.uint8); cv2.ellipse(loch, (ex, ey), (11, 14), 0, 0, 360, 1, -1); neu = cv2.inpaint(neu, loch, 5, cv2.INPAINT_TELEA)      # die Pupille zeichnet das Spiel
    pw, ph = PATCH; schreib(W / "kunst/titel/auge.png", neu[ey - ph // 2:ey + ph // 2, ex - pw // 2:ex + pw // 2]); bild[Y0:Y0 + H, X0:X0 + B] = neu; cv2.imencode(".jpg", bild, [cv2.IMWRITE_JPEG_QUALITY, 90])[1].tofile(str(W / "kunst/ort/titel.jpg"))
if __name__ == "__main__": haupt()
