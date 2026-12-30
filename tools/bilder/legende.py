"""Setzt die legendaeren Karten zusammen: python tools/bilder/legende.py [id ...|vogel]   (ohne Angabe alle, deren Rohbild da ist)
Aus art_raw/gemini/karten/<id>.jpeg (Figur auf einfarbigem Grund, prompts_legenden.py) und einem Ort aus kunst/ort entstehen in kunst/karte:
  <id>_frei.png  freigestellte Figur auf der Flaeche der gesprengten Karte (832 x 1080 = 208 x 270 Einheiten), sie ragt oben ueber den Rahmen und laeuft unten hinter dem Namen aus
  <id>_ort.jpg   der dunkle Ort dahinter mit dem Schein der Ader (584 x 592)
  <id>.jpg       beides zusammen als gewoehnliches Kartenbild 480 x 340, fuer Schichten, Verlauf und offene Karten"""
import sys
from multiprocessing import Pool
import cv2
import numpy as np
from freistellen import W, ROH, lies, schreib, frei
Z = W / "kunst/karte"; F, M = 4, 26; B, H = 208 * F, 270 * F
RISSE, STUETZEN, STAUB, GLUT, MEILER, RAUCH, MASS, PEILUNG, FEST, SCHWARM, LOCK, KAEFIG, ALLES = "ff5a32", "8fe04a", "d25cf0", "ff9428", "ffb347", "8c8cff", "4aa8ff", "ffd25a", "ff5046", "ffd23c", "52f0c0", "f05a8c", "6fd6d6"
# id: Ort, Ausschnitt darin (Mitte x, Mitte y, Hoehe als Anteil), Schein, Figur: Mitte x, Oberkante, Breite oder Hoehe in Karteneinheiten, Kopf fuer das kleine Bild (Mitte y als Anteil der Figur, Hoehe als Anteil)
D = {
 "berg_bricht": ("waechter", .5, .42, .8, RISSE, 80, -16, 172, .30, .62), "kathedrale": ("alter_mann", .5, .4, .8, STUETZEN, 78, -20, 200, .42, .7), "grosser_atem": ("wesen_fuenfte", .5, .4, .8, STAUB, 78, -16, 172, .3, .62), "felsherz": ("schacht", .5, .4, .7, ALLES, 78, -14, 172, .3, .62),
 "alles_ins_feuer": ("wesen_muhme", .2, .4, .6, GLUT, 78, -18, 186, .4, .62), "ewiges_feuer": ("rast", .5, .4, .8, RAUCH, 78, -16, 172, .4, .62), "koehlerfest": ("unterhollern", .5, .4, .8, MEILER, 78, -18, 178, .3, .62), "blosse_haende": ("unterhollern_waechter", .5, .4, .8, ALLES, 78, -16, 190, .32, .6),
 "nullpunkt": ("himmel", .5, .4, .8, MASS, 78, -14, 168, .4, .62), "grosses_lot": ("himmel_waechter", .5, .4, .8, FEST, 78, -18, 174, .35, .62), "berg_im_kopf": ("geaeder", .5, .4, .8, PEILUNG, 78, -22, 186, .43, .66), "recht_behalten": ("meer", .5, .4, .8, ALLES, 78, -14, 172, .35, .62),
 "neunter_vogel": ("himmel", .15, .35, .6, SCHWARM, 78, -18, 178, .3, .62), "ueberall": ("meer_waechter", .5, .4, .8, LOCK, 78, -18, 172, .35, .62), "freiheit": ("wende", .5, .4, .8, KAEFIG, 78, -20, 190, .33, .66), "platz_fuer_alle": ("kaue", .5, .4, .7, ALLES, 78, -14, 172, .35, .62)}
def farbe(h): return np.array([int(h[i:i + 2], 16) for i in (4, 2, 0)], np.float32)
def klein(c, a, gr):
    """Verkleinert mit vormultiplizierter Deckung, sonst bleibt ein heller Saum"""
    pm = cv2.resize(np.dstack([c * a[..., None], a * 255]).astype(np.float32), gr, interpolation=cv2.INTER_AREA); al = np.maximum(pm[..., 3:] / 255, 1e-3); return np.clip(pm[..., :3] / al, 0, 255), np.clip(pm[..., 3] / 255, 0, 1)
# Heller Schein, den Gemini doch gemalt hat, faellt in diesem Ausschnitt weg (links, oben, rechts, unten als Anteil)
HOF = {"berg_im_kopf": (.36, .44, .64, .62)}
def figur(im, hof=False):
    """Freistellen, auch wenn Rauch oder Fluegel an den Bildrand stossen: Rundum kommt ein Streifen Grund dazu, und was abgeschnitten war, laeuft weich aus"""
    k = 60; h, b = im.shape[:2]; rand = np.concatenate([im[:k].reshape(-1, 3), im[-k:].reshape(-1, 3), im[:, :k].reshape(-1, 3), im[:, -k:].reshape(-1, 3)]).astype(np.float32); m = np.median(rand[np.abs(rand - np.median(rand, 0)).max(1) < 14], 0)
    g = cv2.copyMakeBorder(im, k, k, k, k, cv2.BORDER_CONSTANT, value=[float(v) for v in m]); c, a = frei(g, hof); c, a = c[k:-k, k:-k], a[k:-k, k:-k]; yy, xx = np.mgrid[:h, :b].astype(np.float32); o = np.ones_like(a)
    for ab, r in ((yy, a[4]), (h - 1 - yy, a[-5]), (xx, a[:, 4]), (b - 1 - xx, a[:, -5])):
        if r.mean() > .02: o = np.minimum(o, np.clip((ab - 12) / 190, 0, 1) ** 1.3)
    return c, a * o
def ort(n, x, y, hoch, br, ho, sch, dunkel):
    im = lies(W / f"kunst/ort/{n}.jpg").astype(np.float32); h = im.shape[0] * hoch; b = min(h * br / ho, im.shape[1]); h = b * ho / br; x0 = np.clip(im.shape[1] * x - b / 2, 0, im.shape[1] - b); y0 = np.clip(im.shape[0] * y - h / 2, 0, im.shape[0] - h)
    im = cv2.resize(im[int(y0):int(y0 + h), int(x0):int(x0 + b)], (br, ho), interpolation=cv2.INTER_AREA); im = cv2.GaussianBlur(im, (0, 0), ho / 300) * dunkel
    yy, xx = np.mgrid[:ho, :br].astype(np.float32); r = np.clip(1 - np.hypot((xx - br / 2) / br, (yy - ho * .5) / ho) / .56, 0, 1)[..., None]; s = farbe(sch) * r * .5; return 255 - (255 - np.clip(im, 0, 255)) * (255 - s) / 255
def karte(i):
    n, ox, oy, oh, sch, fx, fy, fh, ky, kh = D[i]; im = lies(ROH / f"gemini/karten/{i}.jpeg"); c, a = figur(im, HOF.get(i, False)); ys, xs = np.where(a > .1); r = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1)); c, a = c[r], a[r]
    s = min(fh * F / c.shape[0], 196 * F / c.shape[1]); q, al = klein(c, a, (round(c.shape[1] * s), round(c.shape[0] * s))); bild = np.zeros((H, B, 3), np.float32); de = np.zeros((H, B), np.float32); x = round((fx + M) * F - q.shape[1] / 2); y = round((fy + M) * F)
    x = int(np.clip(x, 0, B - q.shape[1])); h = min(q.shape[0], H - y); bild[y:y + h, x:x + q.shape[1]] = q[:h]; de[y:y + h, x:x + q.shape[1]] = al[:h]; yy = np.mgrid[:H, :B][0] / F - M; de *= np.clip((148 - yy) / 7, 0, 1)
    schreib(Z / f"{i}_frei.png", np.dstack([bild, de * 255]).astype(np.uint8)); jpg(Z / f"{i}_ort.jpg", ort(n, ox, oy, oh, 584, 592, sch, .72))
    # Kleines Bild: Ausschnitt um Kopf und Haende
    k = 340 / (kh * c.shape[0]); q, al = klein(c, a, (round(c.shape[1] * k), round(c.shape[0] * k))); g = ort(n, ox, oy, oh * .9, 480, 340, sch, .85); y = round(ky * q.shape[0] - 170); x = round(q.shape[1] / 2 - 240); T = np.float32([[1, 0, -x], [0, 1, -y]]); q = cv2.warpAffine(np.dstack([q * al[..., None], al]), T, (480, 340))
    schatten = cv2.GaussianBlur(q[..., 3], (0, 0), 9)[..., None] * .5; jpg(Z / f"{i}.jpg", g * (1 - schatten) * (1 - q[..., 3:]) + q[..., :3]); print(i, im.shape[:2], c.shape[:2], "Deckung %.2f" % a.mean())
def jpg(p, a): cv2.imencode(".jpg", np.clip(a, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])[1].tofile(str(p))
def vogel():
    """Der neunte Vogel: drei Haltungen nebeneinander, gleicher Massstab, Rumpf in der Mitte von 240 x 240"""
    c, a = frei(lies(ROH / "gemini/karten/vogel.jpeg")); n, l, st, _ = cv2.connectedComponentsWithStats((cv2.dilate(a, np.ones((15, 15))) > .1).astype(np.uint8)); t = sorted(sorted(range(1, n), key=lambda i: -st[i, 4])[:3], key=lambda i: st[i, 0]); s = 236 / max(max(st[i, 2], st[i, 3]) for i in t)
    for i, h in zip(t, ("sitz", "auf", "ab")):
        x, y, b, ho = st[i, :4]; q, al = klein(c[y:y + ho, x:x + b], a[y:y + ho, x:x + b] * (l[y:y + ho, x:x + b] == i), (round(b * s), round(ho * s))); o = np.zeros((240, 240, 4), np.float32); y0, x0 = (240 - q.shape[0]) // 2, (240 - q.shape[1]) // 2; o[y0:y0 + q.shape[0], x0:x0 + q.shape[1]] = np.dstack([q, al * 255]); schreib(W / f"kunst/vogel/8_{h}.png", o.astype(np.uint8))
if __name__ == "__main__":
    l = sys.argv[1:] or [i for i in D if (ROH / f"gemini/karten/{i}.jpeg").exists()] + (["vogel"] if (ROH / "gemini/karten/vogel.jpeg").exists() else [])
    if "vogel" in l: vogel(); l.remove("vogel")
    with Pool(4) as p: p.map(karte, l)
