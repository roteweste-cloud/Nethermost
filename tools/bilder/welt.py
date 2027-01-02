"""Bereitet die gemalten Orte, Funde und Wegzeichen auf: python tools/bilder/welt.py orte [Name ...] | funde [Buchstabe ...] | zeichen | odilie | belohnung"""
import sys
import cv2
import numpy as np
import bogen
from freistellen import ROH, W, lies, frei, los
G = W / "art_raw/gemini/welt"
ORTE = {"plan": 1500, "kaue": 1920, "troedler": 1920, "rast": 1920, "geaeder": 1600, "buch": 1920, "wende": 1920, "waechter": 1920, "unterhollern": 1920, "unterhollern_waechter": 1920, "meer": 1920, "meer_waechter": 1920, "himmel": 1920, "himmel_waechter": 1920}
FUNDE = {"a": "schmiede spieltisch singendes_loch waage", "b": "wasser vogel briefkasten kind", "c": "markentafel tausch draisine schlafender",
    "d": "klopfzeichen lohntuete apotheke wanderhaendler spiegelwand wegweiser", "e": "suppenkueche hoehenmesser kinderzeichnung holzlager sprengkiste fahrkorb", "f": "stammtisch schulzimmer fundbuero fenster waschhaus zeitungsjunge",
    "g": "pfandhaus standesamt musikpavillon friedhof bruecke baeckerei", "h": "strassenbahn ruderboot leuchtfeuer muschel flaschen taucherglocke", "i": "fischmarkt wrack gezeiten insel walbauch nebelhorn",
    "j": "perlentaucherin sternwarte wolkenbank drachenschnur regenfass postflieger", "k": "mondfaehre treppe uhrwerk vogelschwarm schneekugel gewitterkoch", "l": "letzte_laterne",
    "m": "tiefenschacht schwarzbrenner fluchschmied wettbuero uhr_zurueck schattenmarkt",
    "n": "eichamt kohlenfeuer glaskasten salzfass taucheranzug flaschengeist",
    "o": "strandgut_auktion sirenenriff wolkenamboss sternenkarte luftschiff pendeluhr",
    "p": "verlorener_stollen echo_kammer m_schal m_steinbruch m_kuechentisch m_nummer_311",
    "q": "m_salz_am_stein m_hammer_oben j_meilerplatz j_sonntagsbrot j_forsthaus j_ofentuer",
    "r": "j_treibholz j_rauchfahne h_vaters_leine h_risszeichnung h_vermessungsamt h_pflockreihe",
    "s": "h_lot_im_wasser h_himmelswinkel p_birkengasse p_altes_nest",
    "t": "p_vogelhaendler p_fremder_pfiff p_zugvogel_kueste p_neunter_ring"}
WEG = "kampf brocken fuellort truhe troedler fund waechter dunkel abstieg geaeder buch faehrten sammlung erz reden zahnrad".split()
def jpg(p, im, q=88): p.parent.mkdir(parents=True, exist_ok=True); cv2.imencode(".jpg", im, [cv2.IMWRITE_JPEG_QUALITY, q])[1].tofile(str(p))
def orte(*nur):
    for n, b in ORTE.items():
        f = G / f"{n}.jpeg"
        if f.exists() and (not nur or n in nur): im = lies(f); jpg(W / f"kunst/ort/{n}.jpg", cv2.resize(im, (b, round(im.shape[0] * b / im.shape[1])), interpolation=cv2.INTER_AREA))
def belohnung():
    """Startbild und Figurenwahl. Die Maske sagt, wo wer sitzt: rot Marthe, gruen Jost, blau Hedwig, gelb (rot und gruen) Pirmin. wahl_schein ist dieselbe Maske, weit verlaufen. Danach muss wahlbild.py laufen, es legt den ruhigen Grund ohne die beweglichen Teile darueber"""
    q = W / "art_raw/gemini/belohnung"; q = q if q.exists() else ROH / "gemini/belohnung"
    jpg(W / "kunst/ort/wahl.jpg", lies(q / "wahl_c3.jpeg"), 90); m = cv2.resize(lies(q / "wahl_maske.jpeg"), (1280, 800), interpolation=cv2.INTER_AREA).astype(np.float32) / 255; b, g, r = [np.clip((m[..., i] - .3) / .4, 0, 1) for i in range(3)]
    je = {"marthe": g * (1 - r), "jost": g * r, "hedwig": b, "pirmin": r * (1 - g)}; je = {k: cv2.GaussianBlur(cv2.dilate(v, np.ones((3, 3), np.uint8)), (0, 0), .8) for k, v in je.items()}
    def schreibe(n, x): cv2.imencode(".png", np.clip(np.dstack([x["hedwig"], np.maximum(x["jost"], x["pirmin"]), np.maximum(x["marthe"], x["pirmin"])]) * 255, 0, 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])[1].tofile(str(W / f"kunst/ort/{n}.png"))
    schreibe("wahl_maske", je); schreibe("wahl_schein", {k: cv2.resize(cv2.GaussianBlur(v, (0, 0), 11), (320, 200), interpolation=cv2.INTER_AREA) for k, v in je.items()})
    for k, v in je.items(): ys, xs = np.where(v > .5); print(k, xs.min(), ys.min(), xs.max(), ys.max())
def funde(*nur):
    """Boegen mit vier (2 x 2) oder sechs (3 x 2) Bildern, die weissen Stege trennen sie"""
    for b, namen in FUNDE.items():
        if (nur and b not in nur) or not (G / f"funde_{b}.jpeg").exists(): continue
        im = lies(G / f"funde_{b}.jpeg")
        if " " not in namen: jpg(W / f"kunst/fund/{namen}.jpg", cv2.resize(im, (1000, round(1000 * im.shape[0] / im.shape[1])), interpolation=cv2.INTER_AREA), 90); continue
        lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(int); weiss = ((lab[..., 0] > 225) & (abs(lab[..., 1] - 128) < 7) & (abs(lab[..., 2] - 128) < 9)).astype(np.uint8); zahl = len(namen.split())
        n, _, st, mi = cv2.connectedComponentsWithStats(cv2.morphologyEx(1 - weiss, cv2.MORPH_OPEN, np.ones((41, 41), np.uint8))); f = [i for i in range(1, n) if st[i, 4] > im.size / 3 * .06]; assert len(f) == zahl, f"Bogen {b}: {len(f)} statt {zahl}"
        f.sort(key=lambda i: (mi[i][1] > im.shape[0] / 2, mi[i][0]))
        for k, i in zip(namen.split(), f):
            x, y, w, h, _ = st[i]; z = im[y + 8:y + h - 8, x + 8:x + w - 8]; q = 1.6; h, w = z.shape[:2]     # alle auf dasselbe Seitenverhaeltnis
            if w / h > q: d = round((w - h * q) / 2); z = z[:, d:w - d]
            elif w / h < 1.3: d = round((h - w / 1.3) / 2); z = z[d:h - d]
            jpg(W / f"kunst/fund/{k}.jpg", cv2.resize(z, (1000, round(1000 * z.shape[0] / z.shape[1])), interpolation=cv2.INTER_AREA if z.shape[1] > 1000 else cv2.INTER_CUBIC), 90)
def zeichen():
    bogen.zelle(G / "zeichen_weg.jpeg", WEG, 4, "weg", 176)
def odilie():
    """Der gemalte Lichthof um ihre Laterne ist heller als das Papier und muss vor dem Freistellen weg"""
    im = lies(G / "odilie.jpeg"); lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(float); h, b = im.shape[:2]; y, x = np.mgrid[:h, :b]; farb = np.hypot(lab[..., 1] - 128, lab[..., 2] - 128)
    m = ((lab[..., 0] > 205) & (farb < 24) & (x > b * .62) & (y > h * .22) & (y < h * .62)).astype(np.uint8); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); im[m > 0] = np.median(im[:40].reshape(-1, 3), axis=0)
    t = G / "odilie_ohne_hof.png"; cv2.imencode(".png", im)[1].tofile(str(t)); los(f"{t}=odilie:900"); t.unlink()
if __name__ == "__main__":
    {"orte": orte, "funde": funde, "zeichen": zeichen, "odilie": odilie, "belohnung": belohnung}[sys.argv[1]](*sys.argv[2:])
