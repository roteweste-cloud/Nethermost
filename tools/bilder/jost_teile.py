"""Zerlegt Josts drei Kampfbilder je Brandstufe in bewegliche Teile samt Bewegungskarten: python tools/bilder/jost_teile.py
Schreibt kunst/regung/jost_<teil>[_2|_3].png und die Lage der Ausschnitte nach ansicht/held/jost_lage.gd.
Je Teil <name>.png und <name>_maske.png (R = Tuch, G = Bart und Haar, B = Glut). Nichts wird neu gezeichnet: verdeckte Stellen kommen aus dem Nachbarstueck desselben Bilds."""
import sys, json, pathlib
import cv2
import numpy as np
W = pathlib.Path(__file__).resolve().parents[2]; Z = W / "kunst/regung"; LAGE = {}; STUFE = ""
def lies(n, art=cv2.IMREAD_UNCHANGED): return cv2.imdecode(np.fromfile(str(W / f"kunst/figur/{n}.png"), np.uint8), art)
def schreib(p, i): cv2.imencode(".png", i)[1].tofile(str(p))
def fl(g, *ps):
    m = np.zeros(g, np.uint8)
    for p in ps: cv2.fillPoly(m, [np.round(np.array(p) * 16.0).astype(np.int32)], 255, cv2.LINE_AA, shift=4)
    return m.astype(np.float32) / 255
def gl(g, *ks):      # weiche Ellipsen: Mitte, Halbmesser, Staerke
    y, x = np.mgrid[0:g[0], 0:g[1]].astype(np.float32); m = np.zeros(g, np.float32)
    for cx, cy, rx, ry, s in ks: m = np.maximum(m, s * np.clip(1 - ((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2, 0, 1))
    return m
def ab(n, rgba, glut, tuch=None, haar=None):
    g = rgba.shape[:2]; o = np.zeros(g, np.float32); a = rgba[..., 3:4] / 255
    # Farbe unter die durchsichtigen Raender ziehen, sonst entsteht beim Skalieren ein dunkler Saum
    fest = (a[..., 0] > .9).astype(np.uint8); nah = cv2.GaussianBlur(fest.astype(np.float32), (0, 0), 3)[..., None]; f = cv2.GaussianBlur(rgba[..., :3] * fest[..., None], (0, 0), 3) / np.maximum(nah, 1e-3)
    rgb = np.where((a < .05) & (nah > .01), f, rgba[..., :3]); y, x = np.where(rgba[..., 3] > 2); r = 24 if n in ("rauch_s", "bahn") else 6
    x0, y0, x1, y1 = max(x.min() - r, 0) // 4 * 4, max(y.min() - r, 0) // 4 * 4, min(x.max() + r, g[1]), min(y.max() + r, g[0]); aus = np.s_[y0:y1, x0:x1]; LAGE[n + STUFE] = (int(x0), int(y0), int(x1 - x0), int(y1 - y0))
    schreib(Z / f"jost_{n}{STUFE}.png", np.dstack([rgb, rgba[..., 3]])[aus].clip(0, 255).astype(np.uint8)); m = (np.dstack([glut * a[..., 0], o if haar is None else haar, o if tuch is None else tuch])[aus] * 255).clip(0, 255).astype(np.uint8)
    schreib(Z / f"jost_{n}{STUFE}_maske.png", cv2.resize(m, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA))
def nimm(i, m): r = i.copy(); r[..., 3] *= m; return r
def qualm(i, m):      # nur Rauch: weder die dunklen Rohrraender noch Feuerschweif
    dunkel = ((i[..., :3].max(2) < 105) & (i[..., 3] > 90)).astype(np.uint8); warm = ((i[..., 2] - i[..., 0] > 18) & (np.mgrid[0:i.shape[0], 0:i.shape[1]][0] < 130)).astype(np.uint8)
    weg = cv2.dilate(dunkel | warm, np.ones((5, 5), np.uint8)); return nimm(i, m * (1 - weg))
def lade(n): n += STUFE; i = lies(n).astype(np.float32); g = cv2.resize(lies(n + "_glut", cv2.IMREAD_GRAYSCALE), (i.shape[1], 1000), interpolation=cv2.INTER_LINEAR).astype(np.float32) / 255; return i, g, i.shape[:2]
def schaft(i, teil, von, bis, d, je, halb):
    """Fuellt den verdeckten Schaft zwischen von und bis mit dem sichtbaren Stueck, das um je weiter entlang der Achse liegt"""
    von, bis = np.array(von, float), np.array(bis, float); d = np.array(d, float) / np.hypot(*d); y, x = np.mgrid[0:i.shape[0], 0:i.shape[1]].astype(np.float32); s = (x - von[0]) * d[0] + (y - von[1]) * d[1]; q = -(x - von[0]) * d[1] + (y - von[1]) * d[0]
    lang = np.hypot(*(bis - von)); zone = (s > -2) & (s < lang + 2) & (np.abs(q) < halb); quelle = cv2.remap(i, (x + d[0] * je).astype(np.float32), (y + d[1] * je).astype(np.float32), cv2.INTER_LINEAR)
    a = (teil[..., 3:4] / 255); neu = np.where(zone[..., None], quelle, 0); u = a * teil[..., :3] + (1 - a) * neu[..., :3] * neu[..., 3:] / 255; al = a + (1 - a) * neu[..., 3:] / 255
    return np.dstack([u / np.maximum(al, 1e-3), al * 255])

def zerlege():
    # ---------- Stand ----------
    i, gl_, g = lade("jost")
    rauch = fl(g, [(430, 0), (810, 0), (810, 340), (594, 340), (589, 313), (579, 311), (573, 318), (571, 306), (556, 306), (548, 345), (517, 347), (511, 345), (498, 345), (495, 354), (488, 346), (479, 352), (430, 352)])
    schild = fl(g, [(531, 479), (557, 460), (598, 438), (624, 429), (657, 425), (694, 429), (735, 448), (810, 880), (810, 1000), (612, 1000), (607, 960), (590, 850), (572, 737), (563, 680), (555, 630), (547, 583), (540, 540)])
    arm_ganz = fl(g, [(90, 340), (185, 340), (214, 420), (232, 462), (236, 507), (257, 507), (260, 515), (320, 512), (312, 540), (301, 562), (286, 562), (90, 562)])
    hand = fl(g, [(184, 383), (177, 375), (167, 367), (150, 373), (120, 395), (118, 412), (126, 422), (137, 429), (141, 434), (137, 438), (137, 455), (215, 455), (206, 425), (204, 405), (197, 390)])
    axt = fl(g, [(0, 540), (0, 400), (125, 419), (137, 429), (141, 434), (136, 438), (60, 520)], [(182, 382), (190, 390), (199, 391), (300, 330), (440, 310), (440, 120), (230, 120), (230, 330)])
    arm = arm_ganz * (1 - np.clip(axt - hand, 0, 1)); axt = axt * (1 - hand)
    rand = schaft(i, nimm(i, axt), (122, 434), (202, 374), (245, -190), 62, 9.5)
    ab("axt_s", rand, gl_)
    ab("arm_s", nimm(i, arm), gl_)
    ab("rauch_s", qualm(i, rauch), gl_ * 0)
    ab("schild", nimm(i, cv2.dilate(schild, np.ones((3, 3), np.uint8))), gl_); satt = cv2.dilate(schild, np.ones((13, 13), np.uint8))
    stumpf = gl(g, (292, 512, 62, 62, 4)).clip(0, 1); schulter = fl(g, [(228, 470), (262, 440), (330, 430), (362, 432), (350, 452), (341, 470), (336, 512), (262, 517), (258, 508), (236, 508)])
    ab("schulter", nimm(i, schulter), gl_ * 0)
    leib = nimm(i, (1 - rauch) * (1 - satt) * (1 - arm_ganz * (1 - stumpf)) * (1 - axt) * (1 - hand))
    leib[:, :150, 3] *= (np.mgrid[0:1000, 0:150][0] > 600)
    # hinter dem Schild geht der Leib ein Stueck weiter: Farbe und Umriss waagerecht fortgesetzt
    voll = satt > .02; kante = leib[..., 3] > 200; y, x = np.mgrid[0:1000, 0:g[1]]; links = np.where(kante, x, -1); links = np.maximum.accumulate(links, axis=1); d = x - links; zu = voll & (links > 0) & (d < 60) & (y > 474 + d * .55) & ~((y > 690) & (y < 925))
    q = np.clip(links - 3 - d, 0, None); f = leib[..., :3][y, q]; f = cv2.GaussianBlur(f, (0, 0), 1.5); leib[zu, :3] = f[zu]; leib[zu, 3] = 255
    yy, xx = y.astype(np.float32), x.astype(np.float32)
    tuch = np.maximum(np.clip((345 - xx) / 190, 0, 1) * np.clip((yy - 690) / 25, 0, 1) * (yy < 812) * (yy < 1000 - xx * .55 + 40), gl(g, (565, 765, 60, 60, .55)))
    tuch = np.maximum(tuch, np.clip((yy - 795) / 60, 0, 1) * (xx > 330) * (xx < 472) * (yy < 860) * .6); tuch = cv2.GaussianBlur(tuch, (0, 0), 5)
    haar = cv2.GaussianBlur(np.maximum(gl(g, (405, 365, 75, 45, .9), (365, 415, 28, 45, .7)), gl(g, (418, 545, 72, 62, 1.0))), (0, 0), 4)
    ab("leib", leib, gl_, tuch, haar)

    # ---------- Schlag ----------
    i, gl_, g = lade("jost_schlag"); b_, g_, r_ = [i[..., k] for k in range(3)]
    hand = fl(g, [(262, 612), (278, 614), (268, 620), (265, 628), (268, 638), (286, 640), (290, 665), (262, 675), (222, 677), (213, 668), (204, 655), (190, 560), (262, 560)])
    arm = fl(g, [(180, 490), (246, 490), (248, 515), (258, 538), (262, 539), (300, 526), (333, 518), (318, 548), (306, 580), (282, 583), (276, 596), (280, 614), (268, 620), (265, 628), (268, 639), (282, 640), (290, 665), (262, 677), (222, 677), (213, 668), (204, 655), (180, 600)])
    klinge = fl(g, [(690, 385), (738, 352), (755, 345), (748, 310), (727, 268), (735, 268), (790, 316), (806, 316), (815, 312), (896, 280), (862, 316), (832, 338), (818, 342), (817, 356), (830, 378), (846, 388), (872, 390), (895, 382), (920, 360), (912, 398), (900, 430), (912, 435), (888, 466), (845, 484), (800, 497), (720, 490), (766, 468), (780, 440), (784, 412), (776, 392), (758, 384), (735, 392), (704, 414)])
    vorn = fl(g, [(263, 624.5), (700, 388), (706, 401.5), (706, 411), (273, 645)], [(70, 760), (70, 680), (200, 652), (206, 656), (216, 672), (120, 760)])
    schildweg = 1 - fl(g, [(543, 479), (585, 452), (612, 441), (650, 427), (700, 430), (742, 450), (750, 480), (720, 492), (720, 700), (560, 700)])
    axt = np.maximum(vorn * schildweg, klinge) * (1 - hand)
    weiss = (np.minimum(np.minimum(b_, g_), r_) > 178) & (np.abs(b_ - r_) < 28); weiss = cv2.dilate(weiss.astype(np.uint8), np.ones((3, 3), np.uint8)) * fl(g, [(690, 390), (790, 385), (782, 470), (700, 480)])
    # der Schaft liegt vor der Brust und hinter dem Schild: ganz aus dem sauberen Stueck vor der Brust (170 bis 330 von der Hand) gelegt
    yy, xx = np.mgrid[0:1000, 0:g[1]].astype(np.float32); d = np.array([653, -357.]) / np.hypot(653, 357); s = (xx - 240) * d[0] + (yy - 645) * d[1]; q = -(xx - 240) * d[1] + (yy - 645) * d[0]
    s2 = 170 + 160 - np.abs((s - 170) % 320 - 160); q = q - np.clip(-s, 0, 60) / 60 * -2; q2 = np.clip(q, -6.5, 12.5); strich = cv2.remap(i, (240 + d[0] * s2 - d[1] * q2).astype(np.float32), (645 + d[1] * s2 + d[0] * q2).astype(np.float32), cv2.INTER_LINEAR)[..., :3]
    sa = np.clip(8 + q, 0, 1) * np.clip(14 - q, 0, 1) * ((s > -52) & (s < 524)); griff = nimm(i, (s < -48) * fl(g, [(70, 760), (70, 680), (200, 630), (230, 672), (120, 760)])); kopf = nimm(i, klinge * (1 - weiss))
    o_ = np.maximum(griff[..., 3], kopf[..., 3])[..., None] / 255; teil = np.dstack([i[..., :3] * o_ + strich * (1 - o_), np.maximum(o_[..., 0], sa) * 255])
    ab("axt_h", teil, gl_); ab("arm_h", nimm(i, arm), gl_)
    yy, xx = np.mgrid[0:1000, 0:g[1]].astype(np.float32); warm = cv2.GaussianBlur((np.clip((r_ - b_ - 25) / 40, 0, 1)), (0, 0), 1.2); oben = (yy < 345).astype(np.float32)
    bahn = np.where(yy < 95 + np.maximum(xx - 420, 0) * .1, 1, warm) * ((xx > 640) | (yy < 60 + np.clip(xx - 380, 0, 300) * .45) | (yy + (xx < 220) * 0 < 125 - xx * .32)) ; bahn *= (yy < 400) * (1 - klinge) * (1 - vorn) * (1 - fl(g, [(520, 180), (612, 180), (612, 360), (520, 360)]))
    bahn *= 1 - weiss
    ab("bahn", nimm(i, cv2.GaussianBlur(bahn.astype(np.float32), (0, 0), .8)), gl_)

    # ---------- Abwehr ----------
    i, gl_, g = lade("jost_abwehr"); yy, xx = np.mgrid[0:1000, 0:g[1]].astype(np.float32)
    arm = fl(g, [(195, 640), (200, 600), (275, 500), (300, 510), (330, 492), (332, 520), (352, 517), (355, 519), (406, 511), (395, 545), (385, 576), (376, 566), (372, 556), (345, 562), (337, 574), (324, 588), (295, 602), (280, 612), (279, 632), (255, 652), (240, 662), (222, 660), (212, 652), (234, 640), (238, 632), (234, 627), (212, 641)])
    ab("arm_w", nimm(i, arm), gl_)
    funke = cv2.GaussianBlur(((i[..., 2] > 165) & (i[..., 1] > 105) & (i[..., 2] - i[..., 0] > 60) & (xx > 760) & (yy > 505) & (yy < 640)).astype(np.float32), (0, 0), 1.2); ab("funke", nimm(i, funke), gl_)

for STUFE in ["", "_2", "_3"]: zerlege()
(W / "ansicht/held/jost_lage.gd").write_text("class_name Jostlage\n## Ausschnitt jedes Teils im 1000 hohen Bild, geschrieben von tools/bilder/jost_teile.py\nconst D := {" + ", ".join(f'"{k}": [{v[0]}, {v[1]}, {v[2]}, {v[3]}]' for k, v in LAGE.items()) + "}\n", encoding="utf8", newline="\n")
