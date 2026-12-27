"""Die Stuecke von Nethermost: python tools/klang/musik.py [kaue|abstieg|kampf|waechter ...]. Alle teilen ein Motiv (E G F# D, dann abwaerts), jedes hat eigenen Takt und eigene Harmonie."""
import sys
from bausteine import *
AK = {"Em": ("E2", "E3 B3 G4"), "C": ("C2", "G3 C4 E4"), "G": ("G2", "G3 B3 D4"), "D": ("D2", "F#3 A3 D4"), "Am": ("A1", "A3 C4 E4"), "B": ("B1", "F#3 B3 D#4"), "F": ("F1", "F3 A3 C4"), "Bm": ("B1", "F#3 B3 D4"), "A": ("A1", "E3 A3 C#4"), "F#o": ("F#1", "F#3 A3 C4")}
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
    s = Spur(14, 104, 4, 24); f = "Em F Em F Em F C B Em F Em F Am F#o F B C D Em Em C Am F B".split(); _trommeln(s, ((0, 1.1), (1.5, .8), (3, .9)), .10, 50); _lauf(s, f, .34, [1, 0, 0, 1, 0, 0, 1.5, 1]); flaeche(s, f, chor("a"), .16, .25, .6, 0, 1, 4); flaeche(s, f, blech, .10, .08, .4, .5, .5)
    for b in range(24):
        if b % 2 == 0: s.rein(glocke(s, hz("E2") if b % 4 == 0 else hz("F2"), 6), b, 0, .32, 0, .8)
        s.rein(amboss(s.r, 380, 1.6, .7), b, 3, .16, -.4, .5)
        if b % 8 == 7:
            for i in range(8): s.rein(pauke(s.r, 66 + 6 * i, .5, 1.5), b, 2 + i * .25, .22 + .05 * i, .2)
    l = ["E4 - - G4 - - F#4 D4", "F4 - - - - - . .", "E4 - - B4 - - A4 G4", "F4 - - A4 - - G4 F4", "E4 - - G4 - - B4 E5", "F5 - - E5 - - C5 A4", "G4 - - E4 - - C4 E4", "D#4 - - - F#4 - - -"]; m = ["E5 - - D5 - - C5 B4", "D5 - - A4 - - F#4 A4", "B4 - - G4 - - E4 G4", "B4 - - - E5 - - -", "E5 - - C5 - - G4 C5", "C5 - - A4 - - E4 A4", "C5 - - A4 - - F4 A4", "B4 - - - D#5 - - -"]
    lied(s, l, lambda h, d: ton(s, h, d + .2, blech, .04, .2, .004, 4), .26, 8, .1, .45, .5); lied(s, m, lambda h, d: ton(s, h, d + .3, chor("a"), .08, .25, .006, 4), .34, 16, 0, .6, .5); lied(s, m, lambda h, d: ton(s, h * .5, d + .2, blech, .04, .2, .004, 3), .18, 16, .2, .4, .5); s.fertig("waechter", -20, 2.4, 2800)
if __name__ == "__main__":
    for n in sys.argv[1:] or ["kaue", "abstieg", "kampf", "waechter"]: globals()[n]()
