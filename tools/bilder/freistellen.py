"""Stellt gemalte Figuren frei und legt sie verkleinert nach kunst/figur/: python tools/bilder/freistellen.py <bild>=<name>[:<hoehe>] ...
Ein ~ hinter dem Namen entfernt zusaetzlich einen gemalten hellen Lichthof im unteren rechten Viertel, sonst steht hof fuer den Ausschnitt (links, oben, rechts, unten als Anteil), in dem einer liegt. Ein + hinter dem Namen ist fuer Marthe: helle Papierreste in Schal und Rock fallen weg, und der Schal glueht nicht mit. Zu jeder Figur entsteht eine Glutkarte (name_glut.png): dort leuchtet spaeter pulsierend, was im Bild glueht."""
import sys
from pathlib import Path
import cv2
import numpy as np
W = Path(__file__).resolve().parents[2]; Z = W / "kunst/figur"
ROH = W / "art_raw" if (W / "art_raw/gemini").exists() else W.parents[2] / "art_raw"      # die Rohbilder liegen nur im Hauptordner, nicht im Worktree
def lies(p): return cv2.imdecode(np.fromfile(str(p), np.uint8), cv2.IMREAD_COLOR)
def schreib(p, a): Path(p).parent.mkdir(parents=True, exist_ok=True); cv2.imencode(".png", a, [cv2.IMWRITE_PNG_COMPRESSION, 9])[1].tofile(str(p))
def reste(im, f):
    """Kleine helle Papierflecken zwischen den Falten: grau, hell, unten im Rock oder ganz links im Schal (nicht am Haar)"""
    lab = cv2.cvtColor(im.astype(np.float32) / 255, cv2.COLOR_BGR2LAB); ys, xs = np.where(f > 0); y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max(); y, x = np.mgrid[:im.shape[0], :im.shape[1]]
    wo = ((y > y0 + .5 * (y1 - y0)) | (x < x0 + .285 * (x1 - x0))) & (y < y0 + .82 * (y1 - y0)); m = (wo & (lab[..., 0] > 83) & (np.hypot(lab[..., 1], lab[..., 2]) < 8)).astype(np.uint8)
    hammer = (x > x0 + .7 * (x1 - x0)) | ((x < x0 + .285 * (x1 - x0)) & (y > y0 + .26 * (y1 - y0)) & (y < y0 + .5 * (y1 - y0))); m[hammer] = 0; return np.where(cv2.dilate(m, np.ones((7, 7), np.uint8)) > 0, 0, f).astype(np.uint8)
def maske(im, hof=False):
    """Alles, was vom Rand aus ueber glatten Grund erreichbar ist, faellt weg. Eingeschlossene Loecher mit Grundfarbe ebenso."""
    lab = cv2.cvtColor(im.astype(np.float32) / 255, cv2.COLOR_BGR2LAB); h, b = im.shape[:2]
    # Der Grund ist nicht ganz gleichmaessig: aus dem Rand eine sanfte Flaeche schaetzen
    y, x = np.mgrid[:h, :b].astype(np.float32); x = x / b - .5; y = y / h - .5; r = np.zeros((h, b), bool); k = max(h // 40, 8); r[:k] = r[-k:] = True; r[:, :k] = r[:, -k:] = True
    A = np.stack([np.ones_like(x), x, y, x * x, y * y, x * y], -1); grund = np.zeros_like(lab)
    for i in range(3):
        m = r.copy()
        for _ in range(3): c = np.linalg.lstsq(A[m], lab[..., i][m], rcond=None)[0]; f = A @ c; m = r & (abs(lab[..., i] - f) < 6)
        grund[..., i] = f
    d = np.linalg.norm((cv2.GaussianBlur(lab, (0, 0), 1.0) - grund) * np.array([.8, 1.3, 1.3], np.float32), axis=2)
    frei = d < 7.5
    if hof is True: hof = (.45, .7, 1, 1)
    if hof: frei |= (lab[..., 0] > grund[..., 0] - 9) & (np.hypot(lab[..., 1], lab[..., 2]) < 38) & (x + .5 > hof[0]) & (y + .5 > hof[1]) & (x + .5 < hof[2]) & (y + .5 < hof[3])
    frei = frei.astype(np.uint8); n, l, st, _ = cv2.connectedComponentsWithStats(frei, connectivity=4); rand = set(np.unique(np.concatenate([l[0], l[-1], l[:, 0], l[:, -1]])))
    weg = np.zeros((h, b), np.uint8)
    for i in range(1, n):
        if frei[l == i][0] and (i in rand or (st[i, 4] > 40 and d[l == i].mean() < (4.2 if st[i, 4] > h * b * .00025 else 3.4))): weg[l == i] = 1
    f = 1 - cv2.morphologyEx(weg, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats(f, connectivity=8)
    for i in range(1, n):
        if st[i, 4] < h * b * .0004: f[l == i] = 0
    return f, d
def frei(im, hof=False, heldin=False, ohne=None):
    f, d = (ohne or maske)(im, hof); f = reste(im, f) if heldin else f; innen = cv2.erode(f, np.ones((3, 3), np.uint8)); a = cv2.GaussianBlur(innen.astype(np.float32), (0, 0), 1.3); a = np.clip((a - .25) / .6, 0, 1)
    # Randfarben kommen aus dem Inneren, sonst bleibt ein heller Saum vom Papier
    kern = cv2.erode(f, np.ones((7, 7), np.uint8)); w = kern.astype(np.float32); c = im.astype(np.float32) * w[..., None]
    fuell = cv2.GaussianBlur(c, (0, 0), 5) / np.maximum(cv2.GaussianBlur(w, (0, 0), 5), 1e-3)[..., None]; saum = np.clip(cv2.GaussianBlur((kern == 0).astype(np.float32), (0, 0), 1.2), 0, 1)[..., None]
    return np.clip(im * (1 - saum) + fuell * saum, 0, 255), a
def stoff(im):
    """Grosse zusammenhaengende rote und orange Flaechen, also der Schal. Risse sind dafuer zu schmal"""
    hsv = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_BGR2HSV); k = im.shape[0] // 45; m = (((hsv[..., 0] < 22) | (hsv[..., 0] > 168)) & (hsv[..., 1] > 125) & (hsv[..., 2] > 95)).astype(np.uint8)
    e = lambda n: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n | 1, n | 1)); return cv2.dilate(cv2.morphologyEx(m, cv2.MORPH_OPEN, e(k)), e(k))
def glut(im, ohne=None):
    """Glut ist hell, satt und gelb bis orange. Um jeden sicheren Kern herum gilt eine lockerere Schwelle, damit auch die roten Raender der Risse leuchten. Der Schal hat keinen Kern und bleibt draussen."""
    hsv = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.float32); t, s, v = hsv[..., 0], hsv[..., 1] / 255, hsv[..., 2] / 255
    kern = ((s > .74) & (v > .88) & (t > 11) & (t < 32)).astype(np.uint8); n, l, st, _ = cv2.connectedComponentsWithStats(kern, connectivity=8); gut = st[:, 4] > 45; gut[0] = False; kern = gut[l].astype(np.uint8); kern = kern if ohne is None else np.where(ohne > 0, 0, kern).astype(np.uint8)
    nah = cv2.dilate(kern, np.ones((31, 31), np.uint8)); g = np.maximum(kern, nah * ((s > .62) & (v > .68) & (t < 34))).astype(np.float32); g = g if ohne is None else g * (ohne == 0); return np.clip(cv2.GaussianBlur(g, (0, 0), 2.0) * .8 + cv2.GaussianBlur(g, (0, 0), 14) * .7, 0, 1)
def los(q):
    datei, n = q.rsplit("=", 1); n, _, hoch = n.partition(":"); bild(lies(datei), n.rstrip("~+"), int(hoch or 900), n.endswith("~"), n.endswith("+"))
def bild(im, n, hoch=900, hof=False, heldin=False):
    c, a = frei(im, hof, heldin); g = glut(im, stoff(im) if heldin else None) * a
    ys, xs = np.where(a > .1); p = 12; y0, y1, x0, x1 = max(ys.min() - p, 0), ys.max() + p, max(xs.min() - p, 0), xs.max() + p; c, a, g = c[y0:y1, x0:x1], a[y0:y1, x0:x1], g[y0:y1, x0:x1]
    s = hoch / c.shape[0]; gr = (round(c.shape[1] * s), hoch); pm = cv2.resize(np.dstack([c * a[..., None], a * 255]), gr, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3)
    schreib(Z / f"{n}.png", np.clip(np.dstack([pm[..., :3] / al, pm[..., 3:]]), 0, 255).astype(np.uint8)); schreib(Z / f"{n}_glut.png", np.clip(cv2.resize(g, (gr[0] // 2, gr[1] // 2), interpolation=cv2.INTER_AREA) * 255, 0, 255).astype(np.uint8)); print(n, gr, f"Glut {g.mean():.3f}")
if __name__ == "__main__":
    for q in sys.argv[1:]: los(q)
