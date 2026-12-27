"""Bereitet die gemalten Orte, Funde und Wegzeichen auf: python tools/bilder/welt.py orte|funde|zeichen|odilie ..."""
import sys
import cv2
import numpy as np
import bogen
from freistellen import W, lies, frei, los
G = W / "art_raw/gemini/welt"
ORTE = {"plan": 1500, "kaue": 1920, "troedler": 1920, "rast": 1920, "geaeder": 1600, "buch": 1920, "wende": 1920, "waechter": 1920}
FUNDE = {"a": "schmiede spieltisch singendes_loch waage", "b": "wasser vogel briefkasten kind", "c": "markentafel tausch draisine schlafender"}
WEG = "kampf brocken fuellort truhe troedler fund waechter dunkel abstieg geaeder buch faehrten sammlung erz reden zahnrad".split()
def jpg(p, im, q=88): p.parent.mkdir(parents=True, exist_ok=True); cv2.imencode(".jpg", im, [cv2.IMWRITE_JPEG_QUALITY, q])[1].tofile(str(p))
def orte():
    for n, b in ORTE.items():
        f = G / f"{n}.jpeg"
        if f.exists(): im = lies(f); jpg(W / f"kunst/ort/{n}.jpg", cv2.resize(im, (b, round(im.shape[0] * b / im.shape[1])), interpolation=cv2.INTER_AREA))
def funde():
    for b, namen in FUNDE.items():
        im = lies(G / f"funde_{b}.jpeg"); lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(int); weiss = ((lab[..., 0] > 225) & (abs(lab[..., 1] - 128) < 7) & (abs(lab[..., 2] - 128) < 9)).astype(np.uint8)
        n, _, st, mi = cv2.connectedComponentsWithStats(cv2.morphologyEx(1 - weiss, cv2.MORPH_OPEN, np.ones((41, 41), np.uint8))); f = [i for i in range(1, n) if st[i, 4] > im.size / 3 * .1]; assert len(f) == 4, f"Bogen {b}: {len(f)} statt 4"
        f.sort(key=lambda i: (mi[i][1] > im.shape[0] / 2, mi[i][0]))
        for k, i in zip(namen.split(), f): x, y, w, h, _ = st[i]; jpg(W / f"kunst/fund/{k}.jpg", cv2.resize(im[y + 8:y + h - 8, x + 8:x + w - 8], (1000, round(1000 * (h - 16) / (w - 16))), interpolation=cv2.INTER_AREA), 90)
def zeichen():
    bogen.zelle(G / "zeichen_weg.jpeg", WEG, 4, "weg", 176)
def odilie():
    """Der gemalte Lichthof um ihre Laterne ist heller als das Papier und muss vor dem Freistellen weg"""
    im = lies(G / "odilie.jpeg"); lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(float); h, b = im.shape[:2]; y, x = np.mgrid[:h, :b]; farb = np.hypot(lab[..., 1] - 128, lab[..., 2] - 128)
    m = ((lab[..., 0] > 205) & (farb < 24) & (x > b * .62) & (y > h * .22) & (y < h * .62)).astype(np.uint8); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); im[m > 0] = np.median(im[:40].reshape(-1, 3), axis=0)
    t = G / "odilie_ohne_hof.png"; cv2.imencode(".png", im)[1].tofile(str(t)); los(f"{t}=odilie:900"); t.unlink()
if __name__ == "__main__":
    for a in sys.argv[1:]: {"orte": orte, "funde": funde, "zeichen": zeichen, "odilie": odilie}[a]()
