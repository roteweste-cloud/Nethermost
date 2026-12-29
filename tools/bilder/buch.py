"""Schneidet die Boegen der Buchzeichnungen in einzelne Bilder: buch.py [bogen ...]
Dazu die Gemaelde der Begegnungen nach kunst/ort. Liest art_raw/gemini/buch/<bogen>.jpeg und schreibt kunst/buch/<seite>.png. Weisses Papier wird durchsichtig, nur der Strich bleibt."""
import sys
from pathlib import Path
import cv2, numpy as np
W = Path(__file__).resolve().parents[2]; ROH = W / "art_raw/gemini/buch"; ZIEL = W / "kunst/buch"
# bogen: (Spalten, Zeilen, Seiten von links oben nach rechts unten; "" = auslassen)
BOGEN = {
    "probe": (3, 1, "- s14 s52"), "reuss1": (3, 2, "s01 s02 s06 s11 s18 s23"), "reuss2": (3, 2, "s36 s38 s42 s48 s46 s47"),
    "lot": (3, 2, "s03 s16 s26 s29 s35 s40"), "amt": (3, 2, "s10 s17 s24 s27 s28 s53"), "voss": (3, 2, "s12 s13 s19 s30 s43 s49"),
    "hauer": (3, 2, "s05 s08 s09 s21 s32 s33"), "namenlos": (3, 2, "s04 s07 s15 s22 s25 s31"), "kind": (2, 2, "s37 s56 s58 s60"),
    "gemischt": (3, 2, "s39 s41 s57 s34 s50 s54"), "kratzer": (3, 2, "s44 s59 s51 s20 s45 s55"), "gesinde": (5, 1, "g_muhme g_abendroth g_ebbe g_unruh g_fuenfte"),
}
# Wie zittrig und hastig: 0 = wie gemalt. Je Schreiber verschieden
HAST = {"probe": 0.45, "reuss1": 0.85, "reuss2": 0.75, "lot": 0.6, "amt": 0.7, "voss": 0.7, "hauer": 0.72, "namenlos": 0.85, "kind": 0.8, "gemischt": 0.8, "kratzer": 0.9, "gesinde": 0.4}
SPIEGELN = {"s47"}      # sonst waere es der rechte Arm
GROSS = 540      # laengste Kante, im Buch hoechstens rund 330 x 540 bei doppelter Aufloesung
# Gemaelde der Begegnungen: Ausschnitt [links, oben, Breite] in Anteilen, 16:10
GEMAELDE = {"muhme": (0.135, 0.02, 0.80), "abendroth": (0.10, 0.02, 0.78), "ebbe": (0.05, 0.0, 0.90), "unruh": (0.12, 0.02, 0.76), "fuenfte": (0.07, 0.0, 0.86)}
def gemaelde(n):
    I = cv2.imread(str(W / f"art_raw/gemini/wesen/{n}.jpeg")); h, b = I.shape[:2]; x, y, w = GEMAELDE[n]; w = int(w * b); q = I[int(y * h):, int(x * b):int(x * b) + w][:round(w / 1.6)]; print(n, q.shape)
    cv2.imwrite(str(W / f"kunst/ort/wesen_{n}.jpg"), cv2.resize(q, (1920, 1200), interpolation=cv2.INTER_AREA), [cv2.IMWRITE_JPEG_QUALITY, 90])
def linie(leer, soll, spiel):
    """Leerste Stelle nahe der erwarteten Trennlinie"""
    a, b = max(int(soll - spiel), 0), min(int(soll + spiel), len(leer)); return a + int(np.argmin(leer[a:b] + 0.02 * np.abs(np.arange(a, b) - soll) / spiel))
def rauschen(r, h, b, zelle):
    g = r.normal(0, 1, (h // zelle + 3, b // zelle + 3)).astype(np.float32); return cv2.resize(g, (b, h), interpolation=cv2.INTER_CUBIC)
def gekritzelt(O, st, saat):
    """Zittert die Linien, setzt jeden Strich ein zweites Mal daneben, verwischt, druckt ungleich auf"""
    r = np.random.default_rng(saat); O = cv2.copyMakeBorder(O, 26, 26, 26, 26, cv2.BORDER_CONSTANT, value=(0, 0, 0, 0)); h, b = O.shape[:2]; X, Y = np.meshgrid(np.arange(b, dtype=np.float32), np.arange(h, dtype=np.float32))
    V = np.dstack([O[..., :3] * O[..., 3:], O[..., 3]])
    def lage(weit):
        dx, dy = ((rauschen(r, h, b, 95) * 6.5 + rauschen(r, h, b, 24) * 2.4 + rauschen(r, h, b, 9) * 0.9) * st for _ in range(2)); return cv2.remap(V, (X + dx + weit[0]).astype(np.float32), (Y + dy + weit[1]).astype(np.float32), cv2.INTER_LINEAR)
    druck = np.clip(0.92 + rauschen(r, h, b, 60) * 0.16 * st, 0.45, 1.0)[..., None]; A = lage((0, 0)) * druck
    B = lage(r.normal(0, 3.2, 2) * st) * np.clip(0.30 + rauschen(r, h, b, 70) * 0.30, 0, 0.6)[..., None] * min(st, 1.2)
    k = np.zeros((31, 31), np.float32); w = r.uniform(-0.5, 0.5); cv2.line(k, (15 - int(15 * np.cos(w)), 15 - int(15 * np.sin(w))), (15 + int(15 * np.cos(w)), 15 + int(15 * np.sin(w))), 1, 1); k /= k.sum()
    W = cv2.filter2D(V, -1, k) * np.clip(rauschen(r, h, b, 110) * 0.35 - 0.05, 0, 0.45)[..., None] * min(st, 1.2)      # mit dem Aermel verwischt
    for q in (B, W): A = A + q * (1 - A[..., 3:])
    a = np.clip(A[..., 3:], 0, 1); return np.dstack([np.clip(A[..., :3] / np.maximum(a, 1e-3), 0, 1), a]).astype(np.float32)
def schneide(name):
    sp, ze, ids = BOGEN[name]; I = cv2.imread(str(next(ROH.glob(name + ".*")))).astype(np.float32) / 255; h, b = I.shape[:2]
    papier = np.percentile(I.reshape(-1, 3), 80, axis=0); T = np.clip(I / papier, 0, 1); al = np.clip((1 - T.min(2) - 0.06) / 0.88, 0, 1)
    F = np.clip((T - (1 - al[..., None])) / np.maximum(al[..., None], 1e-3), 0, 1); glatt = lambda v: cv2.blur(v.reshape(-1, 1), (1, 25)).ravel()
    ys = [0] + [linie(glatt(al.mean(1)), h * i / ze, h * 0.09) for i in range(1, ze)] + [h]; n = 0
    for z in range(ze):
        streifen = al[ys[z]:ys[z + 1]]; xs = [0] + [linie(glatt(streifen.mean(0)), b * i / sp, b * 0.06) for i in range(1, sp)] + [b]
        for s in range(sp):
            i = ids.split()[n]; n += 1
            if i == "-": continue
            A = streifen[:, xs[s]:xs[s + 1]]; C = F[ys[z]:ys[z + 1], xs[s]:xs[s + 1]]; y, x = np.where(cv2.blur(A, (11, 11)) > 0.05)
            r = np.s_[max(y.min() - 6, 0):y.max() + 6, max(x.min() - 6, 0):x.max() + 6]; O = np.dstack([C, A])[r]; O = O[:, ::-1].copy() if i in SPIEGELN else O; O = gekritzelt(O, HAST[name], sum(map(ord, i)) * 7 + len(i)); m = min(GROSS / max(O.shape[:2]), 1.0)
            rand = max(A[0].max(), A[-1].max(), A[:, 0].max(), A[:, -1].max())
            ZIEL.mkdir(parents=True, exist_ok=True); cv2.imwrite(str(ZIEL / f"{i}.png"), (cv2.resize(O, None, fx=m, fy=m, interpolation=cv2.INTER_AREA) * 255).round().astype(np.uint8)); print(i, O.shape[:2], "beruehrt den Rand" if rand > 0.25 else "")
if __name__ == "__main__":
    for n in sys.argv[1:] or [*BOGEN, *GEMAELDE]: gemaelde(n) if n in GEMAELDE else schneide(n)
