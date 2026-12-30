"""Jeder Waechter hat sein eigenes Stueck: python tools/klang/waechter.py [Name ...]. Dazu je eine Schicht _wut, die unter seinem halben Leben aufbricht.
Beide teilen sich Takt und Harmonie, deshalb baut eine Funktion beide: ruhig(s) und wut(s)."""
from musik import *
from musik import _trommeln, _lauf, _becken, _wellen
def poch(r, f=96, dauer=.5):
    n = int(dauer * SR); t = np.arange(n) / SR; x = sum(a * np.sin(2 * np.pi * f * q * t) * np.exp(-t * d) for q, a, d in ((1, 1, 20), (2.7, .6, 34), (4.4, .35, 50)))
    return x + .5 * filt(r.standard_normal(n), 500, 3500) * np.exp(-t * 70) + np.pad(pauke(r, f * .56, dauer, .7), (0, 0))[:n] * .9
def dampf(r, dauer, tief=1800, hoch=8000): n = int(dauer * SR); u = np.arange(n) / n; return filt(r.standard_normal(n), tief, hoch) * np.minimum(u / .04, 1) * (1 - u) ** 1.8
def schwall(s, f, dauer, teile, stimmen=4): x = ton(s, f, dauer, teile, dauer * .85, .06, .004, stimmen); return x * np.linspace(.1, 1, len(x)) ** 1.5
def wirbel(s, b, ab, schritte, je, f=64, laut=.2):
    for i in range(schritte): s.rein(pauke(s.r, f + 5 * i, .5, 1.4), b, ab + i * je, laut + .045 * i, .2, .25)
def foerdermaschine():
    """Kolben, Ketten, Dampf. Die Melodie muss gegen die Maschine an"""
    f = "Em Em F Em Em Em C B Em F Em F Am F#o C B Em C G D Am F F#o B".split(); bau = (31, 100, 4, 24); s = Spur(*bau)
    flaeche(s, f, streicher(500), .07, .2, .5, 0)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1
        for i, l in ((0, 1.15), (2, 1.0), (2.5, .55)): s.rein(pauke(s.r, 44, 1.0, 1.3), b, i, .62 * l, 0, .25)
        for i in (1, 3): s.rein(amboss(s.r, 290 if i == 1 else 250, 1.0, .9), b, i, .24, -.45 if i == 1 else .45, .35)
        for i, m in enumerate((1, 0, 1, 1, 1.0595 if b % 4 == 2 else 1, 0, 1.5, 1)):
            if m: s.rein(ton(s, g * m, .5 * s.beat * .8, blech, .012, .06, 0, 3, .004), b, i * .5, .34 if i % 4 == 0 else .24, -.15, .25)
        for i in range(16): s.rein(rahmen(s.r, 2400 if i % 2 else 1500, 40, .15), b, i / 4, .13 if i % 4 == 2 else .07, .5 if i % 2 else -.5, .1)
        if b % 2: s.rein(dampf(s.r, 1.1), b, 3, .13, .6, .4)
        if b % 4 == 3: s.rein(gleit(s, [(0, 900), (.6, 1250), (1, 1180)], 1.3, floete, .1, .5, 3, .012), b, 2, .035, .7, 1.0)
        if b % 8 == 7: wirbel(s, b, 2.5, 6, .25)
    l = ["E3 - G3 - F#3 - D3 -", "E3 - - - - - B2 -", "C3 - E3 - G3 - E3 -", "D#3 - - - F#3 - . ."]; m = ["E4 - G4 - F#4 - D4 -", "F4 - - - A4 - F4 -", "E4 - G4 - B4 - G4 -", "F4 - A4 - C5 - A4 -", "C5 - B4 - A4 - E4 -", "C5 - A4 - F#4 - A4 -", "G4 - E4 - C4 - E4 -", "D#4 - - - F#4 - - -"]
    n = ["B4 - G4 - E4 - G4 -", "C5 - B4 - G4 - E4 -", "D5 - B4 - G4 - D4 -", "A4 - F#4 - D4 - F#4 -", "E5 - C5 - A4 - E4 -", "F4 - A4 - C5 - F5 -", "E5 - C5 - A4 - F#4 -", "D#5 - - - B4 - - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .2, blech, .04, .15, .003, 4), .30, 4, .1, .4, .5); lied(s, m, lambda h, d: ton(s, h, d + .2, blech, .04, .15, .003, 4), .24, 8, .1, .45, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, streicher(1600), .04, .15, .004, 4), .20, 8, -.2, .4, .5); lied(s, n, lambda h, d: ton(s, h, d + .25, chor("o"), .06, .2, .005, 4), .36, 16, -.1, .6, .5); lied(s, n, lambda h, d: ton(s, h * .5, d + .2, blech, .04, .15, .003, 4), .22, 16, .2, .4, .5)
    s.fertig("waechter_foerdermaschine", -20, 1.9, 2800); s = Spur(131, *bau[1:]); flaeche(s, f, chor("a"), .30, .1, .4, 0, 2, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; ak = AK[a][1].split()
        for i in range(8): s.rein(pauke(s.r, 58, .5, 1.5), b, i * .5, .34 if i % 2 == 0 else .20, .2, .2)
        for i in range(16): s.rein(ton(s, g * (2 if i % 4 == 3 else 1), s.beat / 4 * .85, streicher(2200), .006, .03, 0, 2), b, i / 4, .20 if i % 4 == 0 else .13, .4, .25)
        for i, q in ((0, 2), (1.5, 1), (3, 2)): s.rein(ton(s, hz(ak[q]) * 2, .55, blech, .02, .2, .003, 4), b, i, .26, .1, .5)
        if b % 4 == 0: _becken(s, b, 0, .5); s.rein(dampf(s.r, 1.8, 900), b, 0, .25, 0, .4)
    s.fertig("waechter_foerdermaschine_wut", -23.2, 2.0, 3000, True)
def wal():
    """Fast steht es still. Etwas sehr Grosses singt, und es kommt naeher"""
    f = "Dm Dm Bb C Dm F Gm Am Bb Gm Bb Am".split(); bau = (32, 54, 4, 12); s = Spur(*bau); T = 4 * s.beat
    flaeche(s, f, chor("u"), .26, 1.6, 2.2, .9, .5, 5); flaeche(s, f, streicher(600), .09, 1.8, 2.2, 0); _wellen(s, .05, 2)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1
        s.rein(pauke(s.r, 34, 2.6, .5), b, 0, 1.0, 0, .7); s.rein(pauke(s.r, 37, 1.8, .4), b, .75, .45, 0, .7); s.rein(pauke(s.r, 36, 2.0, .4), b, 2.5, .38, 0, .7)
        s.rein(ton(s, g, T + 1, blech, 1.2, 1.2, .002, 4), b, 0, .16, 0, .5)
        if b % 3 == 1: s.rein(glocke(s, hz("D2"), 7, .5), b, 2, .26, .5, 1.0)
        for i in s.r.choice(16, 2, replace=False): s.rein(gleit(s, [(0, s.r.uniform(900, 1500)), (1, s.r.uniform(500, 800))], .5, floete, .05, .4, 1), b, i * .25, .018, s.r.uniform(-.9, .9), 1.4)
    for b, i, w, d, l in ((0, 2, ((0, 147), (.25, 220), (.6, 196), (1, 131)), 5.0, -.4), (2, 1, ((0, 233), (.3, 294), (.7, 175), (1, 165)), 5.4, .5), (4, 1, ((0, 147), (.2, 175), (.5, 330), (1, 262)), 5.0, -.5), (6, 0, ((0, 392), (.4, 294), (.7, 311), (1, 147)), 6.2, .3), (8, 1, ((0, 233), (.2, 349), (.6, 294), (1, 196)), 5.6, -.3), (10, 0, ((0, 294), (.3, 440), (.5, 415), (1, 110)), 7.0, .2)):
        s.rein(gleit(s, w, d, lambda q, k: (1, .5, .5, .22, .16, .1)[k - 1] if k < 7 else 0, .7, 1.8, 4, .006), b, i, .30, l, 1.2); s.rein(gleit(s, [(u, q * .5) for u, q in w], d, chor("o"), .9, 1.8, 3), b, i + .3, .22, -l, 1.3)
    l = ["D3 - - F3 - - E3 C3", "D3 - - - - - . .", "Bb2 - - D3 - - F3 G3", "A3 - - - E3 - - -"]; lied(s, l, lambda h, d: ton(s, h, d + 1.0, blech, .3, .8, .003, 5), .30, 4, .1, .7, .5); lied(s, ["D4 - - F4 - - E4 C4", "D4 - - G4 - - F4 D4", "F4 - - Bb4 - - A4 F4", "E4 - - C4 - - - -"], lambda h, d: ton(s, h, d + 1.0, streicher(1500), .3, .8, .005, 5), .26, 8, -.1, .8, .5)
    s.fertig("waechter_wal", -20.5, 5.5, 2300); s = Spur(132, *bau[1:]); flaeche(s, f, chor("a"), .34, .5, 1.0, 0, 1, 5)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 100 else 1; ak = AK[a][1].split()
        for i in range(16): s.rein(ton(s, g * (1, 1, 1.5, 1, 2, 1, 1.5, 1)[i % 8], s.beat / 4 * .9, streicher(1500), .01, .05, 0, 3), b, i / 4, .26 if i % 4 == 0 else .16, -.3, .3)
        for i, l_ in ((0, 1), (.75, .6), (1.5, .7), (2, 1), (2.75, .6), (3, .7), (3.5, .8)): s.rein(pauke(s.r, 47, .9, 1.2), b, i, .5 * l_, .1, .4)
        s.rein(ton(s, hz(ak[2]) * 2, T * .9, blech, .5, .8, .004, 5), b, 0, .22, .1, .7); _becken(s, b, 0, .35)
        if b % 4 == 3: wirbel(s, b, 2, 8, .25, 44, .22)
    lied(s, ["D5 - - F5 - - E5 C5", "D5 - - - A4 - - -", "D5 - - F5 - - Bb5 A5", "G5 - - E5 - - C5 -"] * 3, lambda h, d: ton(s, h, d + .6, blech, .08, .5, .004, 5), .24, 0, .1, .7, .5); s.fertig("waechter_wal_wut", -22, 3.4, 2700, True)
def klopferin():
    """Alles waechst aus ihrem Zeichen: dreimal kurz, einmal lang. Dazwischen hoert man, wie still es ist"""
    f = "Em Em Cj Em Em Em F B Em Cj Am Em F F#o Cj B Em C G D Am F F#o B Em Cj F B".split(); bau = (33, 116, 4, 28); s = Spur(*bau); T = 4 * s.beat; ruf = ((0, 1), (.5, 1), (1, 1), (2, 1.5))
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1; ak = AK[a][1].split(); stufe = 0 if b < 8 else 1 if b < 16 else 2
        for i, l in ruf: s.rein(poch(s.r, 84 if i == 2 else 98, .9 if i == 2 else .4), b, i, .85 * l, 0, .55)
        s.rein(pauke(s.r, 38, 2.0, .9), b, 2, .9, 0, .6)
        if b % 2 and stufe < 2:       # die Antwort, weit weg
            for i, l in ruf[:3]: s.rein(poch(s.r, 128, .3), b, 2.75 + i * .5, .13, .75, 1.6)
        if stufe == 0: s.rein(glocke(s, hz(ak[b % 3]) * 8, 2.5, .2), b, 3, .05, -.5 if b % 2 else .5, 1.2); s.rein(ton(s, hz("E5"), T + .6, floete, .8, .8, .002, 2), b, 0, .022, .3, 1.0); s.rein(ton(s, hz("F5"), T + .4, floete, 1.0, .8, .002, 2), b, 0, .020 if b % 4 > 1 else 0, -.3, 1.0)
        else:
            for i, l in ruf: d = 1.7 if i == 2 else .22; [s.rein(ton(s, q, d * s.beat + .06, streicher(1500), .012, .10 if d < 1 else .5, .004, 4), b, i, .26 * l * stufe ** .4, -.2, .35) for q in (g * 2, g * 3, hz(ak[0]))]
            s.rein(ton(s, hz(ak[1]), T * .55, chor("a"), .25, .6, .006, 4), b, 2, .34, .2, .8); s.rein(ton(s, hz(ak[2]), T * .55, chor("a"), .25, .6, .006, 4), b, 2, .30, -.2, .8)
        if b % 4 == 0: s.rein(glocke(s, hz("E2"), 6), b, 2, .38, -.3, .9)
        if stufe == 2:
            for i in (3, 3.5): s.rein(pauke(s.r, 60, .6, 1.2), b, i, .32, .2, .3)
            _becken(s, b, 2, .30)
        if b in (7, 15, 23, 27): wirbel(s, b, 3, 4, .25, 60, .26)
    l = ["E4 - - - G4 - - -", "F#4 - - - D4 - - -", "E4 - - - C5 - - -", "B4 - - - G4 - - -", "A4 - - - F4 - - -", "A4 - - - F#4 - - -", "G4 - - - E4 - - -", "D#4 - - - - - . ."]; m = ["E4 E4 E4 - G4 - - -", "G4 G4 G4 - E4 - - -", "B4 B4 B4 - G4 - - -", "A4 A4 A4 - F#4 - - -", "C5 C5 C5 - A4 - - -", "C5 C5 C5 - F5 - - -", "E5 E5 E5 - C5 - - -", "D#5 - - - B4 - - -", "E5 E5 E5 - B4 - - -", "B4 B4 B4 - E5 - - -", "C5 C5 C5 - A4 - - -", "D#5 - - - - - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + .5, streicher(1400), .1, .4, .006, 4), .20, 8, .3, .7, .5); lied(s, m, lambda h, d: ton(s, h, d + .2, blech, .02, .16, .004, 4), .30, 16, .1, .5, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .02, .16, .004, 4), .24, 16, -.2, .4, .5)
    s.fertig("waechter_klopferin", -20.5, 3.2, 2800); s = Spur(133, *bau[1:])
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(8): s.rein(ton(s, g * (2 if i in (3, 7) else 1), .5 * s.beat * .8, streicher(1700), .008, .05, 0, 3), b, i * .5, .30 if i in (0, 4) else .20, -.3, .3)
        for i, l_ in ((0, .4), (.5, .5), (1, .5), (2, .2), (2.75, .8), (3, .7), (3.25, .5), (3.5, .8)): s.rein(pauke(s.r, 54, .7, 1.4), b, i, .34 * l_, 0, .3)
        for q in ak: s.rein(ton(s, hz(q) * 2, 1.9 * s.beat, chor("a"), .05, .4, .006, 4), b, 2, .34, .1, .7); [s.rein(ton(s, hz(q) * 2, .22 * s.beat + .08, chor("a"), .02, .09, .003, 3), b, i, .28, .1, .5) for i in (0, .5, 1)]
        for i, l_ in ruf: s.rein(ton(s, hz(ak[-1]) * 2, (1.6 if i == 2 else .3) * s.beat, blech, .015, .12, .003, 4), b, i, .22 * l_, .1, .5)
        _becken(s, b, 0, .22); _becken(s, b, 2, .5)
    s.fertig("waechter_klopferin_wut", -23.5, 2.4, 3000, True)
def alter_mann():
    """Das alte Stueck aller Waechter gehoert jetzt ihm allein. In Wut stuerzt darueber der Stollen ein"""
    waechter(); f = "Em F Em F Em F C B Em F Em F Am F#o F B C D Em Em C Am F B".split(); s = Spur(134, 104, 4, 24)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i, l_ in ((0, 1), (.75, .6), (1.5, .8), (2.25, .6), (3, .9), (3.5, .7)): s.rein(pauke(s.r, 46, .9, 1.3), b, i, .42 * l_, 0, .3)
        for i in range(12): s.rein(ton(s, g * (1, 1.5, 2)[i % 3], s.beat / 3 * .85, streicher(2000), .008, .04, 0, 3), b, i / 3, .24 if i % 3 == 0 else .15, .3, .3)
        for q in ak: s.rein(ton(s, hz(q) * 2, 4 * s.beat * .96, chor("a"), .08, .4, .006, 4), b, 0, .30, -.1, .7)
        for i in (0, 1.5, 3): s.rein(ton(s, hz(ak[2]), .6, blech, .02, .25, .003, 4), b, i, .24, .2, .5)
        if b % 2 == 0: _becken(s, b, 0, .45)
        if b % 4 == 3: s.rein(filt(s.r.standard_normal(int(1.4 * SR)), 90, 900) * np.exp(-np.arange(int(1.4 * SR)) / SR * 3), b, 2, .30, 0, .5)
    s.fertig("waechter_alter_mann_wut", -22.8, 2.4, 2900, True)
def mundloch():
    """Es atmet ein, und alles wird hineingezogen. Dann atmet es aus"""
    f = "Em F Em F#o Am F B Em".split(); bau = (35, 72, 8, 8); s = Spur(*bau); H = 4 * s.beat
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1; ak = AK[a][1].split()
        for q, w in ((ak[0], 1), (ak[1], 1), (ak[2], 1), (ak[0], 1.0595)): s.rein(schwall(s, hz(q) * w * .5, H, chor("u")), b, 0, .55, s.r.uniform(-.6, .6), .5); s.rein(schwall(s, hz(q) * w, H, streicher(1200), 3), b, 0, .15, s.r.uniform(-.8, .8), .4)
        n = int(H * SR); s.rein(filt(s.r.standard_normal(n), 250, 2200) * np.linspace(0, 1, n) ** 2.4, b, 0, .20, -.2, .3); s.rein(gleit(s, [(0, g * 2), (.7, g * 2.4), (1, g * 4)], H, chor("o"), H * .7, .05), b, 0, .30, .3, .5)
        s.rein(pauke(s.r, 34, 2.6, 1.3), b, 4, 1.2, 0, .6); s.rein(pauke(s.r, 38, 1.4, .8), b, 6.5, .5, 0, .6); s.rein(ton(s, g, H * .9, blech, .03, 1.6, .003, 5), b, 4, .40, 0, .5)
        s.rein(gleit(s, [(0, g * 4), (.3, g * 3), (1, g * 1.5)], H, chor("o"), .05, H * .7), b, 4, .42, -.3, .9); s.rein(filt(s.r.standard_normal(n), 120, 1100) * np.linspace(1, 0, n) ** 1.8, b, 4, .22, .2, .5)
        for i in np.sort(s.r.uniform(5, 7.8, 6)): s.rein(poch(s.r, s.r.uniform(190, 330), .2), b, float(i), s.r.uniform(.08, .2), s.r.uniform(-.8, .8), .8)
        if b % 2: s.rein(glocke(s, hz("F2"), 6, .5), b, 4, .24, .5, 1.0)
    lied(s, ["E2 - - - G2 - - -", "F#2 - - - D2 - - -", "E2 - - - G2 - - -", "F#2 - - - C3 - - -"], lambda h, d: ton(s, h * 2, d + .5, blech, .5, .8, .005, 4), .16, 3, .2, .7, 1.0)
    s.fertig("waechter_mundloch", -20.6, 3.6, 2400); s = Spur(135, *bau[1:])
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(16): s.rein(pauke(s.r, 50 if i % 4 else 42, .6, 1.3), b, i * .5, (.16 + .20 * (i / 8) ** 2) if i < 8 else (.34 if i % 4 == 0 else .20), 0, .3)
        for i in range(32): s.rein(ton(s, g * 2 * (1.0595 if i % 8 in (3, 7) else 1), s.beat / 4 * .85, streicher(1900), .008, .03, 0, 3), b, i / 4, .10 + .16 * (i % 16) / 16, -.4 if i % 2 else .4, .3)
        for q in ak + [ak[0]]: w = 1.0595 if q == ak[0] else 1; s.rein(gleit(s, [(0, hz(q) * w), (1, hz(q) * w * 1.41)], H, chor("a"), H * .6, .06), b, 0, .30, 0, .6); s.rein(ton(s, hz(q) * w * 2, H * .8, chor("a"), .03, 1.2, .008, 4), b, 4, .30, 0, .8)
        for i in (4, 4.75, 5.5, 6.5): s.rein(ton(s, hz(ak[2]), .5, blech, .015, .2, .003, 4), b, i, .34, .1, .4)
        _becken(s, b, 4, .5)
    s.fertig("waechter_mundloch_wut", -22.8, 2.6, 2900, True)
def turmuhr():
    """Zwoelf Schlaege je Takt. Die Spieluhr zaehlt nur bis fuenf und laeuft davon"""
    f = "Am E Am F Dm E Am E Am C G Dm F B E Am F Dm B E".split(); bau = (36, 126, 6, 20); s = Spur(*bau); T = 6 * s.beat; flaeche(s, f, harmonium, .06, .5, .8, .7); lauf = "E5 G5 F#5 D5 E5 C5 B4 A4 C5 E5 D#5 B4".split(); z = 0
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 60 else 1; ak = AK[a][1].split()
        for i in range(12): s.rein(rahmen(s.r, 2700 if i % 2 else 2100, 60, .1), b, i / 2, .20 if i % 3 == 0 else .12, .55 if i % 2 else -.55, .25); s.rein(poch(s.r, 520 if i % 2 else 430, .08), b, i / 2, .10, .5 if i % 2 else -.5, .3)
        s.rein(glocke(s, hz("A2") if b % 4 < 3 else hz("Bb2"), 5), b, 0, .42 if b % 2 == 0 else .18, -.2, .9); s.rein(pauke(s.r, 45, 1.2, .9), b, 0, .62, 0, .4); s.rein(pauke(s.r, 52, .8, .9), b, 3, .36, 0, .4)
        for i in (0, 1.5, 3, 4.5): s.rein(zupf(s, g * 2 * (1 if i in (0, 3) else 1.5), 1.0, .6), b, i, .36, -.3, .3)
        if b % 4 == 3: [s.rein(glocke(s, hz(q), 3, .7), b, 1.5 * i, .15, .6, .9) for i, q in enumerate(("E4", "C4", "D4", "G3"))]
        while z < (b + 1) * 12: h = lauf[(z // 5) % 12]; s.rein(glocke(s, hz(h) * (1.012 if z % 2 else 1), 1.6, .5), 0, z / 2, .13, .3, .8); z += 5
    l = ["A2 - - C3 - -", "B2 - - G#2 - -", "E3 - - C3 - -", "F#3 - - D#3 - -", "G#3 - - B3 - -", "A3 - - E3 - -"]; m = ["E4 - G4 F#4 - D4", "E4 - C4 G4 - E4", "D4 - B3 G4 - D4", "F4 - A4 D5 - A4", "C5 - A4 F4 - A4", "B4 - F#4 D#4 - F#4", "E4 - G#4 B4 - D5", "C5 - A4 E4 - A4", "F4 - A4 C5 - A4", "D5 - F5 A4 - F4", "D#5 - B4 F#4 - B4", "E5 - - G#4 - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .3, streicher(1300), .05, .2, .004, 4), .24, 2, -.1, .5); lied(s, m, lambda h, d: ton(s, h, d + .2, streicher(1900), .04, .2, .005, 4), .24, 8, .15, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .03, .16, .004, 4), .22, 8, -.2, .45)
    s.fertig("waechter_turmuhr", -20.4, 2.6, 2900); s = Spur(136, *bau[1:]); flaeche(s, f, chor("a"), .30, .1, .4, 0, 2, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(12): s.rein(pauke(s.r, 60, .5, 1.5), b, i / 2, .40 if i % 3 == 0 else .20, .1, .25)
        for i in range(24): s.rein(ton(s, g * (1, 1.5, 2, 1.5)[i % 4], s.beat / 4 * .85, streicher(2200), .006, .03, 0, 2), b, i / 4, .22 if i % 6 == 0 else .13, -.3, .25)
        for i in (0, 1.5, 3, 4.5): s.rein(glocke(s, hz(ak[int(i / 1.5) % 3]), 2.0, 1.0), b, i, .30, .4, .6); s.rein(ton(s, hz(ak[2]) * 2, .5, blech, .015, .2, .003, 4), b, i, .22, 0, .5)
        _becken(s, b, 0, .4)
    s.fertig("waechter_turmuhr_wut", -22.8, 2.2, 3000, True)
def buergermeister():
    """Ein Marsch fuer jemanden ohne Gesicht. Er sitzt schief, und auf der Vier wird gestempelt"""
    f = "Am Am E Am Dm Am B E Am F Dm E Am Bb E Am C G Dm Am F Bb B E".split(); bau = (37, 100, 4, 24); s = Spur(*bau)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 60 else 1; ak = AK[a][1].split()
        for i, w in ((0, 1), (2, 1.5)): s.rein(ton(s, g * w, .62 * s.beat, blech, .02, .10, .002, 3), b, i, .50, -.2, .25); s.rein(pauke(s.r, 55, .7, .9), b, i, .46, 0, .25)
        for i in (1, 3): [s.rein(ton(s, hz(q) * (1, .992, 1.011)[k], .42 * s.beat, harmonium, .015, .08, 0, 2, .003), b, i, .20, .35 - .2 * k, .3) for k, q in enumerate(ak)]
        s.rein(poch(s.r, 150, .3), b, 3, .55, .3, .4); s.rein(pauke(s.r, 88, .25, 1.6), b, 3, .55, .3, .3)
        for i, l_ in ((0, .8), (.75, .4), (1, 1), (1.5, .6), (2, .8), (2.5, .5), (2.75, .5), (3, 1.1), (3.5, .6)): s.rein(rahmen(s.r, 3200, 34, .2), b, i, .16 * l_, .5, .2)
        if b % 4 == 3: [s.rein(rahmen(s.r, 3400, 40, .15), b, 3 + i / 8, .08 + .012 * i, .5, .2) for i in range(8)]
        if b % 8 == 0: s.rein(glocke(s, hz("A2"), 4, .6), b, 0, .22, -.5, .8)
    l = ["A3 - A3 C4 B3 - G#3 -", "A3 - - - E3 - - -", "G#3 - G#3 B3 D4 - B3 -", "C4 - A3 - - - . .", "D4 - D4 F4 E4 - C#4 -", "C4 - - - A3 - - -", "B3 - D#4 F#4 A4 - F#4 -", "G#4 - E4 - - - . ."]; m = ["E4 - E4 G4 F#4 - D#4 -", "F4 - A4 - C5 - A4 -", "D5 - D5 F5 E5 - C#5 -", "B4 - G#4 - E4 - - -", "A4 - C5 E5 D#5 - B4 -", "Bb4 - D5 - F5 - D5 -", "E5 - B4 G#4 D5 - B4 -", "C5 - A4 - - - . .", "G4 - C5 E5 D5 - C5 -", "D5 - B4 - G4 - - -", "F4 - A4 D5 C5 - A4 -", "E5 - C5 - A4 - - -", "F5 - C5 A4 G4 - A4 -", "Bb4 - F4 - D5 - Bb4 -", "D#5 - B4 F#4 A4 - B4 -", "G#4 - - - E4 - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + .1, blech, .02, .10, .003, 3), .30, 0, .1, .35, .5); lied(s, m, lambda h, d: ton(s, h, d + .1, blech, .02, .10, .003, 3), .24, 8, .1, .4, .5); lied(s, m, lambda h, d: ton(s, h * 2.03, d + .05, floete, .02, .06, .008, 2), .10, 8, .5, .5, .5); lied(s, m[8:], lambda h, d: ton(s, h * .5, d + .2, chor("o"), .05, .15, .005, 4), .34, 16, -.3, .5, .5)
    s.fertig("waechter_buergermeister", -20.3, 1.8, 2900); s = Spur(137, *bau[1:]); flaeche(s, f, chor("a"), .28, .08, .3, 0, 2, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(4): s.rein(pauke(s.r, 84, .3, 1.7), b, i, .46, .2, .3); s.rein(poch(s.r, 150, .3), b, i, .30, .2, .3)
        for i in range(8): s.rein(pauke(s.r, 50, .6, 1.2), b, i / 2, .30 if i % 4 == 0 else .16, 0, .25)
        for i in range(16): s.rein(ton(s, g * (1, 1, 2, 1, 1.5, 1, 2, 1.0595)[i % 8], s.beat / 4 * .85, streicher(2100), .006, .03, 0, 3), b, i / 4, .22 if i % 4 == 0 else .14, -.4, .25); s.rein(rahmen(s.r, 3300, 40, .12), b, i / 4, .10, .5, .2)
        for i in (0, .75, 1.5, 2, 3): s.rein(ton(s, hz(ak[1]) * 2, .35, blech, .012, .12, .003, 4), b, i, .24, .1, .4)
        if b % 2 == 0: _becken(s, b, 0, .5)
    s.fertig("waechter_buergermeister_wut", -23, 1.9, 3000, True)
def letzte_bahn():
    """Sie wird nicht langsamer. Alle sechs Takte steigt sie einen Halbton"""
    bau = (38, 152, 4, 36); s = Spur(*bau); f = "Am Am F G Am E".split(); st = lambda b: 2 ** ((b // 6) / 12)
    def rad(s, b, l_):
        for i, w in ((0, 1), (.5, .7), (2, 1), (2.5, .7)): s.rein(pauke(s.r, 58 if i % 2 == 0 else 66, .45, 1.4), b, i, .50 * w * l_, 0, .2)
    for b in range(36):
        a = f[b % 6]; q = st(b); g = hz(AK[a][0]) * q; g *= 2 if g < 60 else 1; ak = AK[a][1].split(); rad(s, b, 1)
        for i in range(16): s.rein(rahmen(s.r, 2600, 44, .14), b, i / 4, (.18, .06, .12, .05)[i % 4], .4 if i % 4 < 2 else -.4, .12)
        for i, m in enumerate((1, 1, 2, 1, 1.5, 1, 2, 1.5)): s.rein(ton(s, g * 2 * m, .5 * s.beat * .85, streicher(1500), .008, .05, 0, 3), b, i / 2, .30 if i % 4 == 0 else .20, -.3, .2)
        for k, x in enumerate(ak): s.rein(ton(s, hz(x) * q, 4 * s.beat + .3, streicher(900), .1, .3, .003, 3), b, 0, .07, .5 - .4 * k, .5)
        s.rein(filt(s.r.standard_normal(int(.5 * SR)), 1200, 5200) * np.sin(np.linspace(0, np.pi, int(.5 * SR))) ** 2, b, 2, .05, .6, .3)
        if b % 6 == 0: [s.rein(amboss(s.r, 1450, .8, .5), b, i * .5, .13, .6, .6) for i in range(5)]
        if b % 6 == 5: [s.rein(pauke(s.r, 62 + 5 * i, .4, 1.5), b, 2 + i / 4, .20 + .04 * i, .1, .2) for i in range(8)]; s.rein(gleit(s, [(0, 880 * q), (.3, 1108 * q), (1, 1046 * q)], 1.4, floete, .08, .4, 3, .01), b, .5, .06, -.6, 1.0)
    l = ["E4 - - G4 - - F#4 D4", "E4 - - C4 - - A3 -", "F4 - - A4 - - G4 F4", "G4 - - D4 - - B3 -", "C5 - - B4 - - A4 E4", "G#4 - - - B4 - - -"]
    for t in range(6): lied(s, l, lambda h, d, t=t: ton(s, h * 2 ** (t / 12) * (.5 if t < 2 else 1), d + .15, blech, .02, .14, .004, 4), .22 if t else .14, t * 6, .1, .4, .5)
    for t in (3, 4, 5): lied(s, l, lambda h, d, t=t: ton(s, h * 2 ** (t / 12) * .5, d + .2, chor("o"), .05, .2, .005, 4), .34, t * 6, -.2, .5, .5)
    s.fertig("waechter_letzte_bahn", -20.3, 1.7, 3000); s = Spur(138, *bau[1:])
    for b in range(36):
        a = f[b % 6]; q = st(b); g = hz(AK[a][0]) * q * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(8): s.rein(pauke(s.r, 74, .35, 1.6), b, i / 2, .34 if i % 2 else .18, .1, .2)
        for i in range(16): s.rein(ton(s, g * 2 * (1, 1.5, 2, 1.5)[i % 4], s.beat / 4 * .85, streicher(2300), .005, .025, 0, 2), b, i / 4, .16, .4, .2)
        for x in ak: s.rein(ton(s, hz(x) * q * 2, 4 * s.beat * .96, chor("a"), .05, .25, .006, 4), b, 0, .26, 0, .6)
        for i in (0, 1.5, 3): s.rein(ton(s, hz(ak[2]) * q, .4, blech, .012, .14, .003, 4), b, i, .30, .1, .4); s.rein(amboss(s.r, 520, .6, .8), b, i, .14, -.4, .4)
        if b % 2 == 0: _becken(s, b, 0, .5)
    s.fertig("waechter_letzte_bahn_wut", -23, 1.8, 3100, True)
def krake():
    """Sieben Achtel, damit man nie weiss, wo der naechste Arm herkommt"""
    f = "Dm Dm Bb Am Dm Gm Bb A Dm Dm F C Gm Bb A A Dm Bb F C Gm Dm Bb A Dm Gm Bb A".split(); bau = (39, 220, 7, 28); s = Spur(*bau); T = 7 * s.beat; flaeche(s, f, chor("u"), .22, .4, .8, 0, .5, 4); _wellen(s, .045, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 60 else 1; ak = AK[a][1].split()
        for i, m in enumerate((1, 0, 1.0595, 0, 1, .944, .89)):
            if m: s.rein(ton(s, g * m, s.beat * (1.5 if i < 4 else .9), streicher(800), .03, .12, .002, 4), b, i, .46 if i in (0, 4) else .32, -.1, .3)
        for i, l_ in ((0, 1.1), (2, .6), (4, .9)): s.rein(pauke(s.r, 45, .9, .9), b, i, .56 * l_, 0, .35)
        for i in range(7): s.rein(poch(s.r, (210, 0, 260, 0, 180, 235, 290)[i] or 330, .16), b, i, .16 if i in (0, 2, 4) else .07, .6 if i % 2 else -.6, .5)
        h = hz(ak[b % 3]); hoch = b % 2 == 0; s.rein(gleit(s, [(0, h), (.5, h * (1.5 if hoch else .75)), (.8, h * (1.41 if hoch else .79)), (1, h)], T * 1.3, streicher(1300), .25, .6, 4, .006), b, 2 if hoch else 0, .24, .8 if hoch else -.8, .7)
        if b % 7 == 0: s.rein(glocke(s, hz("D2"), 5, .5), b, 0, .34, .4, .9)
    l = ["D4 - - F4 - E4 C4", "D4 - - - - . .", "F4 - - D4 - Bb3 -", "A3 - - C#4 - - -", "D4 - - F4 - A4 -", "Bb4 - - G4 - D4 -"]; m = ["D4 - F4 - A4 G4 F4", "D5 - - - A4 - -", "C5 - A4 - F4 A4 -", "G4 - E4 - C4 - -", "Bb4 - D5 - G4 Bb4 -", "D5 - F5 - D5 Bb4 -", "E5 - C#5 - A4 - -", "C#5 - - - - - .", "F5 - D5 - A4 D5 -", "D5 - Bb4 - F4 Bb4 -", "C5 - F5 - A4 C5 -", "E5 - - - C5 - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .4, floete, .08, .3, .008, 3), .24, 2, .2, .8); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .03, .16, .004, 4), .30, 8, .1, .45); lied(s, m, lambda h, d: ton(s, h, d + .2, streicher(1700), .04, .2, .006, 4), .20, 16, -.2, .5)
    s.fertig("waechter_krake", -20.4, 2.6, 2600); s = Spur(139, *bau[1:]); flaeche(s, f, chor("a"), .30, .08, .4, 0, 2, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i, l_ in enumerate((1.1, .4, .8, .4, 1, .6, .7)): s.rein(pauke(s.r, 52, .7, 1.4), b, i, .40 * l_, 0, .25)
        for i in range(14): s.rein(ton(s, g * 2 * (1.0595 if i % 7 == 3 else 1), s.beat / 2 * .85, streicher(2000), .006, .03, 0, 3), b, i / 2, .22 if i in (0, 4, 8) else .14, -.4 if i % 2 else .4, .25)
        for i in (0, 2, 4): s.rein(ton(s, hz(ak[2]), .45, blech, .015, .16, .003, 4), b, i, .30, .1, .4)
        for v in (-1, 1): h = hz(ak[1]) * 2; s.rein(gleit(s, [(0, h), (1, h * (1.5 if v > 0 else .67))], T * .9, streicher(2200), .1, .3, 4, .008), b, 0, .18, 0, .5)
        if b % 2 == 0: _becken(s, b, 0, .5)
    s.fertig("waechter_krake_wut", -22.8, 2.2, 2900, True)
def heimkehr():
    """Ein Seemannslied, aber sie tragen jemanden dabei"""
    f = "Dm Dm Gm Dm F C Dm Am Dm Bb F C Gm Dm Am Dm".split(); bau = (40, 72, 4, 16); s = Spur(*bau); T = 4 * s.beat; flaeche(s, f, harmonium, .09, .5, .9, .8); _wellen(s, .06, 2)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1; ak = AK[a][1].split()
        for i, l_ in ((0, 1.1), (1.5, .4), (1.75, .5), (2, .9), (3.5, .4), (3.75, .5)): s.rein(pauke(s.r, 44, 1.2, .9), b, i, .66 * l_, 0, .5)
        for i in (0, .25, .5, 1, 2, 2.25, 2.5, 3): s.rein(rahmen(s.r, 1500, 22, .3), b, i, .12, .45, .5)
        if b % 2 == 0: s.rein(glocke(s, hz("D4"), 4, .8), b, 0, .15, .6, 1.0); s.rein(glocke(s, hz("D4"), 4, .8), b, .5, .11, .6, 1.0)
        s.rein(gleit(s, [(0, 170), (.5, 230), (1, 150)], 1.3, lambda q, k: .6 / k ** .9, .5, .6, 1), b, 2.5, .022, -.8, .8)
    l = ["D3 - F3 A3 A3 - G3 F3", "E3 - D3 - - - . .", "G3 - Bb3 D4 D4 - C4 Bb3", "A3 - - - D3 - . .", "F3 - A3 C4 C4 - A3 F3", "E3 - G3 - C4 - - -", "D4 - A3 F3 G3 - E3 -", "A3 - - - E3 - . .", "D4 - F4 A4 A4 - G4 F4", "D4 - F4 - Bb3 - - -", "C4 - A3 F3 A3 - C4 -", "E4 - C4 - G3 - - -", "Bb3 - D4 G4 G4 - F4 D4", "F4 - D4 - A3 - - -", "C4 - A3 - E3 - G3 -", "D3 - - - - - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + .3, chor("o"), .08, .3, .005, 6), .62, 0, -.15, .8, .5); lied(s, l[8:], lambda h, d: ton(s, h, d + .3, blech, .06, .25, .004, 4), .20, 8, .2, .6, .5); lied(s, l[8:], lambda h, d: ton(s, h * 2, d + .3, streicher(1500), .08, .3, .006, 4), .11, 8, .4, .7, .5)
    s.fertig("waechter_heimkehr", -20.6, 3.8, 2500); s = Spur(140, *bau[1:]); flaeche(s, f, chor("a"), .34, .1, .6, 0, 1, 5); flaeche(s, f, chor("a"), .20, .1, .6, 0, 2, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(8): s.rein(pauke(s.r, 50, .7, 1.3), b, i / 2, .40 if i % 4 == 0 else .24, 0, .35)
        for i in range(24): s.rein(ton(s, g * (1, 1.5, 2)[i % 3], s.beat / 6 * .9, streicher(1800), .008, .04, 0, 3), b, i / 6, .22 if i % 6 == 0 else .13, .3, .3)
        s.rein(pauke(s.r, 36, 1.8, 1.8), b, 2 if b % 2 else 0, .70, -.3, .7); _becken(s, b, 0, .45)      # Breitseite
        for i in (0, 1.5, 2, 3): s.rein(ton(s, hz(ak[2]) * 2, .55, blech, .02, .2, .003, 4), b, i, .22, .1, .5)
    s.fertig("waechter_heimkehr_wut", -22.6, 2.8, 2800, True)
def sonne():
    """Erst glimmt es nur. Dann geht noch einmal etwas auf, das laengst erloschen war"""
    f = "Em Em Cj Cj Am Am Fl B Em D Cj G Am Em Fl B Em Cj Fl B".split(); bau = (41, 84, 4, 20); s = Spur(*bau); T = 4 * s.beat; flaeche(s, f, chor("o"), .16, 1.2, 1.6, .8, 1, 5)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1; ak = AK[a][1].split(); auf = min(max(b - 6, 0) / 6, 1)
        for i in range(8): s.rein(glocke(s, hz(ak[(i * 2 + b) % 3]) * 4, 1.8, .3), b, i / 2 + .02 * float(s.r.uniform()), .075 * (1 - .5 * auf), .7 * np.sin(i * 1.3 + b), 1.0)
        for w in (4, 4.08): s.rein(ton(s, hz(ak[2]) * w, T + 1.2, floete, 1.2, 1.4, .004, 2), b, 0, .022, .4 if w == 4 else -.4, 1.0)
        s.rein(pauke(s.r, 36, 2.2, .6), b, 0, .80, 0, .6)
        if b % 2: s.rein(filt(s.r.standard_normal(int(T * SR)), 300, 2600) * np.sin(np.linspace(0, np.pi, int(T * SR))) ** 3, b, 0, .06, .3, .6)
        if auf > 0:
            for i, l_ in ((1.5, .5), (2, .8), (3, .6), (3.5, .5)): s.rein(pauke(s.r, 48, 1.0, 1.0), b, i, .48 * l_ * auf, 0, .4)
            for i in range(8): s.rein(ton(s, g * 2 * (1, 1.5, 2, 1.5)[i % 4], .5 * s.beat * .9, streicher(1400), .015, .08, 0, 3), b, i / 2, .22 * auf, -.35, .35)
        if b % 4 == 0: s.rein(glocke(s, hz("E2"), 6, .7), b, 0, .30, -.3, .9)
        if b in (7, 15, 19): wirbel(s, b, 2, 8, .25, 50, .16)
    c = ["E4 - - - G4 - - -", "F#4 - - - D4 - - -", "E4 - - - G4 - B4 -", "D5 - - - B4 - - -", "C5 - - - E5 - - -", "B4 - - - G4 - - -", "A4 - - - C5 - E5 -", "D#5 - - - F#5 - - -", "G5 - - - F#5 - E5 -", "E5 - - - B4 - - -", "A4 - B4 - C5 - E5 -", "D#5 - - - - - - ."]
    lied(s, ["E3 - - - G3 - - -", "F#3 - - - D3 - - -", "E3 - - - - - - -"], lambda h, d: ton(s, h, d + .8, streicher(900), .3, .7, .004, 4), .20, 3, .1, .8, .5); lied(s, c, lambda h, d: ton(s, h, d + .4, blech, .08, .35, .003, 5), .26, 8, .1, .6, .5); lied(s, c, lambda h, d: ton(s, h * .5, d + .4, blech, .08, .35, .003, 5), .24, 8, -.2, .5, .5); lied(s, c[4:], lambda h, d: ton(s, h * .667, d + .4, chor("a"), .1, .4, .005, 4), .18, 12, .3, .7, .5)
    s.fertig("waechter_sonne", -20.5, 4.0, 3000); s = Spur(141, *bau[1:]); flaeche(s, f, chor("a"), .34, .15, .8, 0, 2, 5)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(16): s.rein(ton(s, g * 2 * (1, 1.5, 2, 3)[i % 4], s.beat / 4 * .9, streicher(2300), .006, .04, 0, 3), b, i / 4, .20 if i % 4 == 0 else .13, .35, .3)
        for i, l_ in ((0, 1.1), (.75, .6), (1.5, .8), (2, 1), (2.5, .6), (3, .9), (3.5, .7)): s.rein(pauke(s.r, 50, .8, 1.4), b, i, .42 * l_, 0, .3)
        for i, d in ((0, 1.8), (2, 1.8)): [s.rein(ton(s, hz(q) * 2, d * s.beat, blech, .04, .3, .003, 4), b, i, .16, .1, .6) for q in ak[1:]]
        _becken(s, b, 0, .5); s.rein(filt(s.r.standard_normal(int(1.6 * SR)), 200, 3000) * np.exp(-np.arange(int(1.6 * SR)) / SR * 2.2), b, 0, .12, 0, .4)
    s.fertig("waechter_sonne_wut", -22.6, 3.0, 3100, True)
def himmelsschmied():
    """Der Hammer geht drei, drei, zwei. Das heldenhafteste Stueck, und man steht auf der falschen Seite"""
    f = "Em Em Cj D Em Em Am B Em G D Am Cj G Am B Em Cj G D Em Cj Am B G D Em Cj Am Cj D B".split(); bau = (42, 132, 4, 32); s = Spur(*bau); flaeche(s, f, streicher(900), .07, .15, .4, 0); flaeche(s, f, chor("o"), .12, .2, .5, 0, .5, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 60 else 1
        for i, l_, q in ((0, 1, 410), (1.5, .8, 410), (3, .9, 520)): s.rein(amboss(s.r, q, 1.2, 1.0), b, i, .30 * l_, .35, .45); s.rein(pauke(s.r, 50, .9, 1.2), b, i, .66 * l_, 0, .25)
        for i, m in enumerate((1, 1, 1.5, 2, 1, 1.5, 2, 1.5)): s.rein(ton(s, g * 2 * m, .5 * s.beat * .85, streicher(1500), .010, .06, 0, 3), b, i / 2, .32 if i in (0, 3, 6) else .20, -.3, .22)
        for i in range(8): s.rein(rahmen(s.r, 2000), b, i / 2, .09 if i % 2 else .14, -.4, .15)
        if b % 4 == 0: s.rein(glocke(s, hz("E2"), 5, .8), b, 0, .28, -.4, .7); _becken(s, b, 0, .3)
        if b % 8 == 7: wirbel(s, b, 2, 8, .25, 62, .16)
    l = ["E3 - - G3 - - F#3 D3", "E3 - - - B2 - - -", "A3 - - C4 - - B3 A3", "B3 - - - F#3 - - -"]; m = ["E4 - - G4 - - F#4 D4", "G4 - - B4 - - D5 -", "A4 - - F#4 - - D4 F#4", "E4 - - A4 - - C5 -", "E5 - - D5 - - B4 G4", "D5 - - B4 - - G4 -", "C5 - - B4 - - A4 E4", "D#4 - - F#4 - - B4 -"]; n = ["E5 - - G5 - - F#5 D5", "E5 - - B4 - - G4 -", "D5 - - G5 - - B5 A5", "F#5 - - D5 - - A4 -", "G5 - - F#5 - - E5 B4", "E5 - - C5 - - G4 -", "A4 - - C5 - - E5 A5", "F#5 - - D#5 - - - -", "D5 - - G5 - - B5 -", "A5 - - F#5 - - D5 -", "G5 - - E5 - - B4 -", "G4 - - C5 - - E5 -", "E5 - - A5 - - G5 E5", "G5 - - E5 - - C5 -", "F#5 - - A5 - - F#5 D5", "D#5 - - - - - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + .15, blech, .02, .14, .003, 4), .32, 4, .1, .4, .5); lied(s, m, lambda h, d: ton(s, h, d + .15, blech, .02, .14, .003, 4), .28, 8, .1, .45, .5); lied(s, n, lambda h, d: ton(s, h * .5, d + .15, blech, .02, .14, .003, 5), .30, 16, .1, .45, .5); lied(s, n, lambda h, d: ton(s, h, d + .2, chor("a"), .04, .2, .005, 5), .26, 16, -.2, .6, .5); lied(s, n[8:], lambda h, d: ton(s, h, d + .15, blech, .02, .14, .003, 4), .13, 24, .3, .5, .5)
    s.fertig("waechter_himmelsschmied", -20.2, 2.2, 3100); s = Spur(142, *bau[1:]); flaeche(s, f, chor("a"), .34, .08, .35, 0, 2, 5)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * 2; g *= 2 if g < 75 else 1; ak = AK[a][1].split()
        for i in range(8): s.rein(pauke(s.r, 60, .5, 1.5), b, i / 2, .36 if i in (0, 3, 6) else .18, 0, .25); s.rein(amboss(s.r, 780 if i % 2 else 620, .5, .9), b, i / 2, .12, -.4, .4)
        for i in range(16): s.rein(ton(s, g * 2 * (1, 2, 1.5, 2)[i % 4], s.beat / 4 * .85, streicher(2300), .006, .03, 0, 2), b, i / 4, .18 if i % 6 == 0 else .12, .35, .25)
        for i in (0, 1.5, 3): [s.rein(ton(s, hz(q) * 2, .5, blech, .015, .2, .003, 4), b, i, .15, .1, .45) for q in ak]
        if b % 2 == 0: _becken(s, b, 0, .5)
    s.fertig("waechter_himmelsschmied_wut", -22.8, 2.0, 3100, True)
WAECHTER = "foerdermaschine alter_mann mundloch turmuhr buergermeister letzte_bahn krake heimkehr wal sonne himmelsschmied klopferin".split()
if __name__ == "__main__":
    for n in sys.argv[1:] or WAECHTER: globals()[n]()
