"""Zerlegt die gemalten Sammelboegen: python tools/bilder/bogen.py dinge|zeichen|teile|relikte|neu|karten|traenke|zustaende|probe|jost|hedwig|pirmin|voegel|belohnung|logo [Buchstabe]
dinge und zeichen werden freigestellt, Kartenbilder an ihren weissen Stegen erkannt und auf 480 x 340 zugeschnitten."""
import sys
from pathlib import Path
import cv2
import numpy as np
from freistellen import ROH, W, frei, lies, schreib
import prompts_jost as jost
import prompts_hedwig as hedwig
import prompts_pirmin as pirmin
G = ROH / "gemini/kampf"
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
PROBE = {"zustand": (4, "wucht panzer heilen echo geist vorausschau stein muerbe blendung klamm dunkel zehrung frost rost schutt starr"), "eigen": (3, "dornen schuppen kehrt_wieder takt klopfen gehoer dreht stempelt nebel"),
    "aktion": (4, "hieb hieb_2 hieb_3 hieb_4 saugt platzt laedt ruf nimmt flieht klopfer huf stock stempel pferd aermel")}      # rund = gut, Splitter = schlecht, sechseckig = Eigenheit, freie Form = Absicht
KARTEN = {"a": "hauen ducken durchatmen anreissen haarriss durchbruch kurze_schlaege abklopfen keil", "b": "nachsetzen klueftung absplittern sollbruch bergschlag lampe schichtwechsel henkelmann ruecken",
    "c": "strebe rauben schulterstoss verzug tuerstock gewoelbe zimmerung einsturz grundpfeiler", "d": "widerlager schraemen wetterzug aufwirbeln grober_hieb staubtuch funkenschlag auskehren russlunge",
    "e": "kettenzuendung zweiter_atem gebirgsdruck setzriss verdaemmen kohlenstoss bohrmehl sprengloch staub",
    "f": "spaltkeil horchen feine_spalten teilbruch ausbreiten nachbeben ins_mark zuendriss glutader", "g": "schwerer_stempel balkenwurf umsetzen flechtwerk junge_triebe ramme bollwerk felsanker kerbschlag",
    "h": "kleine_flamme kohlensack schwarze_faust tief_einatmen russwolke staubteufel grubenbrand russbalken sprengkammer", "i": "felsfaust roter_schal drei_kurz steinwurf rundschlag ausholen schienbein sand wegducken",
    "j": "schulterpolster wachsam griff_tasche vorarbeit atempause doppelhieb ausnutzen hinterhalt brotzeit", "k": "knauf kaltes_wasser echo kalte_wut anlauf alles_geben einigeln schlussakkord lehrgeld",
    "l": "aderlass zwilling losglueck feinschliff erinnern kopfnuss kettenhemd ruecklage gegenwehr", "m": "vorrat festung geistesgegenwart tiefe_luft grubenlicht zorn eine_karte schutt -",
    "n": "gesteinsprobe spaltblick riss_ernte richtschnur einspannen bauplan staubsichtung flammenwahl asche_zu_glut", "o": "wuenschelblick stollen_echo ausmisten grubenplan spiegelstollen taubes_gestein rostiger_nagel klamme_angst schachtschuld",
    "p": "grubenzweifel gieriger_griff - - - - - - -"}
# Jost, Hedwig und Pirmin: Namen und Reihenfolge stehen bei den Beschreibungen
for _b, (_, _l) in (jost.KARTEN | hedwig.KARTEN | pirmin.KARTEN).items(): KARTEN[_b] = " ".join("-" if k == "reserve" else k for k, _ in _l)
for _b, _l in (jost.RELIKTE | hedwig.RELIKTE | pirmin.RELIKTE).items(): RELIKTE[_b] = " ".join("-" if k == "reserve" else k for k, _ in _l)
def dinge_figur(q, datei):
    for ziel, gr in (("trank", 160), ("zeichen", 128), ("ding", 256)): gitter(G / datei, [n.split("/")[1] if n.startswith(ziel + "/") else "-" for n, _ in q.DINGE], ziel, gr)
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
def spitzenhof(p):
    """Rosa Lichtscheibe um die gluehende Pflockspitze: blasses Rosa, das vom Rand her erreichbar ist. Die weissen Streifen haben keine Farbe und bleiben"""
    q = cv2.imdecode(np.fromfile(str(p), np.uint8), cv2.IMREAD_UNCHANGED); g = cv2.cvtColor(q[..., :3], cv2.COLOR_BGR2HSV); rosa = ((g[..., 0] < 14) | (g[..., 0] > 160)) & (g[..., 1] > 14) & (g[..., 1] < 135) & (g[..., 2] > 170)
    weg = ((q[..., 3] < 128) | rosa).astype(np.uint8); n, l = cv2.connectedComponents(np.pad(weg, 1, constant_values=1)); w = l[1:-1, 1:-1] == l[0, 0]; q[..., 3] = np.minimum(q[..., 3], cv2.GaussianBlur((~w).astype(np.float32) * 255, (0, 0), .7).astype(np.uint8)); schreib(p, q)
def glas(bogen, p):
    """Durchsichtiges Glas verliert beim Freistellen seine Mitte: Loecher im Innern mit einem blassen Blau fuellen"""
    q = cv2.imdecode(np.fromfile(str(p), np.uint8), cv2.IMREAD_UNCHANGED).astype(np.float32); a = q[..., 3]; r = np.zeros(np.add(a.shape, 2), np.uint8); f = np.pad((a > 60).astype(np.uint8), 0); g = f.copy(); cv2.floodFill(g, r, (0, 0), 2); voll = (g != 2).astype(np.float32)
    w = (a / 255)[..., None]; fuell = np.array([196, 188, 168], np.float32); neu = np.where(voll > 0, np.maximum(a, 205), a); q[..., :3] = np.where((a < neu)[..., None], q[..., :3] * w + fuell * (1 - w), q[..., :3]); q[..., 3] = neu; schreib(p, np.clip(q, 0, 255).astype(np.uint8))
def marken():
    """Sechseckige Marken fuer Eigenheiten, die kein eigenes Bild haben: leere Marke, darauf das Zeichen, das man schon kennt"""
    z = W / "kunst/zeichen"; l = lambda n: cv2.imdecode(np.fromfile(str(z / f"{n}.png"), np.uint8), cv2.IMREAD_UNCHANGED).astype(np.float32); leer = l("stempelt"); h, b = leer.shape[:2]; innen = np.zeros((h, b), np.uint8)
    ecken = np.array([[b * .5 + b * .385 * np.sin(np.pi / 3 * i), h * .5 - h * .385 * np.cos(np.pi / 3 * i)] for i in range(6)], np.int32); cv2.fillConvexPoly(innen, ecken, 1); leer[innen > 0, :3] = (66, 60, 56)
    for neu, alt, f in (("kruste_marke", "kruste", .60), ("waechst", "wucht", 1.0), ("zaeh", "panzer", 1.0)):
        q = l(alt); hsv = cv2.cvtColor(q[..., :3].astype(np.uint8), cv2.COLOR_BGR2HSV)
        if neu != "kruste_marke":       # aus der runden Muenze nur das Zeichen in der Mitte nehmen, ohne das Gold darum
            gold = ((hsv[..., 0] > 14) & (hsv[..., 0] < 36) & (hsv[..., 2] > 120)).astype(np.uint8); y, x = np.mgrid[:h, :b]; m = ((gold == 0) & (np.hypot(x - b / 2, y - h / 2) < b * .36)).astype(np.uint8); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); n, lab, st, _ = cv2.connectedComponentsWithStats(m); m = (lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
            k = [cv2.convexHull(c) if neu == "zaeh" else c for c in cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0]]; cv2.fillPoly(m, k, 1); q[..., 3] = cv2.GaussianBlur(m.astype(np.float32) * 255, (0, 0), .7)
        g = round(b * f); a = q[..., 3:] / 255; pm = cv2.resize(np.dstack([q[..., :3] * a, q[..., 3:]]), (g, g), interpolation=cv2.INTER_AREA); o = leer.copy(); y0 = (h - g) // 2; al = pm[..., 3:] / 255; o[y0:y0 + g, y0:y0 + g, :3] = pm[..., :3] + o[y0:y0 + g, y0:y0 + g, :3] * (1 - al); schreib(z / f"{neu}.png", np.clip(o, 0, 255).astype(np.uint8))
def probe():
    """Boegen der Probe fuer 0.4.0: Kampfzeichen, vier Karten, zwei Relikte, ein Trank und der Felsarm auf dem Knopf"""
    o = ROH / "gemini/probe"
    for d, (n, l) in PROBE.items(): gitter(o / f"{d}.jpeg", l.split(), "zeichen", 128, n)
    for z, l in (("relikt", "streichholz loch_tasche - -"), ("trank", "- - streichholz -"), ("ding", "- - - faust")): gitter(o / "dinge.jpeg", l.split(), z, 160 if z != "ding" else 256, 2)
    glas(o / "dinge.jpeg", W / "kunst/trank/streichholz.png"); marken()
    im = lies(o / "karten.jpeg"); weiss = (im.min(2) > 235).astype(np.uint8); n, _, st, mi = cv2.connectedComponentsWithStats(cv2.morphologyEx(1 - weiss, cv2.MORPH_OPEN, np.ones((25, 25), np.uint8))); f = [i for i in range(1, n) if st[i, 4] > im.size / 3 * .1]; assert len(f) == 4
    f.sort(key=lambda i: (mi[i][1] > im.shape[0] / 2, mi[i][0]))
    for k, i in zip("berg_nein kopf_wand noch_eine_sohle schicht_schacht".split(), f): x, y, w, h, _ = st[i]; einzel(im[y + 9:y + h - 9, x + 9:x + w - 9], k)
def voegel():
    """Pirmins acht Voegel, je drei Bilder: sitzt, Fluegel oben, Fluegel unten. Alle Bilder eines Vogels bekommen denselben Rahmen und Massstab, sein Rumpf steht in der Mitte: kunst/vogel/<Nummer>_<Haltung>.png"""
    o = ROH / "gemini/pirmin"; teile = {}
    for haltung, datei in (("sitz", "sitz"), ("auf", "voegel"), ("ab", "ab")):
        c, a = frei(lies(o / f"{datei}.jpeg")); h, b = a.shape; k = cv2.morphologyEx((a > .3).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8)); _, l, st, mi = cv2.connectedComponentsWithStats(k); g = [i for i in range(1, len(st)) if st[i, 4] > h * b * .004]; assert len(g) == 8, f"{datei}: {len(g)} Voegel"
        mitte = np.median([mi[i][1] for i in g]); g.sort(key=lambda i: (mi[i][1] > mitte, mi[i][0]))
        for n, i in enumerate(g): x, y, w, q, _ = st[i]; za = (a * (l == i))[y:y + q, x:x + w]; teile[n, haltung] = (c[y:y + q, x:x + w], za)
    # Die Boegen sind gleich gross gemalt. Fluegel oben und unten liegen mit dem Kopf uebereinander, damit der Vogel beim Flattern ruhig bleibt. Sitzend stehen alle Fuesse auf derselben Hoehe (FUSS)
    r, f, FUSS = 240, .345, 180; auf_grau = lambda q: (q[0] * q[1][..., None] + 128 * (1 - q[1][..., None])).astype(np.uint8); mass = lambda n, k: np.array(teile[n, k][1].shape[::-1]) * f
    for n in range(8):
        ab, oben = auf_grau(teile[n, "ab"]), cv2.copyMakeBorder(auf_grau(teile[n, "auf"]), 90, 90, 90, 90, cv2.BORDER_CONSTANT, value=(128,) * 3); ys, xs = np.where(teile[n, "ab"][1] > .5); h, b = ab.shape[:2]; x0, x1, y1 = int(b * .5), int(b * .98), int(h * .36)
        _, _, _, wo = cv2.minMaxLoc(cv2.matchTemplate(oben, ab[:y1, x0:x1], cv2.TM_CCOEFF_NORMED)); d = (np.array(wo) - 90 - np.array([x0, 0])) * f      # so weit liegt "ab" im Bild "auf" verschoben
        lo = np.minimum(0, d); hi = np.maximum(mass(n, "auf"), d + mass(n, "ab")); start = (r - (hi - lo)) / 2 - lo; za = teile[n, "sitz"][1]; fuss = np.where(za[:, int(za.shape[1] * .5):] > .5)[0].max() * f; ort = {"auf": start, "ab": start + d, "sitz": np.array([(r - mass(n, "sitz")[0]) / 2, FUSS - fuss])}
        for haltung, p in ort.items():
            zc, za = teile[n, haltung]; g = (max(round(za.shape[1] * f), 1), max(round(za.shape[0] * f), 1)); q = cv2.resize(np.dstack([zc * za[..., None], za * 255]), g, interpolation=cv2.INTER_AREA); bild = np.zeros((r, r, 4), np.float32)
            x, y = np.clip(np.round(p).astype(int), 0, r - np.array(g)); bild[y:y + g[1], x:x + g[0]] = q; al = np.maximum(bild[..., 3:] / 255, 1e-3); schreib(W / f"kunst/vogel/{n}_{haltung}.png", np.clip(np.dstack([bild[..., :3] / al, bild[..., 3:]]), 0, 255).astype(np.uint8))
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
def belohnung():
    """Kiste zu und offen, Lore, Siegel und die beiden flachen Knopfplatten: kunst/ding/. Der Lichtschein der offenen Kiste faellt weg, den malt das Spiel"""
    c, a = frei(lies(ROH / "gemini/belohnung/dinge.jpeg")); h, b = a.shape; n, l, st, mi = cv2.connectedComponentsWithStats((a > .3).astype(np.uint8)); gross = sorted((i for i in range(1, n) if st[i, 4] > h * b * .01), key=lambda i: (mi[i][1] > h / 2, mi[i][0])); assert len(gross) == 6
    for g, (k, gr) in zip(gross, (("kiste", 512), ("kiste_auf", 512), ("lore", 512), ("siegel", 256), ("knopf_aus", 700), ("knopf_an", 700))):
        m = (l == g).astype(np.uint8)
        if k == "kiste_auf":   # blasser Papierrest im Lichtschein links zwischen Deckel und Kasten
            blass = cv2.cvtColor(c.astype(np.uint8), cv2.COLOR_BGR2HSV); m[(blass[..., 1] < 60) & (blass[..., 2] > 170)] = 0; m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
            z, q, sq, _ = cv2.connectedComponentsWithStats(m); m = (q == 1 + int(np.argmax(sq[1:, 4]))).astype(np.uint8); z, q = cv2.connectedComponents(1 - m, connectivity=4); m = (q != q[0, 0]).astype(np.uint8); m = cv2.erode(m, np.ones((3, 3), np.uint8)); a = np.where(l == g, np.minimum(a, cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.2)), a)
        za = a * cv2.dilate(m, np.ones((5, 5), np.uint8)); ys, xs = np.where(za > .15); y1, y2, x1, x2 = max(ys.min() - 3, 0), ys.max() + 4, max(xs.min() - 3, 0), xs.max() + 4; za, zc = za[y1:y2, x1:x2], c[y1:y2, x1:x2]
        q = cv2.resize(np.dstack([zc * za[..., None], za * 255]), (gr, round(za.shape[0] * gr / za.shape[1])), interpolation=cv2.INTER_AREA); al = np.maximum(q[..., 3:] / 255, 1e-3); schreib(W / f"kunst/ding/{k}.png", np.clip(np.dstack([q[..., :3] / al, q[..., 3:]]), 0, 255).astype(np.uint8)); print(k, q.shape[1], q.shape[0])
def logo():
    """Schriftzug mit dem Auge im o (Rohbild belohnung/schriftzug_a): kunst/ding/logo.png ohne das o, dazu logo_auge.png (Ring und Lider, die Oeffnung ist nur grundiert), logo_iris.png und logo_lid.png.
    logo_lid: rot = Oeffnung, gruen = Lage zwischen Ober- und Unterlid (0 bis 1), blau = doppelte Hoehe der Oeffnung. Damit bewegt ansicht/auge.gdshader Blick und Lider. Die gedruckten Masse gehoeren nach ansicht/titel.gd"""
    im = lies(ROH / "gemini/belohnung/schriftzug_a.jpeg").astype(np.float32); mx, my, r = 1152.5, 932.0, 231.0; gross = 1.15; x0, y0, x1, y1, breit = 300, 160, 2020, 1560, 1100
    # 1. Die Buchstaben stehen auf Schwarz: Helligkeit ist Deckung. Das o faellt weg, m und st ruecken auseinander, damit der groessere Ring Platz hat
    a = np.clip((im.max(2) - 14) / 60, 0, 1); y, x = np.mgrid[:im.shape[0], :im.shape[1]]; a[np.hypot(x - mx, y - my) < r + 5] = 0; c = np.clip(im / np.maximum(a, .1)[..., None], 0, 255); pm = np.dstack([c * a[..., None], a * 255]); z = round(r * (gross - 1)); o, u = 700, 1200
    neu = pm.copy(); neu[o:u] = 0; q = pm[o:u].copy(); q[(x[o:u] > mx - 60) & (x[o:u] < mx + 60)] = 0; links, rechts = q.copy(), q.copy(); links[:, int(mx):] = 0; rechts[:, :int(mx)] = 0; neu[o:u] = np.roll(links, -z, 1) + np.roll(rechts, z, 1)
    s = breit / (x1 - x0); q = cv2.resize(neu[y0:y1, x0:x1], (breit, round((y1 - y0) * s)), interpolation=cv2.INTER_AREA); al = np.maximum(q[..., 3:] / 255, 1e-3); schreib(W / "kunst/ding/logo.png", np.clip(np.dstack([q[..., :3] / al, q[..., 3:]]), 0, 255).astype(np.uint8))
    # 2. Der Ring: aussen fast wie gemalt, zur Mitte hin vergroessert, damit das Auge im Schacht waechst. e = Augenmitte, als Anteil am Radius
    n, ra = 512, 250.0; e, ez = np.array([0., .094]), np.array([0., .055]); lupe = .58
    def rand(m, rx, ry): b = m[0] * rx + m[1] * ry; return -b + np.sqrt(np.maximum(b * b - (m @ m) + 1, 0))
    v, w = np.mgrid[:n, :n].astype(np.float32); px, py = (w + .5 - n / 2) / ra - ez[0], (v + .5 - n / 2) / ra - ez[1]; d = np.maximum(np.hypot(px, py), 1e-6); rx, ry = px / d, py / d; t = d / rand(ez, rx, ry); f = t * (lupe + (1 - lupe) * np.clip(t, 0, 1) ** 2.5) * rand(e, rx, ry)
    sx, sy = (mx + r * (e[0] + rx * f)).astype(np.float32), (my + r * (e[1] + ry * f)).astype(np.float32); ring = cv2.remap(im, sx, sy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    # 3. Die Lidoeffnung, von Hand abgenommen (sechsfache Vergroesserung ab 1050, 840)
    oben = np.array([(172, 705), (250, 570), (350, 470), (450, 400), (540, 362), (612, 352), (700, 360), (790, 395), (880, 455), (960, 545), (1010, 620), (1052, 700)], np.float32); unten = np.array([(172, 705), (235, 800), (310, 890), (400, 950), (500, 995), (620, 1012), (740, 992), (850, 940), (930, 870), (1000, 790), (1052, 700)], np.float32)
    ax, ay = (sx - 1050) * 6, (sy - 840) * 6; to, tu = np.interp(ax, oben[:, 0], oben[:, 1]), np.interp(ax, unten[:, 0], unten[:, 1]); h = np.maximum(tu - to, 1); lage = np.clip((ay - to) / h, 0, 1)
    innen = ((ay > to) & (ay < tu) & (ax > 172) & (ax < 1052)).astype(np.float32); auf = np.clip(cv2.GaussianBlur(innen, (0, 0), 1.0), 0, 1); je = innen.sum(0); hoch = cv2.GaussianBlur(je[None].astype(np.float32), (0, 0), 2)[0] / n
    schreib(W / "kunst/ding/logo_lid.png", np.clip(np.dstack([np.tile(hoch * 2, (n, 1)), lage, auf]) * 255, 0, 255).astype(np.uint8))
    # 4. Grund des Augapfels, oben im Schatten des Lids. Nah am Rand dunkler
    tief = np.clip(cv2.distanceTransform(innen.astype(np.uint8), cv2.DIST_L2, 5) / 30, 0, 1)[..., None]; ball = (np.array([26., 52., 118.]) * (1 - tief) + np.array([34., 104., 196.]) * tief) * (.72 + .36 * np.clip(lage * 1.6, 0, 1))[..., None]; k = np.clip(cv2.GaussianBlur(cv2.dilate(innen, np.ones((3, 3), np.uint8)), (0, 0), .8), 0, 1)[..., None]
    kreis = np.clip((np.hypot(w + .5 - n / 2, v + .5 - n / 2) - ra) * -1 + .5, 0, 1); schreib(W / "kunst/ding/logo_auge.png", np.clip(np.dstack([ring * (1 - k) + ball * k, kreis * 255]), 0, 255).astype(np.uint8))
    # 5. Die Iris ohne Pupille und Glanzpunkt, beides zeichnet das Spiel
    g = cv2.resize(im[840:1020, 1050:1250], None, fx=6, fy=6, interpolation=cv2.INTER_CUBIC).clip(0, 255).astype(np.uint8); yy, xx = np.mgrid[:g.shape[0], :g.shape[1]]; loch = ((np.hypot(xx - 475, yy - 558) < 62) | ((np.abs(xx - 616) < 84 * np.clip(1 - ((yy - 680) / 262.) ** 2, 0, 1) + 6) & (np.abs(yy - 680) < 262))).astype(np.uint8)
    g = cv2.inpaint(g, loch, 9, cv2.INPAINT_TELEA); cx, cy, ri = 614, 712, 292; g = g[cy - 340:cy + 340, cx - 340:cx + 340]; g = cv2.copyMakeBorder(g, 0, 680 - g.shape[0], 0, 680 - g.shape[1], cv2.BORDER_REPLICATE); yy, xx = np.mgrid[:680, :680]; rr = np.hypot(xx - 340, yy - 340)
    saum = np.clip((rr - ri + 46) / 40, 0, 1)[..., None]; g = g * (1 - .55 * saum); schreib(W / "kunst/ding/logo_iris.png", cv2.resize(np.dstack([g, np.clip((ri - rr) / 14, 0, 1) * 255]).clip(0, 255).astype(np.uint8), (256, 256), interpolation=cv2.INTER_AREA))
    ys, xs = np.where(innen > 0); m = 1 / (lupe * 6) * ra / r; print("Logo", q.shape[1], q.shape[0], "Ring Mitte", round((mx - x0) * s, 1), round((my - y0) * s, 1), "Bildbreite", round(r * gross * s * n / ra, 1), "| Oeffnung", xs.min() / n, xs.max() / n, ys.min() / n, ys.max() / n, "Irisbild halb", round(340 * m / n, 4))
if __name__ == "__main__":
    a = sys.argv[1]
    if a == "dinge": zelle(G / "bogen_dinge.jpeg", DINGE, 3, "ding", 320)
    elif a == "zeichen": zelle(G / "bogen_zeichen.jpeg", ZEICHEN, 4, "zeichen", 128)
    elif a == "teile": zelle(G / "bogen_teile.jpeg", TEILE, 2, "ding", 640, [0, .31, .625, 1])
    elif a == "relikte": [zelle(G / f"relikte_{b}.jpeg", RELIKTE[b].split(), 3, "relikt", 160) for b in sys.argv[2:] if b in "abc"]; [gitter(G / f"relikte_{b}.jpeg", RELIKTE[b].split(), "relikt", 160) for b in sys.argv[2:] if b not in "abc"]
    elif a == "traenke": [gitter(G / f"traenke_{b}.jpeg", TRAENKE[b].split(), "trank", 160) for b in sys.argv[2:]]
    elif a == "probe": probe()
    elif a == "jost": dinge_figur(jost, "jost_dinge.jpeg")
    elif a == "hedwig": dinge_figur(hedwig, "hedwig_dinge.jpeg"); [spitzenhof(W / f"kunst/{n}.png") for n in ("zeichen/fest", "ding/pflock")]
    elif a == "pirmin": dinge_figur(pirmin, "pirmin_dinge.jpeg")
    elif a == "voegel": voegel()
    elif a == "belohnung": belohnung()
    elif a == "logo": logo()
    elif a == "zustaende": gitter(G / "bogen_zustaende.jpeg", ZUSTAENDE, "zeichen", 128)
    elif a == "neu":   # Bogen 0.3.0: drei Zeichen, dazu der Schrein vom Reliktbogen als Wegzeichen
        gitter(G / "bogen_neu.jpeg", ["brennend", "vorausschau", "fluch", "-"], "zeichen", 128, 2); q = W / "kunst/relikt/schrein.png"
        if q.exists(): (W / "kunst/weg/schrein.png").write_bytes(q.read_bytes()); q.unlink(); hof_weg(W / "kunst/relikt/herz_urlicht.png")
    elif a == "karten": [karten(b) for b in sys.argv[2:]]; "c" in sys.argv[2:] and einzel(lies(ROH / "gemini/farbprobe/karte_stuetzen.jpeg"), "nachkeilen")
    elif a == "einzeln": [einzel(lies(G / f"{k}.jpeg"), k) for k in sys.argv[2:]]
