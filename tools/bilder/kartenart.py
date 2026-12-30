"""Zeichnet die drei Zeichen der Kartenart nach kunst/karte/art_*.png: python tools/bilder/kartenart.py
Weisse Schattenrisse, ansicht/karte.gd faerbt sie. angriff = gekreuzte Hauer, handgriff = Hand, schicht = drei Lagen Gestein. Die Form allein muss reichen, auch ohne Farbe."""
import cv2
import numpy as np
from freistellen import W, schreib
N, F = 192, 8      # Groesse im Spiel, Feinheit beim Zeichnen
def leer(): return np.zeros((N * F, N * F), np.uint8)
def p(m, l, f=255): cv2.fillPoly(m, [np.round(np.array(l, float) * F * 16).astype(np.int32)], f, cv2.LINE_AA, 4)
def dreh(l, w): c, s = np.cos(w), np.sin(w); return [((x - 96) * c - (y - 96) * s + 96, (x - 96) * s + (y - 96) * c + 96) for x, y in l]
def rund(m, r): k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r * F + 1,) * 2); return cv2.morphologyEx(cv2.morphologyEx(m, cv2.MORPH_OPEN, k), cv2.MORPH_CLOSE, k)
def hauer(w, spiegel):
    stiel = [(89, 40), (103, 40), (105, 184), (87, 184)]; kopf = [(96, 20), (120, 23), (146, 36), (166, 62), (138, 51), (112, 46), (80, 46), (54, 51), (26, 62), (46, 36), (72, 23)]
    return [[(192 - x, y) for x, y in dreh(q, w)] if spiegel else dreh(q, w) for q in (stiel, kopf)]
def angriff():
    m = leer(); a, b = hauer(np.radians(42), True), hauer(np.radians(42), False)
    for q in a: p(m, q)
    frei = leer()      # der vordere Hauer trennt sich mit einer Luecke vom hinteren
    for q in b: p(frei, q)
    m[cv2.dilate(frei, np.ones((9 * F, 9 * F), np.uint8)) > 0] = 0; return np.maximum(m, frei)
def handgriff():
    m = leer()
    for x0, y0, x1, y1, d in [(60, 104, 50, 46, 21), (84, 98, 80, 26, 22), (109, 98, 112, 24, 22), (133, 106, 143, 44, 20), (72, 142, 28, 100, 22)]: cv2.line(m, (x0 * F, y0 * F), (x1 * F, y1 * F), 255, d * F, cv2.LINE_AA)
    p(m, [(50, 96), (143, 96), (146, 134), (130, 160), (124, 182), (76, 182), (70, 162), (50, 138)]); return m
def schicht():
    m = leer(); o = [(96, 18), (178, 58), (96, 98), (14, 58)]; p(m, o)
    for i in (1, 2): d = 38 * i; p(m, [(14, 58 + d), (38, 70 + d - 11), (96, 98 + d - 11), (154, 70 + d - 11), (178, 58 + d), (96, 98 + d)] if i else o)
    return m
for n, f in (("angriff", angriff), ("handgriff", handgriff), ("schicht", schicht)):
    a = cv2.resize(rund(f(), 1), (N, N), interpolation=cv2.INTER_AREA); schreib(W / f"kunst/karte/art_{n}.png", np.dstack([np.full((N, N, 3), 255, np.uint8), a]))
