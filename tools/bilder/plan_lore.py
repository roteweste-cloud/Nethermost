"""Schneidet die Lore aus dem Grubenplan, damit sie im Spiel rollen kann (ansicht/plan_leben.gd). Einmal auf das unberuehrte Bild anwenden:
python tools/bilder/plan_lore.py <plan_original.jpg> kunst/ort/plan.jpg kunst/ort/plan_lore.png"""
import sys, cv2, numpy as np
a = cv2.imread(sys.argv[1]); X, Y = 1200, 1010
UMRISS = [(678,428),(900,393),(1012,458),(980,592),(976,630),(940,650),(905,632),(903,612),(832,612),(826,640),(795,654),(765,638),(758,606),(735,606),(705,597),(698,572),(712,558)]
p = np.array([[x / 5 + X, y / 5 + Y] for x, y in UMRISS])
def maske(q, w):
    m = np.zeros((a.shape[0] * 4 // 4, a.shape[1]), np.uint8); cv2.fillPoly(m, [np.round(q * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    return cv2.dilate(m, np.ones((w, w), np.uint8)) if w else m
eng = maske(p, 0); r = 6; x0, y0 = np.floor(p.min(0)).astype(int) - r; x1, y1 = np.ceil(p.max(0)).astype(int) + r
s = np.dstack([a, eng])[y0:y1, x0:x1]; cv2.imwrite(sys.argv[3], s)
weit = maske(p, 7); leer = cv2.inpaint(a, weit, 5, cv2.INPAINT_TELEA)
gleis = Y + 118      # ab hier Schienen: von weiter rechts geholt, statt sie zu erfinden
f = cv2.GaussianBlur(weit, (5, 5), 0)[..., None] / 255.0; f[:gleis] = 0
g = cv2.GaussianBlur(weit, (9, 9), 0)[..., None] / 255.0; g[:gleis - 16] = 0; g[gleis:] = 0      # der Boden dahinter kommt von links
leer = (leer * (1 - g) + np.roll(a, 74, axis=1) * g).astype(np.uint8); quelle = np.roll(a, -66, axis=1); leer = (leer * (1 - f) + quelle * f).astype(np.uint8)
cv2.imwrite(sys.argv[2], leer, [cv2.IMWRITE_JPEG_QUALITY, 93]); print("Lore bei", x0, y0, "Groesse", x1 - x0, y1 - y0)
