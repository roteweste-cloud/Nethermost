"""Zerlegt die gemalten Sammelboegen: python tools/bilder/bogen.py dinge|zeichen|teile|relikte|neu|karten|traenke|zustaende [Buchstabe]
dinge und zeichen werden freigestellt, Kartenbilder an ihren weissen Stegen erkannt und auf 480 x 340 zugeschnitten."""
import sys
from pathlib import Path
import cv2
import numpy as np
from freistellen import W, frei, lies, schreib
G = W / "art_raw/gemini/kampf"
DINGE = ["stuetze_1", "stuetze_2", "stuetze_3", "lampe_an", "lampe_aus", "staub", "ziehstapel", "ablage", "lohn"]
ZEICHEN = ["hieb", "nagen", "panzer", "wucht", "heilen", "staub", "muerbe", "blendung", "klamm", "dunkel", "ruf", "stiehlt", "flieht", "kitten", "frisst", "risse"]
TEILE = ["knopf_an", "knopf_aus", "ring", "kosten", "tafel", "tasche"]
RELIKTE = {"a": "meissel stimmgabel lupe bernstein fichte eisenschuh zollstock diele halstuch", "b": "feuerstein kanarienfeder schaufel korb zweitlampe sohlen lohnbeutel pfeife schleifstein",
    "c": "filzhut hering knochenwuerfel taschenuhr oelkanne handschuh ss_risse ss_stuetzen ss_staub",
    "d": "echolot diamantspitze wuenschelrute kittmesser wasserwaage harztopf bleistift nagelbrett blasrohr russbrille goldsieb zunderdose grubenfahne hufeisen spiegel wecker",
    "e": "sanduhr taschenmesser spieluhr schnuersenkel fingerhut glocke kohlestift notizbuch zigarrenkiste kartenspiel schutzbrief stacheldraht stoffpuppe steppdecke murmel laternenglas",
    "f": "waermflasche besen steckbrief kompass wanderstab blechschwein visitenkarte feile goldzahn schwarzbrot gluecksgroschen guertel destille messbecher korkenzieher feldflasche",
    "g": "herz_maschine herz_ruhlos herz_gold herz_blind herz_flink herz_stein herz_wut herz_hohl herz_warm herz_feuer herz_glatt herz_trunken ss_risse2 ss_stuetzen2 ss_staub2 -",
    "h": "kesselstein sieb aschenbecher fernrohr schwarze_kohle schlagwetter_zeiger grubenbuch talisman herz_zweiter_stein herz_erzherz herz_tiefengier herz_schachtkern herz_urlicht herz_bergecho schrein -"}
TRAENKE = {"a": "feuerwasser schlagpatrone eisenbier kraeuterbitter lampenoel kaffee kraftbruehe pressluft zielwasser nebel quecksilber stilles_wasser steinsalz flaschenpost schlafmohn bernsteintropfen",
    "b": "goldrausch erinnerungstropfen lebenswasser scheidewasser rissige_flasche koenigswasser baumharz fichtennadelsud leim kohlenwasser zuendpulver blasebalg leer trank alle scherben"}
ZUSTAENDE = "schutt zehrung frost rost echo starr dornen schuppen kruste nimmt saugt laedt kehrt_wieder platzt takt geist".split()
KARTEN = {"a": "hauen ducken durchatmen anreissen haarriss durchbruch kurze_schlaege abklopfen keil", "b": "nachsetzen klueftung absplittern sollbruch bergschlag lampe schichtwechsel henkelmann ruecken",
    "c": "strebe rauben schulterstoss verzug tuerstock gewoelbe zimmerung einsturz grundpfeiler", "d": "widerlager schraemen wetterzug aufwirbeln grober_hieb staubtuch funkenschlag auskehren russlunge",
    "e": "kettenzuendung zweiter_atem gebirgsdruck setzriss verdaemmen kohlenstoss bohrmehl sprengloch staub",
    "f": "spaltkeil horchen feine_spalten teilbruch ausbreiten nachbeben ins_mark zuendriss glutader", "g": "schwerer_stempel balkenwurf umsetzen flechtwerk junge_triebe ramme bollwerk felsanker kerbschlag",
    "h": "kleine_flamme kohlensack schwarze_faust tief_einatmen russwolke staubteufel grubenbrand russbalken sprengkammer", "i": "felsfaust roter_schal drei_kurz steinwurf rundschlag ausholen schienbein sand wegducken",
    "j": "schulterpolster wachsam griff_tasche vorarbeit atempause doppelhieb ausnutzen hinterhalt brotzeit", "k": "knauf kaltes_wasser echo kalte_wut anlauf alles_geben einigeln schlussakkord lehrgeld",
    "l": "aderlass zwilling losglueck feinschliff erinnern kopfnuss kettenhemd ruecklage gegenwehr", "m": "vorrat festung geistesgegenwart tiefe_luft grubenlicht zorn eine_karte schutt -",
    "n": "gesteinsprobe spaltblick riss_ernte richtschnur einspannen bauplan staubsichtung flammenwahl asche_zu_glut", "o": "wuenschelblick stollen_echo ausmisten grubenplan spiegelstollen taubes_gestein rostiger_nagel klamme_angst schachtschuld",
    "p": "grubenzweifel gieriger_griff - - - - - - -"}
def zelle(datei, namen, n, ziel, gr, reihen=None):
    reihen = reihen or [i / n for i in range(n + 1)]   # Grenzen der Zeilen als Anteil der Hoehe
    im = lies(datei); c, a = frei(im); h, b = a.shape
    if namen is DINGE:   # gemalter Lichtschein der brennenden Lampe: ihren Umriss von der dunklen Lampe daneben uebernehmen
        s = h // 3; yx = [np.where(a[s:2 * s, k * s:(k + 1) * s] > .6) for k in (0, 1)]; dx = round(np.median(yx[0][1]) - np.median(yx[1][1])); a[s:2 * s, :s] = np.minimum(a[s:2 * s, :s], np.roll(a[s:2 * s, s:2 * s], dx, 1))
    for i, k in enumerate(namen):
        y0, x0, sb = round(h * reihen[i // n]), b * (i % n) // n, b // n; s = round(h * reihen[i // n + 1]) - y0; za, zc = a[y0:y0 + s, x0:x0 + sb], c[y0:y0 + s, x0:x0 + sb]; ys, xs = np.where(za > .15); p = 6
        y1, y2, x1, x2 = max(ys.min() - p, 0), min(ys.max() + p, s), max(xs.min() - p, 0), min(xs.max() + p, sb); za, zc = za[y1:y2, x1:x2], zc[y1:y2, x1:x2]
        m = max(za.shape); f = gr / m; g = (max(round(za.shape[1] * f), 1), max(round(za.shape[0] * f), 1)); q = cv2.resize(np.dstack([zc * za[..., None], za * 255]), g, interpolation=cv2.INTER_AREA)
        o = np.zeros((gr, gr, 4), np.float32) if ziel in ("zeichen", "relikt") else np.zeros((g[1], g[0], 4), np.float32); oy, ox = (o.shape[0] - g[1]) // 2, (o.shape[1] - g[0]) // 2; o[oy:oy + g[1], ox:ox + g[0]] = q; al = np.maximum(o[..., 3:] / 255, 1e-3)
        schreib(W / f"kunst/{ziel}/{k}.png", np.clip(np.dstack([o[..., :3] / al, o[..., 3:]]), 0, 255).astype(np.uint8))
def gitter(datei, namen, ziel, gr, n=4):
    """Wie zelle, aber die Teile werden an ihrem Schwerpunkt einer Zelle zugeordnet: So darf ein Gegenstand ueber die gedachte Linie ragen."""
    im = lies(datei); c, a = frei(im); h, b = a.shape; k = cv2.morphologyEx((a > .3).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((h // 90, h // 90), np.uint8)); zahl, l, st, mi = cv2.connectedComponentsWithStats(k)
    feld = [int(min(mi[i][1] * n // h, n - 1) * n + min(mi[i][0] * n // b, n - 1)) if st[i, 4] > h * b * .00004 else -1 for i in range(zahl)]; feld[0] = -1; wo = np.array(feld)[l]
    for i, name in enumerate(namen):
        if name == "-": continue
        za = a * (wo == i); ys, xs = np.where(za > .15); assert len(ys) > 200, f"{name}: Zelle leer"; p = 6; y1, y2, x1, x2 = max(ys.min() - p, 0), ys.max() + p, max(xs.min() - p, 0), xs.max() + p; za, zc = za[y1:y2, x1:x2], c[y1:y2, x1:x2]
        f = gr / max(za.shape); g = (max(round(za.shape[1] * f), 1), max(round(za.shape[0] * f), 1)); q = cv2.resize(np.dstack([zc * za[..., None], za * 255]), g, interpolation=cv2.INTER_AREA)
        o = np.zeros((gr, gr, 4), np.float32); oy, ox = (gr - g[1]) // 2, (gr - g[0]) // 2; o[oy:oy + g[1], ox:ox + g[0]] = q; al = np.maximum(o[..., 3:] / 255, 1e-3)
        schreib(W / f"kunst/{ziel}/{name}.png", np.clip(np.dstack([o[..., :3] / al, o[..., 3:]]), 0, 255).astype(np.uint8))
def hof_weg(p):
    """Nimmt den hellen Lichthof um leuchtende Dinge weg: blasse, helle Flaechen, die vom Rand her erreichbar sind."""
    q = cv2.imdecode(np.fromfile(str(p), np.uint8), cv2.IMREAD_UNCHANGED); g = cv2.cvtColor(q[..., :3], cv2.COLOR_BGR2HSV); blass = ((q[..., 3] < 128) | ((g[..., 1] < 95) & (g[..., 2] > 150))).astype(np.uint8)
    n, l = cv2.connectedComponents(np.pad(blass, 1, constant_values=1)); weg = cv2.dilate((l[1:-1, 1:-1] == l[0, 0]).astype(np.uint8), np.ones((3, 3), np.uint8)); q[..., 3] = np.minimum(q[..., 3], cv2.GaussianBlur((1 - weg) * 255, (0, 0), .7)); schreib(p, q)
def karten(b):
    im = lies(G / f"karten_{b}.jpeg"); lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(int); weiss = ((lab[..., 0] > 205) & (abs(lab[..., 1] - 128) < 9) & (abs(lab[..., 2] - 128) < 12)).astype(np.uint8)
    bild = cv2.morphologyEx(1 - weiss, cv2.MORPH_OPEN, np.ones((25, 25), np.uint8)); n, _, st, mi = cv2.connectedComponentsWithStats(bild); f = [i for i in range(1, n) if st[i, 4] > im.size / 3 * .04]; assert len(f) == 9, f"Bogen {b}: {len(f)} Felder statt 9"
    f.sort(key=lambda i: (round(mi[i][1] / im.shape[0] * 3 - .5), mi[i][0]))
    for k, i in zip(KARTEN[b].split(), f):
        x, y, w, h, _ = st[i]
        if k != "-": einzel(im[y + 9:y + h - 9, x + 9:x + w - 9], k)
def einzel(z, k):
    h, w = z.shape[:2]; v = 480 / 340; nw, nh = (w, round(w / v)) if w / h < v else (round(h * v), h); x, y = (w - nw) // 2, (h - nh) // 2; z = cv2.resize(z[y:y + nh, x:x + nw], (480, 340), interpolation=cv2.INTER_AREA)
    p = W / f"kunst/karte/{k}.jpg"; p.parent.mkdir(parents=True, exist_ok=True); cv2.imencode(".jpg", z, [cv2.IMWRITE_JPEG_QUALITY, 92])[1].tofile(str(p))
if __name__ == "__main__":
    a = sys.argv[1]
    if a == "dinge": zelle(G / "bogen_dinge.jpeg", DINGE, 3, "ding", 320)
    elif a == "zeichen": zelle(G / "bogen_zeichen.jpeg", ZEICHEN, 4, "zeichen", 128)
    elif a == "teile": zelle(G / "bogen_teile.jpeg", TEILE, 2, "ding", 640, [0, .31, .625, 1])
    elif a == "relikte": [zelle(G / f"relikte_{b}.jpeg", RELIKTE[b].split(), 3, "relikt", 160) for b in sys.argv[2:] if b in "abc"]; [gitter(G / f"relikte_{b}.jpeg", RELIKTE[b].split(), "relikt", 160) for b in sys.argv[2:] if b not in "abc"]
    elif a == "traenke": [gitter(G / f"traenke_{b}.jpeg", TRAENKE[b].split(), "trank", 160) for b in sys.argv[2:]]
    elif a == "zustaende": gitter(G / "bogen_zustaende.jpeg", ZUSTAENDE, "zeichen", 128)
    elif a == "neu":   # Bogen 0.3.0: drei Zeichen, dazu der Schrein vom Reliktbogen als Wegzeichen
        gitter(G / "bogen_neu.jpeg", ["brennend", "vorausschau", "fluch", "-"], "zeichen", 128, 2); q = W / "kunst/relikt/schrein.png"
        if q.exists(): (W / "kunst/weg/schrein.png").write_bytes(q.read_bytes()); q.unlink(); hof_weg(W / "kunst/relikt/herz_urlicht.png")
    elif a == "karten": [karten(b) for b in sys.argv[2:]]; "c" in sys.argv[2:] and einzel(lies(W / "art_raw/gemini/farbprobe/karte_stuetzen.jpeg"), "nachkeilen")
    elif a == "einzeln": [einzel(lies(G / f"{k}.jpeg"), k) for k in sys.argv[2:]]
