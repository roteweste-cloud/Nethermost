"""Die Stuecke von Nethermost: python tools/klang/musik.py [Name ...]. Alle teilen ein Motiv (E G F# D, dann abwaerts), jedes hat eigenen Takt und eigene Harmonie."""
import sys
from bausteine import *
AK = {"Em": ("E2", "E3 B3 G4"), "C": ("C2", "G3 C4 E4"), "G": ("G2", "G3 B3 D4"), "D": ("D2", "F#3 A3 D4"), "Am": ("A1", "A3 C4 E4"), "B": ("B1", "F#3 B3 D#4"), "F": ("F1", "F3 A3 C4"), "Bm": ("B1", "F#3 B3 D4"), "A": ("A1", "E3 A3 C#4"), "F#o": ("F#1", "F#3 A3 C4"),
      "Dm": ("D2", "F3 A3 D4"), "E": ("E2", "E3 G#3 B3"), "Bb": ("Bb1", "F3 Bb3 D4"), "Gm": ("G2", "G3 Bb3 D4"), "Cj": ("C2", "G3 B3 E4"), "Fl": ("F2", "A3 B3 E4"), "F#m": ("F#1", "F#3 A3 C#4")}
def flaeche(s, folge, teile, laut, an=.9, ab=1.3, bass=.9, hoch=1.0, stimmen=3):
    T = s.takt * s.beat
    for b, a in enumerate(folge):
        g, ak = AK[a]
        for j, q in enumerate(ak.split()): s.rein(ton(s, hz(q) * hoch, T + ab, teile, an, ab, stimmen=stimmen), b, -.2, laut / (1 + .2 * j), [-.5, .1, .5][j], .6)
        if bass: s.rein(ton(s, hz(g), T + .8, streicher(260), .5, 1.0, .001, 2, .002), b, -.1, laut * bass, 0, .2)
def lied(s, noten, klangf, laut, start=0, links=0., hall=.6, schritt=1.0):
    """Noten eines Takts durch Leerzeichen, '-' haelt, '.' schweigt"""
    for b, takt in enumerate(noten):
        w = takt.split()
        for i, q in enumerate(w):
            if q in "-.": continue
            l = 1
            while i + l < len(w) and w[i + l] == "-": l += 1
            s.rein(klangf(hz(q), l * schritt * s.beat), start + b, i * schritt, laut * s.r.uniform(.9, 1.05), links, hall)
def kaue():
    s = Spur(11, 126, 6, 16); f = "Em C G D Em Am C B C G D Em Am Em B Em".split(); flaeche(s, f, harmonium, .13, .5, .9)
    for b, a in enumerate(f):
        ak = AK[a][1].split()
        for i, k in enumerate([0, 1, 2, 1, 2, 1]): s.rein(zupf(s, hz(ak[k]), 2.2, .95), b, i, .36 if i in (0, 3) else .24, [-.4, .15, .4][k], .35)
        if b % 4 == 3: s.rein(amboss(s.r, 1180, 1.0, .3), b, 3, .035, .6, 1.0)
    l = ["E4 - G4 F#4 - D4", "E4 - - . . .", "D4 - G4 B4 - A4", "F#4 - - . . .", "E4 - G4 F#4 - D4", "C4 - E4 A4 - G4", "G4 - F#4 E4 - C4", "D#4 - - B3 - -", "C5 - B4 G4 - E4", "D5 - B4 G4 - -", "A4 - F#4 D4 - F#4", "G4 - E4 B3 - -", "C5 - B4 A4 - E4", "G4 - F#4 E4 - G4", "F#4 - D#4 B3 - D#4", "E4 - - - - ."]
    lied(s, l, lambda h, d: ton(s, h, d + .5, floete, .07, .35, .006, 2), .26, links=.2, hall=.7); lied(s, l[:8], lambda h, d: zupf(s, h * 2, 2.0, 1.1), .10, links=-.3); s.fertig("kaue", -22, 2.6, 3200)
def abstieg():
    s = Spur(12, 76, 4, 16); f = "Em Em F Em C C Am B Em Em F F Am F#o B Em".split(); flaeche(s, f, chor("o"), .20, 1.3, 1.8, .9, .5, 4); flaeche(s, f, streicher(700), .07, 1.6, 1.8, 0); wind(s, .028, 330)
    for b, a in enumerate(f):
        ak = AK[a][1].split()
        for i, k in ((0, 0), (1.5, 1), (2.5, 2), (3.5, 1)): s.rein(zupf(s, hz(ak[k]), 3.0, .7), b, i, .24 if i else .32, [-.5, .3, .1][k], .6)
        for i in s.r.choice(16, 4, replace=False): s.rein(glocke(s, hz(ak[int(s.r.integers(3))]) * 8, 1.0, .2), b, i * .25, s.r.uniform(.015, .04), s.r.uniform(-.9, .9), 1.0)
        s.rein(pauke(s.r, 46, 1.4, .25), b, 0, .30, 0, .5)
        if b % 2: s.rein(amboss(s.r, 540, 1.6, .5), b, 2, .06, .7, 1.0); s.rein(amboss(s.r, 540, 1.6, .5), b, 2.75, .035, .7, 1.0)
    l = [". . E4 - G4 - F#4 D4", "E4 - - - - - . .", ". . F4 - A4 - G4 E4", "E4 - - - B3 - - -", ". . G4 - E4 - D4 C4", "E4 - - - - - . .", "A4 - G4 - E4 - C4 -", "D#4 - - - F#4 - - ."]
    lied(s, l, lambda h, d: ton(s, h, d + .7, streicher(1500), .14, .5, .006, 3), .20, 8, .25, .8, .5); lied(s, l[:2], lambda h, d: ton(s, h * .5, d + .7, chor("u"), .2, .6, .005, 3), .30, 2, -.3, .9, .5); s.fertig("abstieg", -23.5, 4.4, 2600)
def _trommeln(s, muster, dicht=.13, f=58):
    for b in range(s.takte):
        for i, l in muster: s.rein(pauke(s.r, f), b, i, .60 * l, 0, .2)
        for i in range(s.takt * 4): s.rein(rahmen(s.r, s.r.uniform(1300, 2000)), b, i / 4, (dicht * 2 if i / 4 in (1, 3) else dicht) * s.r.uniform(.7, 1.1), .35 if i % 2 else -.35, .15)
def _lauf(s, folge, laut, muster, hoch=2.0):
    for b, a in enumerate(folge):
        g = hz(AK[a][0]) * hoch
        while g < 80: g *= 2
        for i, m in enumerate(muster): 
            if m: s.rein(ton(s, g * m, .5 * s.beat * .95 + .06, streicher(1200), .010, .10, 0, 2, .005), b, i * .5, laut * (1.0 if i % 4 == 0 else .7), -.25, .2)
def kampf():
    s = Spur(13, 124, 4, 24); f = "Em Em F Em Em Em C B Em Em F Em Am C F#o B C C G D Am Em B B".split(); _trommeln(s, ((0, 1), (1.5, .6), (2, .75), (3.5, .5))); _lauf(s, f, .38, [1, 1, 1.5, 1, 2, 1, 1.5, 1]); flaeche(s, f[:16] + f[16:], streicher(900), .055, .15, .3, 0)
    for b in range(24): 
        for i in (1, 3): s.rein(amboss(s.r, 700 if i == 1 else 560, .8, .8), b, i, .11, .5, .35)
        for i in range(8): s.rein(filt(s.r.standard_normal(1800), 5000, 10500) * np.exp(-np.arange(1800) / 300), b, i * .5, .22 if i % 2 == 0 else .10, .5 if i % 2 else -.5, .1)
        if b % 8 == 7:
            for i in range(6): s.rein(pauke(s.r, 80 + 7 * i, .5, 1.4), b, 2.5 + i * .25, .20 + .05 * i, .2)
    l = ["E4 - G4 F#4 - D4 E4 -", "- - . . B3 - D4 -", "F4 - A4 G4 - E4 F4 -", "E4 - - - . . . ."]; m = ["C5 - B4 G4 - E4 G4 -", "E4 - G4 C5 - B4 A4 -", "B4 - D5 B4 - G4 D4 -", "F#4 - A4 F#4 - D4 E4 F#4", "A4 - C5 A4 - E4 G4 -", "G4 - B4 E5 - D5 B4 -", "D#5 - B4 F#4 - D#4 F#4 -", "B4 - - - - - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + .15, blech, .03, .14, .004, 3), .24, 4, .1, .4, .5); lied(s, l, lambda h, d: ton(s, h, d + .15, blech, .03, .14, .004, 3), .24, 12, .1, .4, .5); lied(s, m, lambda h, d: ton(s, h, d + .2, streicher(2000), .04, .18, .006, 4), .26, 16, -.1, .45, .5); s.fertig("kampf", -20.5, 1.5, 3000)
def waechter():
    """Das Stueck des Alten Mannes, bis 1.1.0 galt es fuer alle Waechter. waechter.py ruft es auf"""
    s = Spur(14, 104, 4, 24); f = "Em F Em F Em F C B Em F Em F Am F#o F B C D Em Em C Am F B".split(); _trommeln(s, ((0, 1.1), (1.5, .8), (3, .9)), .10, 50); _lauf(s, f, .34, [1, 0, 0, 1, 0, 0, 1.5, 1]); flaeche(s, f, chor("a"), .16, .25, .6, 0, 1, 4); flaeche(s, f, blech, .10, .08, .4, .5, .5)
    for b in range(24):
        if b % 2 == 0: s.rein(glocke(s, hz("E2") if b % 4 == 0 else hz("F2"), 6), b, 0, .32, 0, .8)
        s.rein(amboss(s.r, 380, 1.6, .7), b, 3, .16, -.4, .5)
        if b % 8 == 7:
            for i in range(8): s.rein(pauke(s.r, 66 + 6 * i, .5, 1.5), b, 2 + i * .25, .22 + .05 * i, .2)
    l = ["E4 - - G4 - - F#4 D4", "F4 - - - - - . .", "E4 - - B4 - - A4 G4", "F4 - - A4 - - G4 F4", "E4 - - G4 - - B4 E5", "F5 - - E5 - - C5 A4", "G4 - - E4 - - C4 E4", "D#4 - - - F#4 - - -"]; m = ["E5 - - D5 - - C5 B4", "D5 - - A4 - - F#4 A4", "B4 - - G4 - - E4 G4", "B4 - - - E5 - - -", "E5 - - C5 - - G4 C5", "C5 - - A4 - - E4 A4", "C5 - - A4 - - F4 A4", "B4 - - - D#5 - - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .2, blech, .04, .2, .004, 4), .26, 8, .1, .45, .5); lied(s, m, lambda h, d: ton(s, h, d + .3, chor("a"), .08, .25, .006, 4), .34, 16, 0, .6, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .04, .2, .004, 3), .18, 16, .2, .4, .5); s.fertig("waechter_alter_mann", -20, 2.4, 2800)
def _becken(s, b, i, laut, links=.4): s.rein(filt(s.r.standard_normal(2400), 5200, 10500) * np.exp(-np.arange(2400) / 420), b, i, laut, links, .15)
def unterhollern():
    """Schiefer Walzer auf einer Spieluhr, darunter tickt es"""
    s = Spur(21, 104, 3, 32); f = "Am E Am Dm Am F B E Am E Am Dm F Dm E Am C G C F Dm Am B E Am Dm Am Bb F Dm E Am".split(); flaeche(s, f, harmonium, .085, .35, .8, .55)
    for b, a in enumerate(f):
        g, ak = AK[a]; ak = ak.split(); s.rein(zupf(s, hz(g) * 2, 1.8, .6), b, 0, .40, -.2, .3)
        for i in (1, 2): [s.rein(zupf(s, hz(q) * (1 if b % 2 else 1.004), .9, .8), b, i + .02 * k, .15, .35, .4) for k, q in enumerate(ak)]
        for i in range(3): s.rein(rahmen(s.r, 2300 if i % 2 else 1800), b, i, .045, -.6, .3)
        if b % 8 == 7: s.rein(glocke(s, hz("A3"), 4.0, .6), b, 2, .10, .5, .9)
    l = ["E5 - C5", "B4 - D5", "C5 - A4", "A4 - F5", "E5 - A4", "C5 - A4", "D#5 - F#4", "G#4 - -", "E5 - C5", "B4 - D5", "C5 - A4", "F5 - D5", "C5 - A4", "D5 - F4", "G#4 - B4", "A4 - -", "G5 - E5", "D5 - B4", "E5 - C5", "A4 - C5", "F5 - D5", "C5 - E5", "F#5 - D#5", "E5 - -", "A5 - E5", "F5 - D5", "E5 - C5", "D5 - Bb4", "C5 - A4", "D5 - F5", "E5 - G#4", "A4 - -"]
    lied(s, l, lambda h, d: glocke(s, h * 2, 1.6, .5) + .0, .17, links=.15, hall=.8); lied(s, l[16:], lambda h, d: ton(s, h * .5, d + .4, floete, .08, .3, .006, 2), .20, 16, -.3, .7); s.fertig("unterhollern", -23, 2.8, 3000)
def kampf_unterhollern():
    """Derselbe Walzer, nur rennt er jetzt"""
    s = Spur(22, 186, 3, 48); f = "Am Am E E Am Am Dm E F F Dm Dm B B E E Am Am E E Am Am Dm E C C G G F Dm E Am F F C C Dm Dm Am Am Bb Bb F F B B E E".split(); flaeche(s, f, streicher(900), .06, .08, .2, 0)
    for b, a in enumerate(f):
        g, ak = AK[a]; ak = ak.split(); s.rein(pauke(s.r, 60), b, 0, .55, 0, .2); s.rein(ton(s, hz(g) * (2 if hz(g) < 75 else 1), .42, streicher(1300), .01, .12, 0, 2, .005), b, 0, .42, -.25, .2)
        for i in (1, 2): [s.rein(ton(s, hz(q), .16, streicher(1700), .008, .08, 0, 2, .005), b, i, .12, .3 - .2 * k, .25) for k, q in enumerate(ak)]; s.rein(rahmen(s.r, 1700), b, i, .22, .35, .15)
        for i in range(6): s.rein(rahmen(s.r, 2300), b, i / 2, .06, -.4, .1)
        if b % 4 == 3: s.rein(rahmen(s.r, 1500), b, 2.5, .24, .2, .2); s.rein(amboss(s.r, 620, .8, .7), b, 2, .10, .5, .4)
        if b % 8 == 0: _becken(s, b, 0, .35); s.rein(glocke(s, hz("A3"), 3, .7), b, 0, .14, -.4, .7)
    l = ["E5 C5 A4", "E5 - -", "D5 B4 G#4", "D5 - -", "C5 A4 E4", "C5 - E5", "F5 - D5", "E5 - B4", "A5 F5 C5", "A5 - -", "F5 D5 A4", "F5 - -", "F#5 D#5 B4", "F#5 - A5", "G#5 - E5", "B4 - -"]
    m = ["G5 - E5", "C5 - G5", "D5 - B4", "G4 - B4", "C5 - A4", "D5 - F5", "E5 - G#5", "A5 - -", "C6 - A5", "F5 - A5", "G5 - E5", "C5 - E5", "F5 - D5", "A4 - D5", "E5 - C5", "A4 - E5", "F5 - D5", "Bb4 - D5", "C5 - A4", "F4 - A4", "D#5 - B4", "F#4 - B4", "G#4 - B4", "E5 - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .1, streicher(2200), .015, .1, .005, 4), .24, 0, .1, .4); lied(s, l[:8], lambda h, d: glocke(s, h * 2, .8, .4), .07, 16, .4, .6); lied(s, l[:8], lambda h, d: ton(s, h * .5, d + .12, blech, .02, .1, .003, 3), .22, 16, -.1, .4); lied(s, m, lambda h, d: ton(s, h * .5, d + .14, blech, .02, .12, .004, 3), .24, 24, .15, .4); lied(s, m[8:], lambda h, d: ton(s, h, d + .1, streicher(2200), .02, .1, .006, 4), .16, 32, -.2, .5); s.fertig("kampf_unterhollern", -20.5, 1.5, 3000)
def _wellen(s, laut, jede):
    n = int(s.beat * s.takt * jede * SR); t = np.arange(n) / n
    for b in range(0, s.takte, jede): x = filt(s.r.standard_normal(n), 180, 1500) * np.sin(np.pi * t) ** 2.2; s.rein(x, b, 0, laut, -.45, .3); s.rein(np.roll(x[::-1], n // 9) * .8, b, .6, laut, .45, .3)
def meer():
    """Langsames Lied der Ruderer, die Wellen atmen mit"""
    s = Spur(23, 132, 6, 20); f = "Dm Dm C Dm F C Dm Am Bb F C Dm Gm Dm Am Dm F C Bb Am".split(); flaeche(s, f, chor("u"), .22, 1.0, 1.4, .8, 1, 4); flaeche(s, f, harmonium, .05, .6, .9, 0); _wellen(s, .075, 2)
    for b, a in enumerate(f):
        ak = AK[a][1].split()
        for i, k in enumerate([0, 1, 2, 2, 1, 0]): s.rein(zupf(s, hz(ak[k]), 2.6, .55), b, i, .24 if i in (0, 3) else .13, [-.45, .1, .45][k], .6)
        s.rein(pauke(s.r, 44, 1.5, .2), b, 0, .26, 0, .6)
        if b % 4 == 1: s.rein(glocke(s, hz("A2"), 6, .4), b, 3, .07, .7, 1.0)
        if b % 5 == 4: s.rein(ton(s, hz("D3"), 2.6, lambda q, k: .7 / k ** 1.6, .7, 1.4, .001, 2), b, 2, .07, -.7, 1.2)
    l = ["D4 - F4 A4 - G4", "F4 - D4 - - .", "E4 - G4 C5 - G4", "A4 - - - - .", "C5 - A4 F4 - A4", "G4 - E4 C4 - E4", "F4 - E4 D4 - F4", "E4 - - - - .", "D5 - Bb4 F4 - Bb4", "A4 - C5 A4 - F4", "G4 - E4 C4 - G4", "F4 - D4 - - .", "Bb4 - A4 G4 - D4", "F4 - A4 D5 - A4", "C5 - A4 E4 - G4", "D4 - - - - ."]
    lied(s, l, lambda h, d: ton(s, h, d + .6, floete, .10, .4, .007, 2), .25, links=.2, hall=.9); lied(s, l[8:], lambda h, d: ton(s, h * .5, d + .8, chor("o"), .2, .6, .005, 4), .26, 8, -.2, .9); s.fertig("meer", -23.5, 4.2, 2400)
def kampf_meer():
    """Alle Mann an Deck: stampfender Sechsachtel"""
    s = Spur(24, 264, 6, 32); f = "Dm Dm Dm C Dm Dm Bb C F F C C Bb Gm Am Am Dm Dm C C Bb Bb F C Gm Gm Dm Dm Bb C Am Am".split(); flaeche(s, f, streicher(800), .06, .12, .25, 0); flaeche(s, f, chor("o"), .09, .15, .4, 0, .5, 4)
    for b, a in enumerate(f):
        g = hz(AK[a][0]) * (2 if hz(AK[a][0]) < 72 else 1)
        for i, l in ((0, 1.1), (3, .8), (5, .45)): s.rein(pauke(s.r, 52), b, i, .56 * l, 0, .2)
        for i, m in enumerate((1, 1, 1.5, 1, 1.5, 2)): s.rein(ton(s, g * m, .24, streicher(1200), .01, .09, 0, 2, .005), b, i, .36 if i in (0, 3) else .22, -.25, .2)
        for i in range(6): s.rein(rahmen(s.r, 1900), b, i, .20 if i == 3 else .09, .35 if i % 2 else -.35, .15)
        if b % 2: s.rein(amboss(s.r, 430, 1.1, .6), b, 3, .12, .5, .5)
        if b % 8 == 0: s.rein(glocke(s, hz("D3"), 4, .6), b, 0, .18, -.4, .7); _becken(s, b, 0, .4)
        if b % 8 == 7:
            for i in range(6): s.rein(pauke(s.r, 72 + 6 * i, .5, 1.4), b, i, .20 + .05 * i, .2)
    l = ["D4 - F4 A4 - A4", "A4 - G4 F4 - E4", "D4 - F4 A4 - D5", "C5 - - G4 - -", "D4 - F4 A4 - A4", "A4 - Bb4 A4 - F4", "D5 - Bb4 F4 - D4", "E4 - - G4 - -", "A4 - C5 F5 - C5", "A4 - F4 A4 - C5", "G4 - C5 E5 - C5", "G4 - E4 G4 - C5", "Bb4 - D5 F5 - D5", "G4 - Bb4 D5 - Bb4", "C5 - A4 E4 - A4", "A4 - - - - ."]
    lied(s, l, lambda h, d: ton(s, h, d + .12, blech, .025, .12, .003, 3), .25, 0, .1, .4); lied(s, l[8:], lambda h, d: ton(s, h * 2, d + .1, floete, .02, .1, .006, 2), .10, 8, .4, .6); lied(s, l[:8], lambda h, d: ton(s, h, d + .2, chor("a"), .04, .16, .004, 4), .30, 16, -.1, .5); lied(s, l[:8], lambda h, d: ton(s, h, d + .12, streicher(2100), .025, .12, .005, 4), .16, 16, .25, .4)
    m = ["D5 - Bb4 G4 - Bb4", "D5 - G5 F5 - D5", "A4 - D5 F5 - D5", "A4 - F4 D4 - F4", "Bb4 - D5 F5 - D5", "E5 - C5 G4 - C5", "E5 - C5 A4 - C5", "E5 - - C#5 - -"]; lied(s, m, lambda h, d: ton(s, h, d + .12, blech, .025, .12, .003, 3), .24, 24, .1, .4); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, chor("a"), .04, .16, .004, 4), .30, 24, -.2, .5); s.fertig("kampf_meer", -20.5, 1.7, 2900)
def himmel():
    """Glas und Weite. Fast nichts bewegt sich"""
    s = Spur(25, 66, 4, 16); f = "Cj Cj D D Em Em Bm Bm Cj Cj Fl Fl Am Bm Cj D".split(); flaeche(s, f, chor("o"), .17, 1.6, 2.2, .5, 1, 5); flaeche(s, f, streicher(1500), .045, 1.8, 2.2, .5, 2); wind(s, .020, 620)
    for b, a in enumerate(f):
        ak = AK[a][1].split()
        for i in range(8): s.rein(glocke(s, hz(ak[[0, 1, 2, 1, 2, 0, 1, 2][i]]) * (4 if i % 3 == 2 else 2), 2.6, .3), b, i * .5, .085 if i % 2 == 0 else .05, [-.6, .2, .6, -.1, .4, -.4, .1, .7][i], 1.0)
        if b % 2 == 0: s.rein(pauke(s.r, 38, 2.0, .15), b, 0, .30, 0, .7)
        for i in s.r.choice(16, 3, replace=False): s.rein(glocke(s, hz(ak[int(s.r.integers(3))]) * 8, 1.4, .15), b, i * .25, s.r.uniform(.012, .03), s.r.uniform(-.9, .9), 1.1)
    l = ["E5 - - G5 - - F#5 D5", "E5 - - - - - . .", "F#5 - - A5 - - G5 E5", "D5 - - - - - . .", "E5 - - B4 - - G4 B4", "E5 - - - - - . .", "D5 - - F#5 - - E5 C#5", "B4 - - - - - . .", "G5 - - E5 - - B4 E5", "C5 - - - - - . .", "E5 - - B4 - - A4 B4", "E5 - - - - - . .", "C5 - - E5 - - A5 G5", "F#5 - - D5 - - B4 -", "E5 - - G5 - - F#5 D5", "D5 - - - - - . ."]
    lied(s, l, lambda h, d: ton(s, h, d + 1.0, floete, .22, .7, .006, 2), .16, 0, .25, 1.0, .5); lied(s, l[8:], lambda h, d: ton(s, h * .5, d + 1.0, streicher(1800), .25, .7, .006, 4), .13, 8, -.3, .9, .5); s.fertig("himmel", -24, 5.2, 3400)
def kampf_himmel():
    """Sturm in Drei-drei-zwei, die Glocken laufen mit"""
    s = Spur(26, 138, 4, 28); f = "Em Em Cj Cj Em Em Bm D Em Em Cj Cj Am Bm Cj D G G D D Am Am Em Bm Cj Cj Fl B".split(); _trommeln(s, ((0, 1.05), (1.5, .8), (3, .7)), .11, 54); _lauf(s, f, .33, [1, 1.5, 2, 1, 1.5, 2, 1, 1.5]); flaeche(s, f, chor("a"), .11, .12, .5, 0, 1, 4); flaeche(s, f, streicher(1000), .05, .1, .3, 0)
    for b, a in enumerate(f):
        ak = AK[a][1].split()
        for i in range(16): s.rein(glocke(s, hz(ak[[0, 1, 2, 0, 1, 2, 1, 2][i % 8]]) * (4 if i % 8 in (2, 5, 7) else 2), .7, .4), b, i * .25, .075 if i in (0, 6, 12) else .040, .6 * np.sin(i * .8), .5)
        for i in (1, 3): _becken(s, b, i, .24, .5)
        if b % 4 == 0: s.rein(glocke(s, hz("E3"), 4, .7), b, 0, .20, -.3, .7)
        if b % 8 == 7 or b == 27:
            for i in range(8): s.rein(pauke(s.r, 68 + 6 * i, .5, 1.5), b, 2 + i * .25, .20 + .05 * i, .2)
    l = ["E5 - - G5 - - F#5 D5", "E5 - - - B4 - - -", "G5 - - E5 - - B4 C5", "E5 - - - - - . .", "E5 - - G5 - - B5 A5", "G5 - - F#5 - - E5 -", "D5 - - F#5 - - B4 D5", "F#5 - - A5 - - - -"]
    m = ["B5 - - G5 - - D5 G5", "B5 - - A5 - - G5 -", "A5 - - F#5 - - D5 F#5", "A5 - - - - - . .", "C6 - - A5 - - E5 A5", "C6 - - B5 - - A5 -", "G5 - - E5 - - B4 E5", "F#5 - - D5 - - F#5 -", "E5 - - G5 - - B5 -", "C6 - - B5 - - G5 E5", "A5 - - E5 - - B4 E5", "D#5 - - F#5 - - B5 -"]
    lied(s, l, lambda h, d: ton(s, h, d + .2, streicher(2300), .03, .16, .006, 4), .24, 4, .1, .5, .5); lied(s, l[:4], lambda h, d: ton(s, h * .5, d + .2, blech, .03, .14, .003, 3), .24, 12, -.1, .4, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .03, .14, .004, 3), .24, 16, .1, .4, .5); lied(s, m, lambda h, d: ton(s, h, d + .25, chor("a"), .05, .2, .006, 4), .22, 16, -.2, .6, .5); s.fertig("kampf_himmel", -20.5, 2.2, 3200)
# --- Schichten: gleich lang und im selben Takt wie ihr Stueck, kern/klang.gd blendet sie dazu ---
def schatten(name, saat, bpm, takt, takte, folge, noten, schritt, start, hall_s=5.0):
    """Je tiefer die Sohle, desto lauter: das Lied kommt verstimmt und zu spaet zurueck, darunter reibt ein Halbton, weit weg singt jemand abwaerts"""
    s = Spur(saat, bpm, takt, takte); f = folge.split(); T = takt * s.beat
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 45 else 1; an = b % 4 in (1, 2)
        s.rein(ton(s, g * (1.0595 if an else 1.0), T * 1.5, streicher(420), T * .5, T * .6, .004, 3, .009), b, 0, .30 if an else .20, -.2, .8)
        if b % 2: h = hz(AK[a][1].split()[b % 3]); s.rein(gleit(s, [(0, h * 1.03), (.5, h * 1.01), (1, h * .917)], T * 1.7, chor("u"), T * .5, T * .8), b, takt * .25, .34, .7 if b % 4 == 1 else -.7, 1.3)
        if b % 4 == 3: x = glocke(s, hz(AK[a][1].split()[0]) * 1.03, 3.0, .5)[::-1] * np.linspace(0, 1, int(3.0 * SR)) ** 2; s.rein(x, b, 0, .16, .5, .9)
    lied(s, noten, lambda h, d: glocke(s, h * 1.024, 2.4, .35) + .35 * np.roll(glocke(s, h * .985, 2.4, .2), int(.11 * SR)), .20, start, -.55, 1.2, schritt)
    s.t = np.roll(s.t, int(1.5 * s.beat * SR), 1); s.h = np.roll(s.h, int(1.5 * s.beat * SR), 1); s.fertig(name + "_schatten", -25, hall_s, 2200, True)
def abstieg_schatten(): schatten("abstieg", 112, 76, 4, 16, "Em Em F Em C C Am B Em Em F F Am F#o B Em", ["E4 - G4 -", "E4 - - -", ". . . .", "B3 - - -", "G4 - E4 -", "E4 - - -", ". . C4 -", "D#4 - - -"], 1.0, 4)
def unterhollern_schatten(): schatten("unterhollern", 121, 104, 3, 32, "Am E Am Dm Am F B E Am E Am Dm F Dm E Am C G C F Dm Am B E Am Dm Am Bb F Dm E Am", ["E4 - C4", "B3 - D4", "C4 - A3", "A3 - -", ". . .", ". . .", "D#4 - F#4", "G#3 - -", "E4 - C4", "B3 - D4", "C4 - A3", "F4 - -"], 1.0, 4)
def meer_schatten(): schatten("meer", 123, 132, 6, 20, "Dm Dm C Dm F C Dm Am Bb F C Dm Gm Dm Am Dm F C Bb Am", ["D4 - F4 A4 - G4", "F4 - D4 - - .", ". . . . . .", "A3 - - - - .", "C5 - A4 F4 - A4", "G4 - - . . .", "F4 - E4 D4 - F4", "E4 - - - - ."], 1.0, 4, 5.5)
def himmel_schatten(): schatten("himmel", 125, 66, 4, 16, "Cj Cj D D Em Em Bm Bm Cj Cj Fl Fl Am Bm Cj D", ["E4 - G4 -", "E4 - - -", ". . . .", "D4 - - -", "E4 - B3 -", "E4 - - -", ". . D4 -", "B3 - - -"], 1.0, 4, 6.0)
def brocken(name, saat, bpm, takt, takte, folge, schlaege, schwer=.75):
    """Liegt ueber dem Kampfstueck des Gebiets: tiefere Trommeln, ein Halbton, der sich nicht aufloest, dunkle Stimmen"""
    s = Spur(saat, bpm, takt, takte); f = folge.split(); T = takt * s.beat; zwei = takt * s.beat < 1.5      # kurze Takte: nur jeder zweite traegt
    for b, a in enumerate(f):
        g = hz(AK[a][0]); g *= 2 if g < 50 else 1
        for i, l in schlaege: s.rein(pauke(s.r, 39, 1.3, 1.1), b, i, schwer * l, 0, .35)
        if not (zwei and b % 2):
            d = T * (2 if zwei else 1); s.rein(ton(s, g * 2, d + .5, chor("o"), .2, .5, .006, 4), b, 0, .42, -.3, .7); s.rein(ton(s, g * 2 * 1.0595, d + .3, chor("u"), .35, .5, .008, 4), b, 0, .30 if b % 4 > 1 else .16, .3, .7)
        if b % 4 == 3: s.rein(ton(s, g, T * .98, blech, T * .8, .08, .003, 4) * np.linspace(.15, 1, int(T * .98 * SR)) ** 1.6, b, 0, .55, .1, .4)
        if b % 4 == 0: s.rein(glocke(s, hz("E2") * (1.0595 if b % 8 else 1), 5, .7), b, 0, .36, -.5, .8)
        je = 4 if s.beat > .4 else 2; n = takt * je
        for i in range(n): s.rein(ton(s, g * 4 * (1.0595 if b % 4 > 1 else 1), s.beat / je * .9, streicher(1500), .008, .03, 0, 1), b, i / je, .055 + .05 * (i / n), .5, .3)
    s.fertig(name + "_brocken", -25, 2.0, 2400, True)
def kampf_brocken(): brocken("kampf", 113, 124, 4, 24, "Em Em F Em Em Em C B Em Em F Em Am C F#o B C C G D Am Em B B", ((0, 1.1), (1.5, .6), (3, .85), (3.5, .6)))
def kampf_unterhollern_brocken(): brocken("kampf_unterhollern", 122, 186, 3, 48, "Am Am E E Am Am Dm E F F Dm Dm B B E E Am Am E E Am Am Dm E C C G G F Dm E Am F F C C Dm Dm Am Am Bb Bb F F B B E E", ((0, 1.1), (2, .6)))
def kampf_meer_brocken(): brocken("kampf_meer", 124, 264, 6, 32, "Dm Dm Dm C Dm Dm Bb C F F C C Bb Gm Am Am Dm Dm C C Bb Bb F C Gm Gm Dm Dm Bb C Am Am", ((0, 1.1), (3, .7), (4, .5)))
def kampf_himmel_brocken(): brocken("kampf_himmel", 126, 138, 4, 28, "Em Em Cj Cj Em Em Bm D Em Em Cj Cj Am Bm Cj D G G D D Am Am Em Bm Cj Cj Fl B", ((0, 1.1), (1.5, .8), (3, .9)))
STUECKE = "kaue abstieg kampf unterhollern kampf_unterhollern meer kampf_meer himmel kampf_himmel abstieg_schatten unterhollern_schatten meer_schatten himmel_schatten kampf_brocken kampf_unterhollern_brocken kampf_meer_brocken kampf_himmel_brocken".split()
if __name__ == "__main__":
    for n in sys.argv[1:] or STUECKE: globals()[n]()
