"""Zerlegt die Gegnerboegen (2 x 2 oder nebeneinander) und stellt jede Figur frei: python tools/bilder/gegner.py <Nummer> ...
Die Schnitte liegen dort, wo zwischen den Figuren am wenigsten gemalt ist, nicht stur in der Mitte."""
import sys
import cv2
import numpy as np
from freistellen import W, bild, lies, maske
G = W / "art_raw/gemini/gegner"
BOGEN = {1: "leerer_kittel lorenspinne sporenpilz laternenwicht", 2: "briefschwarm schutzmann waeschegeist kehrmaennchen", 3: "schluesselhund droschke haustuer gasmann", 4: "uhrmann dachkatze leuchtqualle ankerkrebs",
    5: "glockenfisch treibholzmann netzfrau flaschengeist", 6: "rohrmuraene igel matrose moewe", 7: "hauskrabbe fangarm fallstern wolkenschaf", 8: "papierdrachen wetterhahn mondmotte regenmacher",
    9: "kraehe blitzgaenger himmelstraeger windsbraut", 10: "reifkind nachtwaechter drehorgel karussell", 11: "leuchtturm galionsfigur taucher gewitter", 12: "halbmond vogelscheuche",
    13: "mundloch turmuhr", 14: "buergermeister letzte_bahn", 15: "krake heimkehr", 16: "wal sonne", 17: "himmelsschmied klopferin"}
HOF = {"glockenfisch": (0, 0, .5, .75), "droschke": (0, 0, .5, .6), "kraehe": (0, .2, .5, .9), "mundloch": (0, 0, 1, .45), "heimkehr": (.5, .2, 1, .8), "letzte_bahn": (0, 0, .4, .8), "klopferin": (0, 0, .5, .6)}
def luecke(f, achse):
    """Mitte der leersten Stelle im mittleren Fuenftel"""
    s = f.sum(axis=achse).astype(float); n = len(s); a, b = int(n * .38), int(n * .62); s = np.convolve(s, np.ones(9) / 9, "same")[a:b]; g = np.where(s <= s.min() + 1)[0]; return a + int(g[np.argmin(abs(g - (b - a) / 2))])
# Der gluehende Hammer verlaeuft ohne Kante in seinen Lichthof: Umriss von Hand, bezogen auf 1200 Punkte Bildbreite
HAMMER = [[(212, 66), (252, 40), (286, 42), (291, 52), (299, 78), (309, 82), (309, 101), (304, 106), (313, 112), (311, 136), (278, 165), (240, 154), (234, 124), (216, 136), (205, 112), (236, 102), (228, 84)], [(158, 146), (112, 163), (88, 170), (90, 190), (110, 196), (124, 188), (166, 172)]]
def hammer(im):
    k = im.shape[1] / 1200; m = np.zeros(im.shape[:2], np.uint8)
    for q in HAMMER: cv2.fillPoly(m, [np.round(np.array(q) * k).astype(np.int32)], 1)
    hell = im.astype(float).max(axis=2) > 175; y, x = np.mgrid[:im.shape[0], :im.shape[1]]; im[(m == 0) & hell & (y < 215 * k) & (x < 345 * k) & ~((y > 172 * k) & (x > 300 * k))] = np.median(im[:40].reshape(-1, 3), axis=0)
def zerlege(nr):
    im = lies(G / f"gegner_{nr}.jpeg"); nr == 17 and hammer(im); f, _ = maske(im); n = BOGEN[nr].split(); hoch = 1000 if nr > 11 else 760; teile = []
    zeilen = [(0, luecke(f, 1)), (luecke(f, 1), im.shape[0])] if len(n) == 4 else [(0, im.shape[0])]
    for y0, y1 in zeilen: x = luecke(f[y0:y1], 0); teile += [(y0, y1, 0, x), (y0, y1, x, im.shape[1])]
    for k, (y0, y1, x0, x1) in zip(n, teile): bild(im[y0:y1, x0:x1], k, hoch, HOF.get(k, False))
if __name__ == "__main__":
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(4) as p: list(p.map(zerlege, map(int, sys.argv[1:])))
