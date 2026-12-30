"""Klangerzeugung fuer Nethermost, alles selbst berechnet. Musik wird ringfoermig geschrieben (auch der Hall), so hat keine Schleife eine Naht."""
import wave
from pathlib import Path
import numpy as np
SR = 32000
AUS = Path(__file__).resolve().parents[2] / "klang"
STUFE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
def hz(n):
    v = STUFE[n[0]] + n.count("#") - n.count("b") + 12 * (int(n[-1]) + 1); return 440 * 2 ** ((v - 69) / 12)
def schreibe(pfad, x):
    pfad.parent.mkdir(parents=True, exist_ok=True); x = np.atleast_2d(x); w = wave.open(str(pfad), "wb"); w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1).T * 32000).astype("<i2").tobytes()); w.close()
class Spur:
    def __init__(s, saat, bpm, takt, takte): s.beat, s.takt, s.takte = 60 / bpm, takt, takte; s.n = round(SR * s.beat * takt * takte); s.t = np.zeros((2, s.n)); s.h = np.zeros((2, s.n)); s.r = np.random.default_rng(saat)
    def rein(s, x, takt, schlag, laut, links=0.0, hall=0.4):
        i = (int((takt * s.takt + schlag) * s.beat * SR) + np.arange(len(x))) % s.n; p = (links + 1) * np.pi / 4
        for c, g in ((0, np.cos(p)), (1, np.sin(p))): np.add.at(s.t[c], i, x * laut * g); np.add.at(s.h[c], i, x * laut * g * hall)
    def fertig(s, name, ziel_db, hall_s=3.0, dunkel=3000, mono=False):
        N = s.n; L = min(int(SR * hall_s * 1.6), N); t = np.arange(L) / SR; f = np.fft.rfftfreq(N, 1 / SR); out = np.zeros_like(s.t)
        for c in range(2):
            ir = np.zeros(N); ir[:L] = s.r.standard_normal(L) * np.exp(-6.9 * t / hall_s) * np.minimum(t / .02, 1); H = np.fft.rfft(ir) / (1 + (f / dunkel) ** 2); H /= np.sqrt(np.mean(np.abs(H) ** 2)) * 2.2
            out[c] = np.fft.irfft(np.fft.rfft(s.t[c]) + np.fft.rfft(s.h[c]) * H * (f > 90), N)
        F = np.fft.rfft(out); F *= (f / 42) ** 2 / (1 + (f / 42) ** 2) * (1 + 1.0 * f ** 2 / (f ** 2 + 1400 ** 2) + 1.2 * f ** 2 / (f ** 2 + 4000 ** 2)); out = np.fft.irfft(F, N); out *= 10 ** (ziel_db / 20) / np.sqrt(np.mean(out ** 2)); out = np.tanh(out * 1.05) / 1.05
        if mono: out = out.mean(0, keepdims=True); out *= 10 ** (ziel_db / 20) / np.sqrt(np.mean(out ** 2)); out = np.tanh(out)      # Schichten, die ueber einem Stueck liegen
        schreibe(AUS / "musik" / f"{name}.wav", out); k = N // 8; print(f"{name:9s} {N/SR:.0f} s  Spitze {np.abs(out).max():.2f}  RMS {20*np.log10(np.sqrt(np.mean(out**2))):.1f} dB  Naht {np.abs(out[:, 0]-out[:, -1]).max():.3f}  Verlauf", " ".join(f"{20*np.log10(np.sqrt(np.mean(out[:, j*k:(j+1)*k]**2))+1e-9):.0f}" for j in range(8)))
def huelle(n, an, ab):
    e = np.ones(n); a, b = min(int(an * SR), n // 2), min(int(ab * SR), n // 2)
    if a: e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if b: e[-b:] = np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return e
def ton(s, f, dauer, teile, an=.3, ab=.6, vib=.003, stimmen=3, breite=.004):
    n = int(dauer * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for _ in range(stimmen):
        g = f * (1 + s.r.uniform(-breite, breite)); w = 2 * np.pi * (g * t + g * vib / 5.1 * np.sin(2 * np.pi * s.r.uniform(4.2, 5.6) * t + s.r.uniform(0, 6)) / 6.28 * np.minimum(t / .8, 1))
        for k in range(1, 24):
            a = teile(g * k, k)
            if g * k > 9000: break
            if a > .002: x += a * np.sin(k * w + s.r.uniform(0, 6.28))
    return x * huelle(n, an, ab) / stimmen
def streicher(hell): return lambda f, k: (1 / k) * np.exp(-f / hell)
def blech(f, k): return (1 / k ** .8) * np.exp(-((f - 700) / 900) ** 2) * (1.0 if k > 1 else .8)
def harmonium(f, k): return [0, 1, .55, .35, .28, .12, .16, .05, .10][k] if k < 9 else 0
def floete(f, k): return [0, 1, .28, .14, .05, .02][k] if k < 6 else 0
def chor(vokal):
    F = {"a": ((700, 130, 1.0), (1150, 160, .5), (2700, 300, .18)), "u": ((340, 90, 1.0), (800, 140, .22), (2500, 300, .05)), "o": ((480, 100, 1.0), (880, 130, .45), (2600, 300, .09))}[vokal]
    return lambda f, k: (.10 / k + sum(g * np.exp(-((f - m) / b) ** 2 / 2) for m, b, g in F)) * .6
def zupf(s, f, dauer=2.2, hell=1.0, steif=.0002):
    n = int(dauer * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for k in range(1, 18):
        g = f * k * np.sqrt(1 + steif * k * k)
        if g > 9000: break
        x += np.sin(2 * np.pi * g * t + s.r.uniform(0, 1)) * abs(np.sin(np.pi * k * .19)) / k ** (1.35 / hell) * np.exp(-t * (1.5 + .55 * k + f / 500))
    return x * huelle(n, .002, .2)
def glocke(s, f, dauer=5.0, hell=1.0):
    n = int(dauer * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for r, a, d in ((.5, .7, .35), (1, 1, .5), (1.19, .65, .7), (1.5, .4, .9), (2, .7, .9), (2.52, .3, 1.5), (3.01, .25, 1.9), (4.1, .18 * hell, 2.8), (5.43, .10 * hell, 4)): x += a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * d)
    return x * huelle(n, .003, 1.0) * .4
def amboss(r, f=620, dauer=1.2, hell=1.0):
    n = int(dauer * SR); t = np.arange(n) / SR; x = sum(a * np.sin(2 * np.pi * f * q * t + r.uniform(0, 6)) * np.exp(-t * d) for q, a, d in ((1, 1, 5), (1.83, .7, 6), (2.76, .8, 8), (4.07, .5 * hell, 11), (5.41, .45 * hell, 15), (7.3, .3 * hell, 22)))
    return x * .35 + filt(r.standard_normal(n), 2500, 9000) * np.exp(-t * 90) * .7
def filt(x, tief, hoch): F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(F * (f / tief) ** 2 / (1 + (f / tief) ** 2) / (1 + (f / hoch) ** 4), len(x))
def pauke(r, f=58, dauer=1.1, hart=1.0):
    n = int(dauer * SR); t = np.arange(n) / SR; ph = 2 * np.pi * np.cumsum(f * (1 + 1.6 * np.exp(-t * 34))) / SR; return (np.sin(ph) + .35 * np.sin(1.59 * ph) * np.exp(-t * 7)) * np.exp(-t * 4.6) + hart * filt(r.standard_normal(n), 200, 1800) * np.exp(-t * 48) * .8
def rahmen(r, hoch=1500, ab=26, dauer=.35): n = int(dauer * SR); t = np.arange(n) / SR; return filt(r.standard_normal(n), hoch * .35, hoch) * np.exp(-t * ab) * 1.6 + .5 * np.sin(2 * np.pi * 185 * t) * np.exp(-t * 30)
def wind(s, laut, mitte=400):
    N = s.n; f = np.fft.rfftfreq(N, 1 / SR); t = np.arange(N) / N
    for c in range(2): x = np.fft.irfft(np.fft.rfft(s.r.standard_normal(N)) * np.exp(-((np.log2(np.maximum(f, 1) / mitte)) / .7) ** 2), N); s.t[c] += x / x.std() * laut * (.6 + .4 * np.sin(2 * np.pi * (3 * t + c * .2)))
def gleit(s, weg, dauer, teile, an=.4, ab=.6, stimmen=3, breite=.004):
    """Ton, der durch [(Anteil 0 bis 1, Hz), ...] gleitet"""
    n = int(dauer * SR); u = np.arange(n) / n; f = np.exp(np.interp(u, [q[0] for q in weg], np.log([q[1] for q in weg]))); k_ = int(.12 * SR); f = np.convolve(np.pad(f, k_, "edge"), np.ones(k_) / k_, "same")[k_:-k_]; x = np.zeros(n); m = f.mean()
    for _ in range(stimmen):
        w = 2 * np.pi * np.cumsum(f * (1 + s.r.uniform(-breite, breite))) / SR + .12 * np.sin(2 * np.pi * s.r.uniform(4, 5.4) * u * dauer)
        for k in range(1, 16):
            if m * k > 7000: break
            a = teile(m * k, k)
            if a > .002: x += a * np.sin(k * w + s.r.uniform(0, 6.28))
    return x * huelle(n, an, ab) / stimmen
