"""Alle Geraeusche von Nethermost: python tools/klang/laute.py. Schreibt klang/laute/<name>.wav, Fassungen als <name>_2.wav und so weiter."""
from bausteine import *
from types import SimpleNamespace
R = np.random.default_rng(5); S = SimpleNamespace(r=R)
def z(d): return np.arange(int(d * SR)) / SR
def rausch(d, tief, hoch, ab, an=.001): t = z(d); return filt(R.standard_normal(len(t)), tief, hoch) * np.exp(-t * ab) * np.minimum(t / an, 1)
def sinus(d, f, ab, fall=0., an=.001): t = z(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + fall * np.exp(-t * 30))) / SR) * np.exp(-t * ab) * np.minimum(t / an, 1)
def misch(*q):
    n = max(int(o * SR) + len(x) for x, o, _ in q); y = np.zeros(n)
    for x, o, l in q: i = int(o * SR); y[i:i + len(x)] += x * l
    return y
def zug(d, f1, f2, q=1.6):
    """Rauschen, dessen Klangfarbe von f1 nach f2 wandert"""
    n = int(d * SR); x = R.standard_normal(n); y = np.zeros(n); k = 512; w = np.hanning(k * 2)
    for i in range(0, n - 2 * k, k): u = i / n; f = f1 * (f2 / f1) ** u; F = np.fft.rfft(x[i:i + 2 * k] * w); g = np.fft.rfftfreq(2 * k, 1 / SR); y[i:i + 2 * k] += np.fft.irfft(F * np.exp(-(np.log2(np.maximum(g, 1) / f) * q) ** 2), 2 * k)
    return y * np.sin(np.pi * np.linspace(0, 1, n)) ** 1.2
def raum(x, s=.5, l=.18):
    n = len(x) + int(s * SR); ir = R.standard_normal(int(s * SR)) * np.exp(-6.9 * z(s) / s); m = 1 << int(np.ceil(np.log2(n + len(ir)))); h = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(filt(ir, 200, 3200), m), m)[:n]; h *= np.sqrt(np.sum(x ** 2) / max(np.sum(h ** 2), 1e-9)); y = np.zeros(n); y[:len(x)] = x; return y + h * l * 2
def schutt(d, n, f1, f2): return misch(*[(rausch(R.uniform(.03, .09), f1 * R.uniform(.7, 1.3), f2, R.uniform(40, 90)), R.uniform(0, 1) ** 1.6 * d, R.uniform(.2, 1)) for _ in range(n)])
def holz(f, d=.25): return sinus(d, f, 26, .1) + .6 * sinus(d, f * 2.7, 40) + .35 * sinus(d, f * 4.4, 60) + .5 * rausch(d, 700, 4000, 70)
def zup(f, d=1.4, h=1.0): return zupf(S, f, d, h)
L = {}
L["tick"] = [(rausch(.04, 1800, 6000, 140) + .5 * sinus(.04, 1500 * q, 90), -30) for q in (1, 1.08)]
L["ja"] = [(misch((holz(420), 0, .7), (amboss(R, 1400, .4, .3), .01, .35)), -22)]
L["nein"] = [(misch((holz(150), 0, 1), (holz(120), .09, .8)), -23)]
L["karte"] = [(misch((zug(.13, 900 * q, 4200), 0, 1.4), (rausch(.05, 1500, 7000, 90), .09, .7)), -26) for q in (1, 1.2, .85)]
L["spiel"] = [(misch((zug(.16, 600 * q, 3000), 0, 1.4), (holz(260 * q), .10, .5)), -24) for q in (1, 1.15)]
L["seite"] = [(misch((zug(.28, 1800, 5200), 0, 1.0), (rausch(.06, 1200, 6000, 60), .2, .5)), -27)]
L["schritte"] = [(raum(misch(*[(rausch(.1, 150, 1400, 45) + .6 * sinus(.1, 80, 40), i * .15, .8 + .2 * (i % 2)) for i in range(3)])), -25)]
L["lohn"] = [(misch(*[(amboss(R, f, .5, .5), i * .055, .8) for i, f in enumerate((2100, 2500, 2300, 2900))]), -27)]
L["schaerfen"] = [(raum(misch((zug(.45, 2600, 6800, 3), 0, 1.5), (amboss(R, 1900, 1.2, .8), .36, .7))), -24)]
L["fund"] = [(raum(misch((glocke(S, hz("E4"), 2.5), 0, .6), (glocke(S, hz("G4"), 2.5), .14, .5), (glocke(S, hz("F#5"), 2.5), .30, .4)), 1.2, .25), -24)]
L["ader"] = [(raum(misch((zug(.6, 200, 1800), 0, .8), (zup(hz("E3")), .1, .7), (zup(hz("B3")), .2, .6), (zup(hz("G4")), .3, .6), (glocke(S, hz("E5"), 2), .4, .25)), 1.0, .22), -23)]
L["heilen"] = [(raum(misch(*[(ton(S, hz(q), 1.0, floete, .1, .6, .005, 2), i * .11, .6) for i, q in enumerate(("G4", "B4", "D5"))]), 1.0, .3), -26)]
L["hieb"] = [(misch((zug(.16, 500 * q, 2600), 0, .8), (pauke(R, 78 * q, .35, 1.2), .09, 1.0), (rausch(.18, 300, 3200, 34), .09, .9), (schutt(.18, 5, 900, 5000), .12, .35)), -19) for q in (1, 1.12, .9)]
L["schwer"] = [(raum(misch((pauke(R, 52 * q, .8, 1.4), 0, 1.2), (rausch(.35, 150, 2400, 16), 0, 1.0), (schutt(.45, 14, 700, 4500), .05, .5)), .6, .15), -17) for q in (1, .9)]
L["block"] = [(misch((amboss(R, 480 * q, .45, .6), 0, .8), (pauke(R, 110, .25, .8), 0, .6)), -22) for q in (1, 1.1)]
L["deckung"] = [(misch((zug(.2, 300, 900), 0, .8), (amboss(R, 330, .6, .25), .08, .6), (holz(180), .08, .5)), -25)]
L["riss"] = [(misch(*[(rausch(.03, 1600, 8000, 120), o, l) for o, l in zip(np.sort(R.uniform(0, .16, 7)), R.uniform(.4, 1, 7))]), -24) for _ in range(3)]
L["bruch"] = [(raum(misch((rausch(.05, 2000, 9000, 60), 0, 1), (pauke(R, 46, 1.2, 1.4), .02, 1.3), (rausch(.6, 120, 2200, 9), .02, 1.0), (schutt(.8, 26, 600, 5000), .06, .6), (amboss(R, 300, 1.0, .5), .02, .3)), .9, .2), -16)]
L["stuetze"] = [(raum(misch((zug(.12, 400, 900), 0, .5), (holz(140, .4), .07, 1), (pauke(R, 74, .4, .6), .07, .8), (holz(210), .16, .35))), -21) for _ in range(2)]
L["splitter"] = [(misch(*[(holz(R.uniform(260, 700), .12), o, R.uniform(.4, 1)) for o in np.sort(R.uniform(0, .22, 8))]), -23) for _ in range(2)]
L["staub"] = [(misch((zug(.35, 700, 260), 0, 1.2), (schutt(.2, 5, 1500, 6000), .02, .15)), -27)]
L["verpufft"] = [(raum(misch((zug(.22, 300, 2400), 0, .8), (pauke(R, 60, .9, .8), .14, 1.1), (rausch(.7, 180, 3000, 8, .01), .14, 1.1)), .8, .2), -17)]
L["licht"] = [(raum(misch((zug(.2, 800, 2600), 0, .5), (glocke(S, hz("B5"), 1.2, .4), .04, .4))), -28)]
L["zug"] = [(raum(misch((glocke(S, hz("E4"), 1.6, .4), 0, .6), (holz(300), 0, .4)), .8, .2), -27)]
L["schmerz"] = [(misch((pauke(R, 66 * q, .5, 1.2), 0, 1.2), (rausch(.22, 200, 1600, 24), 0, 1.0), (amboss(R, 260, .4, .3), 0, .3)), -18) for q in (1, .92)]
L["gegner"] = [(misch((zug(.24, 260, 1300), 0, 1.2), (sinus(.3, 90, 9, .4), .02, .5)), -24) for _ in range(2)]
L["zauber"] = [(raum(misch((ton(S, hz("E3"), .7, chor("u"), .1, .4, .01, 3), 0, .7), (ton(S, hz("F3"), .7, chor("u"), .1, .4, .01, 3), .05, .6), (zug(.5, 1600, 500), 0, .4)), .9, .3), -25)]
L["tot"] = [(raum(misch((schutt(.7, 30, 400, 3800), 0, .8), (pauke(R, 50, .9, .8), .05, 1.0), (rausch(.7, 120, 1500, 7), 0, .7)), .8, .2), -19)]
L["sieg"] = [(raum(misch(*[(ton(S, hz(q), d, blech, .04, .4, .003, 3), o, l) for q, o, d, l in (("E4", 0, .5, .6), ("G4", .18, .5, .6), ("B4", .36, 1.6, .7), ("E4", .36, 1.6, .5), ("G3", .36, 1.6, .5))], (pauke(R, 58, 1.2, .8), .36, .8)), 1.4, .25), -21)]
L["fall"] = [(raum(misch((glocke(S, hz("E3"), 4.5), 0, .8), (glocke(S, hz("F2"), 4.5), .9, .8), (ton(S, hz("E2"), 3.5, chor("o"), .6, 1.6, .003, 4), .2, .8)), 2.0, .3), -21)]
L["tief"] = [(raum(misch((pauke(R, 40, 1.8, .5), 0, 1.2), (zug(1.4, 500, 90), 0, 1.0), (glocke(S, hz("E2"), 3), .3, .4)), 1.6, .3), -20)]
L["trinken"] = [(raum(misch((holz(520, .1), 0, .6), *[(sinus(.12, 330 + 55 * i, 22, -.35, .008), .12 + i * .13, .9) for i in range(4)], (zug(.5, 500, 1500), .1, .22), (glocke(S, hz("B5"), .9, .5), .62, .22)), .5, .14), -23)]
L["eis"] = [(raum(misch((rausch(.05, 3000, 9000, 70), 0, .8), *[(amboss(R, f, .5, .5), .02 + i * .05, .4) for i, f in enumerate((2600, 3100, 3700))], (zug(.5, 5200, 2400, 2.4), .04, .5)), .8, .25), -25)]
L["feuer"] = [(raum(misch((zug(.7, 220, 900), 0, 1.3), (schutt(.6, 16, 900, 5200), .1, .3), (pauke(R, 60, .6, .7), 0, .6)), .6, .16), -22)]
L["relikt_ping"] = [(raum(misch((amboss(R, 1760, .7, .35), 0, .6), (glocke(S, hz("E6"), 1.0, .4), .01, .35)), .5, .15), -28)]
L["hitstop"] = [(misch((pauke(R, 38, .7, 1.6), 0, 1.4), (rausch(.12, 90, 900, 40), 0, .8)), -16)]
L["combo"] = [(raum(misch(*[(glocke(S, hz(q), 1.1, .5), i * .05, .5) for i, q in enumerate(("E5", "G5", "B5"))]), .7, .2), -27)]
L["fluch"] = [(raum(misch((zug(.9, 1500, 380, 2.4), 0, 1.0), (ton(S, hz("E2"), .9, chor("u"), .2, .5, .012, 4), 0, .7), (ton(S, hz("F2"), .9, chor("u"), .2, .5, .012, 4), .04, .6), (schutt(.6, 8, 1500, 6000), .1, .2)), 1.0, .3), -24)]
L["vorausschau"] = [(raum(misch((zug(.2, 1500, 4800), 0, .8), (zug(.2, 1700, 5200), .12, .8), (glocke(S, hz("G5"), .9, .3), .16, .25)), .5, .16), -27)]
L["truhe"] = [(raum(misch((holz(160, .3), 0, .9), (amboss(R, 900, .3, .5), .03, .5), (zug(.4, 240, 700), .14, .8), *[(glocke(S, hz(q), 1.8, .5), .42 + i * .08, .4) for i, q in enumerate(("B4", "E5", "G5"))]), 1.0, .24), -23)]
L["toast"] = [(raum(misch(*[(ton(S, hz(q), .8, floete, .03, .5, .003, 2), i * .09, .6) for i, q in enumerate(("E4", "G4", "B4"))], (glocke(S, hz("E5"), 1.2, .4), .27, .25)), .8, .22), -27)]
L["brennend"] = [(raum(misch((zug(.9, 300, 1300), 0, 1.0), (schutt(.8, 22, 1500, 7000), .05, .4), (pauke(R, 55, .7, .6), 0, .6)), .6, .16), -23)]
L["amboss"] = [(raum(misch((amboss(R, 620, 1.3, 1.0), 0, 1.0), (pauke(R, 82, .4, .9), 0, .9), (amboss(R, 1240, .9, .5), .01, .4), (schutt(.3, 8, 2500, 8000), .03, .25)), .8, .2), -19)]
L["fang"] = [(raum(misch((pauke(R, 44, .9, 1.6), 0, 1.3), (amboss(R, 210 * q, .9, .5), 0, .7), (schutt(.5, 22, 500, 4200), .02, .6), (rausch(.08, 400, 3600, 40), 0, .9)), .7, .18), -17) for q in (1, 1.1)]
L["klopf"] = [(raum(misch((holz(118 * q, .22), 0, 1.2), (holz(176 * q, .16), 0, .5), (amboss(R, 620, .22, .25), .004, .16)), .5, .16), -19) for q in (1, .96)]
L["tuer"] = [(raum(misch((zug(.5, 420, 980, 5), 0, 1.1), (zug(.32, 700, 1300, 6), .22, .7), (holz(130, .3), .52, .8)), .9, .25), -22)]
L["stempel"] = [(misch((pauke(R, 92, .22, 1.2), 0, 1.1), (holz(210, .12), 0, .8), (rausch(.05, 500, 3200, 70), 0, .7)), -19)]
# Das Zeichen von unten: dreimal kurz, einmal lang. Titel, Abstieg, Auftritt des Waechters
L["klopfzeichen"] = [(raum(misch(*[(misch((holz(96, .3), 0, 1.1), (pauke(R, 54, .5, .7), 0, .9)), o, .85) for o in (0, .26, .52)], (misch((holz(84, .5), 0, 1.0), (pauke(R, 42, 1.6, 1.0), 0, 1.3)), .98, 1.15)), 1.8, .34), -20)]
# Jost. Neues immer ans Ende, sonst klingen durch den gemeinsamen Zufall alle Geraeusche danach anders
def knistern(d, n): return misch(*[(rausch(.018, 2200, 8500, 260), o, l) for o, l in zip(np.sort(R.uniform(0, d, n)), R.uniform(.25, 1, n))])
L["glut"] = [(misch((zug(.26, 260 * q, 760), 0, .7), (knistern(.26, 7), .02, .8)), -33) for q in (1, 1.15, .9)]
L["meiler"] = [(misch((holz(130 * q, .2), 0, .9), (pauke(R, 64, .3, .7), .01, .8), (zug(.3, 900, 320), .07, .9), (schutt(.22, 9, 350, 2200), .08, .5)), -23) for q in (1, 1.1)]
L["aufbruch"] = [(raum(misch((schutt(.3, 14, 300, 2600), 0, .7), (pauke(R, 58, .6, .8), .03, .9), (zug(.6, 240, 1500), .05, 1.1), (knistern(.6, 18), .08, .6), (zup(hz("E3")), .12, .5), (zup(hz("G4")), .2, .5)), .8, .2), -22)]
L["qualm"] = [(raum(zug(.55, 520 * q, 190, 1.2), .5, .16), -28) for q in (1, 1.12)]
L["insfeuer"] = [(raum(misch((amboss(R, 300, .7, .4), 0, .7), (pauke(R, 40, 1.4, 1.2), .04, 1.3), (zug(1.3, 160, 1250, 1.1), .02, 1.7), (knistern(1.2, 46), .1, .8), (rausch(.9, 90, 900, 4, .05), .05, .8)), 1.1, .24), -17)]
# Hedwig: das Lot an der Kette, ein Pflock im Fels, die Summe geht auf, der Berg irrt sich
def kette(d, n, q=1): return misch(*[(amboss(R, f * q, .16, .3), o, l) for f, o, l in zip(R.uniform(1300, 2900, n), np.sort(R.uniform(0, d, n)), R.uniform(.25, .8, n))])
L["lot"] = [(raum(misch((zug(.34, 260 * q, 900, 2), 0, 1.0), (kette(.3, 7, q), .02, .5), (glocke(S, hz("E3") * q, 1.1, .5), .12, .4)), .6, .16), -26) for q in (1, 1.06)]
L["pflock"] = [(raum(misch((holz(190 * q, .2), 0, 1.0), (amboss(R, 520 * q, .35, .5), .004, .7), (pauke(R, 78, .3, .8), .01, .8), (schutt(.2, 7, 500, 3600), .03, .35)), .5, .14), -21) for q in (1, 1.08, .94)]
L["landung"] = [(raum(misch((holz(420, .06), 0, .6), (glocke(S, hz("E5"), 1.3, .4), .02, .6), (glocke(S, hz("B5"), 1.5, .4), .09, .55), (amboss(R, 1320, .5, .35), .02, .3)), .8, .2), -24)]
L["irrt"] = [(raum(misch((pauke(R, 41, 1.6, 1.0), 0, 1.3), (zug(1.2, 900, 170, 2.2), 0, 1.0), (ton(S, hz("E2"), 1.4, chor("o"), .1, .7, .02, 4), .05, .7), (ton(S, hz("A2") * 1.03, 1.4, chor("o"), .3, .7, .02, 4), .2, .5), (kette(1.0, 16, .8), .1, .5), (glocke(S, hz("B4"), 2.0, .4), .55, .45)), 1.3, .3), -18)]
# Pirmin: Fluegel, Zwitschern, die Pfeife, der Kaefig
def tschilp(f, d=.07, hoch=1.5): t = z(d); w = f * (1 + (hoch - 1) * np.sin(np.pi * t / d)); return np.sin(2 * np.pi * np.cumsum(w) / SR) * np.sin(np.pi * t / d) ** .8
def flattern(d, n, q=1): return misch(*[(zug(.075, 700 * q * w, 260 * q, 1.4), i * d / n, 1 - .5 * i / n) for i, w in enumerate(R.uniform(.85, 1.2, n))])
L["fluegel"] = [(misch((flattern(.36, 5, q), 0, 1.2), (tschilp(2900 * q, .05), .03, .10)), -29) for q in (1, 1.12, .9)]
L["piep"] = [(raum(misch((tschilp(2600 * q, .07), 0, .5), (tschilp(3100 * q, .06, 1.3), .10, .45), (tschilp(2800 * q, .09, 1.6), .19, .4)), .5, .2), -31) for q in (1, 1.1, .92)]
L["pick"] = [(misch((holz(620 * q, .05), 0, 1.0), (rausch(.04, 1500, 6500, 120), 0, .7), (pauke(R, 130, .12, .5), .004, .5)), -24) for q in (1, 1.12, .9)]
L["gesang"] = [(raum(misch(*[(tschilp(hz(n) * 2, .16, 1.12), i * .12, .4) for i, n in enumerate(("E6", "G6", "B6", "A6"))]), 1.0, .3), -31)]
L["pfiff"] = [(raum(misch((ton(S, hz("B5"), .16, floete, .01, .8, .003, 2), 0, .6), (ton(S, hz("E6"), .34, floete, .01, .7, .006, 5), .15, .7), (zug(.4, 3000, 5200, 2), .02, .15)), .9, .26), -28)]
L["gitter"] = [(raum(misch((zug(.3, 900, 1700, 6), 0, .8), (kette(.25, 8, .8), .04, .4), (amboss(R, 760, .5, .4), .27, .7), (flattern(.3, 5), .22, .5)), .7, .2), -23)]
L["kaefigzu"] = [(raum(misch((zug(.16, 1500, 700, 5), 0, .7), (amboss(R, 420, .8, .6), .14, 1.1), (pauke(R, 60, .6, 1.1), .14, 1.2), (amboss(R, 900, .4, .5), .26, .6), (kette(.5, 12, .7), .16, .4)), .8, .2), -18)]
L["biss"] = [(misch((zug(.14, 240 * q, 700, 2), 0, .9), (rausch(.05, 700, 4200, 70), .11, 1.0), (holz(240 * q, .08), .11, .9), (pauke(R, 95, .2, .8), .11, .8)), -21) for q in (1, .9)]
# Schichtende: Funken im Topf, die Ader fuellt sich, der Rang bricht auf, die Kiste, Umdrehen in drei Stufen, eine neue Figur
L["funke"] = [(misch((glocke(S, hz("E6"), .5, .4), 0, .6), (rausch(.02, 3000, 9000, 160), 0, .4)), -33)]
L["balken"] = [(misch((zup(hz("E4")), 0, .8), (glocke(S, hz("E5"), .4, .35), .002, .35)), -28)]
L["rang"] = [(raum(misch((pauke(R, 40, 1.6, 1.4), 0, 1.3), (rausch(.5, 140, 3200, 9), 0, .9), (schutt(.9, 34, 700, 5600), .03, .6), *[(ton(S, hz(q), d, blech, .03, .5, .003, 3), o, .55) for q, o, d in (("E3", .05, 1.7), ("B3", .05, 1.7), ("E4", .17, 1.6), ("G#4", .29, 1.5), ("B4", .41, 1.7), ("E5", .53, 1.7))], (glocke(S, hz("E6"), 2.0, .4), .55, .3)), 1.5, .26), -17)]
L["kiste"] = [(raum(misch((zug(.4, 240, 900, 5), 0, .8), (holz(120, .4), .10, 1.1), (amboss(R, 760, .6, .5), .12, .6), (zug(.9, 500, 3400), .16, .9), *[(glocke(S, hz(q), 2.0, .5), .24 + i * .07, .45) for i, q in enumerate(("E4", "B4", "E5", "G#5", "B5"))]), 1.2, .26), -20)]
L["dreh1"] = [(misch((zug(.13, 700 * q, 2600), 0, .9), (holz(330 * q, .08), .09, .7), (glocke(S, hz("E5"), .5, .3), .1, .25)), -25) for q in (1, 1.08)]
L["dreh2"] = [(raum(misch((zug(.18, 500, 3000), 0, .9), (pauke(R, 78, .4, .8), .12, .8), *[(glocke(S, hz(q), 1.4, .5), .13 + i * .07, .5) for i, q in enumerate(("G4", "B4", "D5", "G5"))]), .9, .24), -21)]
L["dreh3"] = [(raum(misch((pauke(R, 38, 1.8, 1.5), .1, 1.4), (rausch(.3, 300, 6000, 14), .1, .8), (zug(.2, 400, 4200), 0, .8), (schutt(.8, 26, 1500, 8000), .14, .4), *[(ton(S, hz(q), 1.9, blech, .02, .7, .004, 3), .12, .5) for q in ("E3", "B3", "E4", "G#4")], *[(glocke(S, hz(q), 2.4, .5), .2 + i * .08, .5) for i, q in enumerate(("E5", "G#5", "B5", "E6", "G#6"))]), 1.8, .3), -16)]
L["beben"] = [(raum(misch((pauke(R, 42, .9, .7), 0, .9), (pauke(R, 45, .8, .7), .24, 1.0), (pauke(R, 48, .7, .8), .46, 1.1), (zug(1.0, 180, 1700, 1.6), 0, 1.0), (schutt(.9, 20, 400, 3000), .05, .4)), .7, .2), -21)]
L["figur"] = [(raum(misch((zug(1.1, 160, 2600, 1.3), 0, 1.0), (pauke(R, 36, 2.2, 1.4), 1.05, 1.5), (rausch(.4, 200, 5000, 10), 1.05, .7), *[(ton(S, hz(q), 2.4, blech, .05, .8, .004, 3), 1.05, .55) for q in ("E3", "B3", "E4", "G4", "B4")], *[(ton(S, hz(q), 2.2, chor("a"), .2, .9, .005, 4), 1.1, .5) for q in ("E4", "B4")], (glocke(S, hz("E5"), 3.0, .5), 1.1, .5)), 2.0, .32), -38)]
ALT = set(L)      # bis hier zaehlt fuer die Lautstaerke die erste Viertelsekunde, danach die lauteste: Sonst wird alles, was leise anfaengt, viel zu laut
# Auftritte der Waechter: jeder kuendigt sich selbst an. Die Klopferin nimmt das Klopfzeichen
def ruck(x): return x[::-1] * np.linspace(0, 1, len(x)) ** 1.5
def gl(weg, d, teile, an=.2, ab=.6, st=3): return gleit(S, weg, d, teile, an, ab, st)
L["auftritt_foerdermaschine"] = [(raum(misch((kette(.7, 16, .7), 0, .6), (pauke(R, 42, 1.4, 1.2), .55, 1.3), (amboss(R, 280, 1.0, .8), .55, .7), (gl([(0, 520), (.15, 740), (.8, 760), (1, 600)], 1.5, floete, .06, .4), .75, .35), (gl([(0, 655), (.15, 930), (.8, 955), (1, 750)], 1.5, floete, .06, .4), .75, .3), (rausch(1.5, 2500, 8000, 2.2, .05), .75, .35)), 1.2, .26), -16)]
L["auftritt_alter_mann"] = [(raum(misch((schutt(1.6, 34, 250, 2200), 0, .5), (gl([(0, 98), (.4, 92), (1, 65)], 2.2, chor("o"), .3, .9, 5), .1, 1.3), (gl([(0, 104), (.4, 97), (1, 69)], 2.0, chor("o"), .4, .9, 4), .3, .8), (pauke(R, 38, 1.8, .8), .0, 1.2), (pauke(R, 40, 1.8, .8), 1.3, 1.0)), 1.6, .3), -16)]
L["auftritt_mundloch"] = [(raum(misch((zug(1.5, 170, 1500, 1.3), 0, 1.6), (ruck(rausch(1.4, 200, 1800, 3)), .1, .9), (gl([(0, 70), (1, 140)], 1.4, chor("u"), .8, .1, 4), .05, .8), (pauke(R, 36, 1.8, 1.4), 1.5, 1.6), (rausch(.4, 90, 700, 10), 1.5, .8)), 1.0, .24), -16)]
L["auftritt_turmuhr"] = [(raum(misch(*[(holz(900 if i % 2 else 760, .05), i * .22, .55) for i in range(5)], (zug(.3, 700, 1500, 5), .85, .5), (glocke(S, hz("E3"), 3.5), 1.1, 1.0), (glocke(S, hz("F3") * 1.01, 3.2), 1.85, .8), (pauke(R, 46, 1.2, .5), 1.1, .6)), 1.8, .3), -16)]
L["auftritt_buergermeister"] = [(raum(misch((pauke(R, 92, .22, 1.2), 0, 1.1), (holz(210, .12), 0, .8), (pauke(R, 86, .3, 1.3), .34, 1.3), (holz(180, .16), .34, 1.0), *[(ton(S, hz(q) * w, 1.5, harmonium, .05, .5, .004, 2), .6, .42) for q, w in (("A2", 1), ("C4", 1), ("E4", .985), ("G#4", 1.02))]), 1.0, .24), -16)]
L["auftritt_letzte_bahn"] = [(raum(misch(*[(amboss(R, 1480 if i % 2 else 1430, .5, .6), i * .075, .7) for i in range(12)], *[(pauke(R, 66, .25, 1.4), .5 + i * .16 - .006 * i * i, .5 + .06 * i) for i in range(9)], (zug(1.7, 260, 1700, 1.3), .2, 1.2), (gl([(0, 1900), (.5, 2300), (1, 2150)], .8, floete, .1, .3), 1.1, .10)), 1.0, .24), -16)]
L["auftritt_krake"] = [(raum(misch((zug(1.6, 130, 520, 1.6), 0, 1.4), *[(sinus(.16, R.uniform(120, 260), 14, -.5, .01), o, .6) for o in np.sort(R.uniform(.1, 1.5, 11))], (gl([(0, 62), (.5, 87), (.7, 82), (1, 58)], 2.0, streicher(700), .3, .8, 4), .1, 1.0), (gl([(0, 66), (.5, 92), (.7, 90), (1, 61)], 2.0, streicher(700), .4, .8, 3), .15, .7), (pauke(R, 40, 1.4, .6), 1.5, 1.2)), 1.3, .3), -16)]
L["auftritt_heimkehr"] = [(raum(misch((glocke(S, hz("D4"), 2.4, .8), 0, .7), (glocke(S, hz("D4"), 3.0, .8), .32, .8), (zug(.9, 320, 520, 7), .5, .9), (zug(.7, 420, 300, 7), 1.3, .7), (rausch(2.0, 200, 1500, 1.6, .7), .3, .5), (ton(S, hz("D2"), 2.0, chor("o"), .5, .9, .004, 5), .5, .9)), 1.6, .3), -16)]
L["auftritt_wal"] = [(raum(misch((gl([(0, 110), (.3, 220), (.6, 196), (1, 98)], 3.0, chor("u"), .5, 1.1, 5), 0, 1.4), (gl([(0, 220), (.3, 440), (.6, 392), (1, 196)], 2.8, floete, .5, 1.1, 3), .1, .35), (pauke(R, 34, 2.4, .5), .3, 1.4), (rausch(2.4, 150, 1100, 1.3, .9), .2, .5)), 2.2, .36), -16)]
L["auftritt_sonne"] = [(raum(misch((ruck(misch(*[(glocke(S, hz(q), 1.8, .8), 0, .4) for q in ("E5", "B5", "F#6")])), 0, 1.0), (zug(1.8, 300, 3800, 1.2), 0, .9), (pauke(R, 40, 1.8, 1.0), 1.75, 1.4), (rausch(1.0, 140, 2600, 4), 1.75, .8), *[(ton(S, hz(q), 1.6, blech, .03, .8, .003, 3), 1.75, .4) for q in ("E3", "B3", "F#4")]), 1.6, .3), -16)]
L["auftritt_himmelsschmied"] = [(raum(misch(*[(amboss(R, f, 1.8, 1.0), o, l) for f, o, l in ((420, 0, .8), (420, .42, .9), (330, .98, 1.3))], *[(pauke(R, 56 - 6 * i, 1.0, 1.4), o, .8 + .3 * i) for i, o in enumerate((0, .42, .98))], (schutt(.7, 26, 2500, 9000), 1.0, .4), (ton(S, hz("E2"), 1.8, blech, .04, .9, .003, 4), .98, .6)), 1.5, .28), -16)]
# Ein Brocken stellt sich in den Weg, ein Waechter faellt
L["brocken"] = [(raum(misch((pauke(R, 44, 1.2, 1.4), 0, 1.3), (schutt(.6, 18, 350, 3000), .03, .5), (ton(S, hz("E2"), 1.3, chor("o"), .08, .7, .006, 4), .04, .8), (ton(S, hz("F2"), 1.2, chor("o"), .15, .7, .006, 4), .08, .6)), 1.0, .24), -17)]
L["waechterfall"] = [(raum(misch((pauke(R, 34, 2.6, 1.6), 0, 1.7), (rausch(2.4, 80, 1500, 2.0), 0, 1.0), (schutt(2.2, 80, 300, 4200), .05, .6), (pauke(R, 40, 1.8, 1.2), .55, 1.1), (pauke(R, 37, 2.0, 1.2), 1.1, 1.0), (glocke(S, hz("E2"), 5.0), .1, .9), (gl([(0, 165), (1, 82)], 2.4, chor("a"), .1, 1.2, 5), .1, .6)), 2.4, .34), -14.5)]
# Der Foerderkorb, eine neue Sohle, das Gestein verrutscht
def korb(ab): v = np.linspace(.16, .09, 12) if ab else np.linspace(.09, .16, 12); o = np.cumsum(v); return misch((kette(.4, 10, .6), 0, .5), (zug(1.9, 900 if ab else 260, 230 if ab else 1000, 2.2), .1, 1.3), *[(holz(130 + 18 * (i % 2), .12), q, .38) for i, q in enumerate(o)], (pauke(R, 58, .6, .9), .02, .7), (amboss(R, 340, .7, .4), .02, .4), (pauke(R, 50, .9, 1.1), o[-1] + .25, 1.0), (kette(.25, 7, .6), o[-1] + .26, .4))
L["korb_ab"] = [(raum(korb(True), 1.2, .26), -21)]
L["korb_auf"] = [(raum(korb(False), 1.2, .26), -21)]
L["sohle"] = [(raum(misch((glocke(S, hz("E2"), 5.0), .1, 1.0), (glocke(S, hz("F2"), 4.0, .4), .5, .35), (gl([(0, 164), (1, 123)], 2.4, chor("u"), .8, 1.2, 4), .1, .5), (rausch(2.2, 150, 700, 1.4, .8), 0, .3)), 2.4, .36), -22)]
L["verwerfung"] = [(raum(misch((zug(.9, 190, 90, 2), 0, 1.6), (schutt(1.1, 44, 250, 2800), 0, .7), (pauke(R, 40, 1.2, 1.2), .5, 1.2), (zug(.5, 520, 340, 7), .15, .7), (rausch(.6, 90, 900, 6), .5, .7)), 1.0, .24), -18)]
# Orte: Ladenglocke, Lagerfeuer, Herzstueck, Schlussstein, Besen, die Lampe geht aus
L["laden"] = [(raum(misch((zug(.35, 480, 800, 6), 0, .5), *[(amboss(R, f, .7, .3), o, .5) for f, o in ((2350, .12), (2790, .21), (2350, .33), (2790, .46))]), .7, .2), -25)]
L["lager"] = [(raum(misch((zug(.5, 240, 700), 0, .7), (knistern(1.8, 40), .1, .9), (rausch(1.7, 120, 700, 1.6, .3), .1, .5), (holz(230, .12), .55, .3)), .6, .16), -26)]
L["herzschlag"] = [(raum(misch(*[(pauke(R, f, .5, .35), o, l) for f, o, l in ((46, 0, 1.0), (40, .22, .75), (46, .95, 1.0), (40, 1.17, .75))]), .6, .16), -20)]
L["schlussstein"] = [(raum(misch((zug(.45, 420, 260, 4), 0, .9), (holz(96, .4), .42, 1.1), (pauke(R, 48, 1.0, 1.2), .42, 1.2), (schutt(.3, 9, 600, 3600), .44, .4), (glocke(S, hz("E4"), 2.2, .5), .5, .4), (glocke(S, hz("B4"), 2.0, .4), .5, .25)), 1.0, .24), -19)]
L["besen"] = [(misch(*[(zug(.26, 1500, 3600, 1.4), o, l) for o, l in ((0, 1.0), (.24, .8), (.48, .9))], (schutt(.6, 9, 1800, 7000), .1, .15)), -26)]
L["licht_aus"] = [(raum(misch((zug(.4, 1400, 260, 1.4), 0, 1.2), (gl([(0, 330), (1, 155)], .7, floete, .05, .5), .1, .25), (rausch(.6, 120, 500, 5, .1), .15, .5)), .9, .26), -24)]
def main():
    for n, l in L.items():
        for i, (x, db) in enumerate(l):
            x = filt(x, 45, 11000); w = int(.25 * SR); x = x / np.sqrt(np.mean(x[:w] ** 2)) * 10 ** (db / 20) * 1.8 if n in ALT else x / np.sqrt(np.convolve(x ** 2, np.ones(w) / w, "valid").max()) * 10 ** (db / 20); x[-200:] *= np.linspace(1, 0, 200); sp = np.abs(x).max(); x = np.tanh(x) if sp > .7 else x; schreibe(AUS / "laute" / (n + (f"_{i + 1}" if i else "") + ".wav"), x)
            print(f"{n}{i+1}: {len(x)/SR:.2f}s Sp {np.abs(x).max():.2f}", end="  ")
    print()
main()
