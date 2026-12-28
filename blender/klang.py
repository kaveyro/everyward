# Klang: alle Schichten in d-Moll-Pentatonik, gleich lang, damit sie sich ohne Bruch mischen.
import sys, os, numpy as np, wave
from concurrent.futures import ThreadPoolExecutor
SR = 32000; L = 32; N = SR * L; t = np.arange(N) / SR; OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "klang"); os.makedirs(OUT, exist_ok=True)
def f(m): return 440 * 2 ** ((m - 69) / 12)
def rund(fr): return np.round(fr * L) / L                 # ganze Schwingungen je Schleife: nahtlos
def ls(a, b, x): return np.clip((x - a) / (b - a), 0, 1)
def rausch(seed, lo, hi, n=N, steil=1.):                  # gefiltertes Rauschen, im Kreis geschlossen
    r = np.random.default_rng(seed); q = np.fft.rfftfreq(n, 1 / SR); S = (r.normal(size=q.size) + 1j * r.normal(size=q.size)) * np.exp(-((np.log(np.maximum(q, 1)) - np.log((lo * hi)**.5)) / (np.log(hi / lo) / 2))**2 * steil); x = np.fft.irfft(S, n); return x / np.abs(x).max()
def flaeche(noten, seed, hell=.5, ob=7, tief=.12):
    r = np.random.default_rng(seed); out = np.zeros((N, 2))
    for m in noten:
        for v in range(4):
            fr = f(m) * 2 ** (r.normal(0, 5) / 1200); pan = r.uniform(.15, .85); lfo = 1 - .45 * (.5 + .5 * np.sin(2 * np.pi * t * r.integers(1, 5) / L + r.uniform(0, 6)))
            s = sum(np.sin(2 * np.pi * rund(fr * k) * t + r.uniform(0, 6)) * hell**(k - 1) / k for k in range(1, ob)); out += (s * lfo)[:, None] * [1 - pan, pan]
    return out / len(noten) * tief
def hall(x, sek=4., dunkel=3000, mix=.5, seed=1):
    r = np.random.default_rng(seed); n = int(sek * SR); q = np.arange(n) / SR; out = []
    for c in range(2):
        ir = r.normal(size=n) * np.exp(-q * 6.9 / sek); l = len(x); F = np.fft.rfft(ir, l); F *= 1 / (1 + (np.fft.rfftfreq(l, 1 / SR) / dunkel)**2); F /= np.sqrt((np.abs(F)**2).mean()); out.append(np.fft.irfft(np.fft.rfft(x[:, c]) * F, l))
    return x * (1 - mix) + np.stack(out, -1) * mix
def toene(noten, seed, n, art, dauer=3.):
    r = np.random.default_rng(seed); out = np.zeros((N, 2)); q = np.arange(int(dauer * SR)) / SR
    for i in range(n):
        m = r.choice(noten); s0 = int((i + r.uniform(0, .6)) / n * N) if art != "tropf" else r.integers(0, N); fr = f(m); g = r.uniform(.35, 1); pan = r.uniform(.1, .9)
        if art == "glas": s = sum(a * np.sin(2 * np.pi * fr * k * q) * np.exp(-q * d) for k, a, d in ((1, 1, 1.5), (2.76, .5, 2.6), (5.4, .28, 4), (8.93, .12, 6)))
        elif art == "zupf": s = sum(np.sin(2 * np.pi * fr * k * q) * np.exp(-q * (1.6 + k * 1.1)) / k for k in range(1, 9)) * (1 - np.exp(-q * 400))
        elif art == "trommel": s = np.sin(2 * np.pi * (fr * .5 * q + 9 * (1 - np.exp(-q * 22)) / 6)) * np.exp(-q * 3.2) + .25 * rausch(seed + i, 60, 900, q.size) * np.exp(-q * 14)
        elif art == "tropf": s = np.sin(2 * np.pi * fr * (q + .02 * np.exp(-q * 9))) * np.exp(-q * 5) * (1 - np.exp(-q * 200))
        elif art == "ruf": s = np.sin(2 * np.pi * np.cumsum(fr * (1 + .16 * np.sin(np.pi * ls(0, dauer, q)) + .006 * np.sin(q * 30))) / SR) * np.sin(np.pi * ls(0, dauer, q))**1.5
        out[(s0 + np.arange(q.size)) % N] += (s * g)[:, None] * [1 - pan, pan]
    return out
P = lambda a, b: [m for m in range(a, b) if m % 12 in (2, 5, 7, 9, 0)]
st = lambda x: np.stack([x, np.roll(x, SR // 90)], -1)
def nord(): return hall(flaeche([50, 57, 62, 69, 76], 1, .35) + .05 * toene(P(80, 99), 2, 26, "glas", 4) + .045 * st(rausch(3, 300, 1500)) * (1 + .7 * np.sin(2 * np.pi * t * 3 / L))[:, None], 6, 6500, .6)
def ost(): return hall(flaeche([50, 57, 62, 66 - 1, 72], 4, .42) + .10 * toene(P(62, 87), 5, 46, "zupf", 3) + .03 * toene(P(86, 100), 6, 9, "ruf", .5) + .02 * st(rausch(7, 1200, 5000)), 4, 5000, .42)
def sued(): return hall(flaeche([26, 38, 41, 45], 8, .72, 10, .15) + .22 * toene([38, 38, 45], 9, 16, "trommel", 1.6) + .10 * st(rausch(10, 30, 130)) + .02 * st(np.maximum(rausch(11, 1500, 7000), .45) - .45) * 4, 4, 2200, .4)
def west(): return hall(flaeche([38, 50, 53, 60, 64 + 1], 12, .3, 5) + .07 * toene(P(74, 93), 13, 40, "tropf", 1.4) + .10 * toene([50, 53, 57], 14, 5, "ruf", 5) + .05 * st(rausch(15, 60, 400)), 7, 2600, .62)
def nordost(): return hall(flaeche([57, 62, 69, 74, 81], 31, .3) + .07 * toene(P(72, 94), 32, 34, "zupf", 3) + .05 * toene(P(84, 103), 33, 30, "glas", 4) + .03 * toene(P(79, 96), 34, 40, "tropf", 1.2) + .02 * st(rausch(35, 900, 4000)), 5, 6500, .5)
def suedost(): return hall(flaeche([38, 45, 53, 57, 60], 36, .55, 8, .13) + .12 * toene(P(50, 72), 37, 30, "zupf", 3) + .05 * toene([38, 45], 38, 8, "trommel", 1.8) + .05 * toene([62, 65, 69], 39, 5, "ruf", 4) + .025 * st(rausch(40, 500, 3500)), 5, 3200, .5)
def suedwest(): return hall(flaeche([26, 33, 38, 39 - 1], 41, .66, 9, .15) + .16 * toene([26, 33], 42, 11, "trommel", 2.2) + .10 * toene([38, 41, 45], 43, 4, "ruf", 6) + .03 * toene(P(62, 76), 44, 14, "glas", 5) + .14 * st(rausch(45, 25, 110)), 8, 1700, .6)
def nordwest(): return hall(flaeche([45, 50, 57, 64 - 2, 69, 76], 46, .28, 5, .12) + .06 * toene(P(74, 98), 47, 18, "glas", 6) + .06 * toene([62, 69, 74], 48, 4, "ruf", 6) + .02 * st(rausch(49, 200, 900)), 9, 4800, .72)
def leer(): return hall(flaeche([62, 69, 74], 16, .15, 4, .05) + .03 * st(rausch(17, 400, 2500)) + .03 * toene(P(74, 87), 18, 6, "glas", 5), 7, 4000, .6)
def kosmos(): return hall(flaeche([38, 45, 50, 57, 64, 69], 19, .5, 8, .13) + .05 * toene(P(86, 105), 20, 20, "glas", 5), 9, 7000, .7)
def innen(): return hall(flaeche([26, 38, 45, 57, 62], 21, .55, 8, .14) * (1 + .5 * np.sin(2 * np.pi * t * 12 / L))[:, None] + .12 * toene([26], 22, 24, "trommel", 1.8), 8, 3000, .6)
def wind(): return st(rausch(23, 150, 900)) * .5
def welle():
    n = N; e = ls(0, .9, t)**2 * np.exp(-np.maximum(t - .9, 0) * 1.1); s = np.sin(2 * np.pi * np.cumsum(38 + 60 * np.exp(-np.maximum(t - .85, 0) * 5)) / SR) * np.exp(-np.maximum(t - .85, 0) * 1.6) * (t > .85)
    x = st(rausch(24, 80, 5000)) * e[:, None] * .5 + st(s) * .8 + .16 * np.roll(toene([62, 69, 74, 81, 86], 25, 5, "glas", 5), 0, 0) * 0; x[int(8 * SR):] = 0; return hall(x, 5, 3500, .35)[:int(9 * SR)]
def schritt(): q = np.arange(int(.35 * SR)) / SR; return st(rausch(26, 200, 2600, q.size) * np.exp(-q * 26) * .6 + .5 * np.sin(2 * np.pi * 70 * q) * np.exp(-q * 30))
# Die acht grossen Momente: ein Stueck je Bauwerk, Schlag fuer Schlag passend zu shaders/moment.gdshaderinc
class Stueck:
    def __init__(s, sek, seed): s.n = int(sek * SR); s.x = np.zeros((s.n + 12 * SR, 2)); s.r = np.random.default_rng(seed); s.t = np.arange(s.n) / SR; s.seed = seed
    def setz(s, y, t0, g=1., pan=.5):
        a = int(t0 * SR); y = y[:max(0, len(s.x) - a)]; s.x[a:a + len(y)] += (y * g)[:, None] * [min(1, 2 - 2 * pan), min(1, 2 * pan)] if y.ndim == 1 else y * g
    def glas(s, m, t0, g=.2, d=5., pan=None): q = np.arange(int(d * SR)) / SR; fr = f(m); s.setz(sum(a * np.sin(2 * np.pi * fr * k * q) * np.exp(-q * c) for k, a, c in ((1, 1, 1.1), (2.76, .4, 2.2), (5.4, .2, 3.6), (8.93, .08, 6))) * (1 - np.exp(-q * 600)), t0, g, s.r.uniform(.1, .9) if pan is None else pan)
    def zupf(s, m, t0, g=.2, d=3.): q = np.arange(int(d * SR)) / SR; fr = f(m); s.setz(sum(np.sin(2 * np.pi * fr * k * q) * np.exp(-q * (1.4 + k)) / k for k in range(1, 9)) * (1 - np.exp(-q * 400)), t0, g, s.r.uniform(.15, .85))
    def wumms(s, t0, g=1., tief=34, d=5., rau=.35): q = np.arange(int(d * SR)) / SR; s.setz(np.sin(2 * np.pi * np.cumsum(tief + 90 * np.exp(-q * 16)) / SR) * np.exp(-q * 1.3) + rau * rausch(s.seed + int(t0 * 10), 40, 1400, q.size) * np.exp(-q * 4), t0, g)
    def zug(s, t0, t1, lo, hi, g=.3, spitz=.5):      # Rauschen, das anschwillt und abebbt
        n = int((t1 - t0) * SR); x = np.arange(n) / n; e = np.where(x < spitz, (x / spitz)**2, ((1 - x) / (1 - spitz))**1.6); r = rausch(s.seed + int(t0 * 7) + 90, lo, hi, n); s.setz(np.stack([r, np.roll(r, SR // 70)], -1) * e[:, None], t0, g)
    def chor(s, noten, t0, t1, g=.3, hell=.45, an=2., ab=3., vib=0.):
        n = int((t1 - t0) * SR); q = np.arange(n) / SR; e = np.minimum(1, q / an)**1.5 * np.minimum(1, (q[-1] - q) / ab)**1.2; y = np.zeros((n, 2))
        for m in noten:
            for v in range(4): fr = f(m) * 2**(s.r.normal(0, 6) / 1200); ph = 2 * np.pi * (fr * q + vib * np.sin(2 * np.pi * 5.1 * q + v) * fr / 900); pan = s.r.uniform(.1, .9); y += sum(np.sin(ph * k + s.r.uniform(0, 6)) * hell**(k - 1) / k for k in range(1, 7))[:, None] * [1 - pan, pan]
        s.setz(y / len(noten) * e[:, None], t0, g * .35)
    def fertig(s, sek=5, dunkel=4000, mix=.4): y = hall(s.x, sek, dunkel, mix)[:s.n + int(1.5 * SR)]; k = int(2.5 * SR); y[-k:] *= np.linspace(1, 0, k)[:, None]**1.5; return y
def m0():                                                 # Kathedrale: Glas, das aufgeht, Nordlicht als Chor
    s = Stueck(22, 101); s.zug(.4, 5, 900, 6000, .12, .8); s.chor([50, 57, 62], 1, 19, .5, .4, 5, 4); s.chor([69, 74, 76, 81], 5, 20, .55, .3, 4, 4, .5); s.wumms(4.6, .55, 40)
    for i, m in enumerate([62, 69, 74, 76, 81, 86, 88, 93]): s.glas(m, 4.7 + i * .42, .30); s.glas(m, 17.0 + (7 - i) * .4, .2)
    for i in range(46): s.glas(s.r.choice(P(81, 105)), s.r.uniform(1, 19), s.r.uniform(.02, .08), 3)
    s.wumms(20.4, .4, 46); s.glas(50, 20.4, .35); return s.fertig(7, 7000, .5)
def m1():                                                 # Pagode: ein Zupfton je Stockwerk, Gong, Bluetenwind
    s = Stueck(24, 102); s.setz(sum(np.sin(2 * np.pi * 73.4 * k * s.t[:8 * SR]) * np.exp(-s.t[:8 * SR] * (.5 + .25 * k)) / k**.8 for k in (1, 2.02, 2.96, 4.1, 5.43)), .3, .15); s.zug(2, 19, 700, 4200, .16, .5); s.chor([50, 57, 62, 65], 2, 20, .5, .35, 4, 4); s.chor([69, 72, 77], 8, 20, .35, .25, 4, 4, .4)
    for q in range(1, 8): s.zupf(62 + [0, 3, 5, 7, 10, 12, 15, 17][q], 1.6 + (7 - q) * .32, .34); s.zupf(74 + [0, 3, 5, 7, 10, 12, 15, 17][q], 1.7 + (7 - q) * .32, .16); s.wumms(18.9 + q * .55, .10 + .03 * q, 58, 1.6, .5); s.zupf(50 + [0, 3, 5, 7, 10, 12, 15, 17][q], 19.0 + q * .55, .30)
    for i in range(40): s.zupf(s.r.choice(P(69, 90)), 5 + i * .32 + s.r.uniform(0, .1), s.r.uniform(.05, .14), 2)
    return s.fertig(5, 5000, .42)
def m2():                                                 # Sonne: Zittern, Stille, Knall, Feuer, Steine fallen zurueck
    s = Stueck(25, 103); n = int(4.35 * SR); q = np.arange(n) / SR; s.setz(np.sin(2 * np.pi * np.cumsum(38 + 9 * q**2) / SR) * (q / 4.35)**1.5 * (.6 + .4 * np.sin(2 * np.pi * np.cumsum(3 + 2.2 * q**1.5) / SR)), 0, .7); s.zug(.2, 4.35, 200, 5000, .45, .97); s.chor([38, 39, 45], 1, 4.4, .5, .8, 3, .1)
    s.wumms(4.4, 1.9, 26, 8, .9); s.zug(4.4, 9.5, 60, 3000, 1.0, .02); s.zug(4.6, 21, 30, 200, .7, .25); s.zug(6, 20, 1500, 7000, .10, .5); s.chor([38, 45, 50, 57], 5.4, 21, .85, .62, 2.5, 4); s.chor([62, 65, 69], 8, 20, .5, .45, 4, 4, .5)
    for i in range(18): s.wumms(20.6 + i * .16 + s.r.uniform(0, .05), s.r.uniform(.12, .3), 60 + s.r.uniform(0, 30), .9, 1.1)
    s.wumms(23.7, .9, 32, 3); return s.fertig(5, 2600, .35)
def m3():                                                 # Schneckenhaus: Muschelhorn, das mit dem Entrollen tiefer und weiter wird
    s = Stueck(26, 104); n = 17 * SR; q = np.arange(n) / SR; ho = 110 * 2**(np.interp(q, [0, 5, 10, 14, 17], [0, 7 / 12, 0, 0, -5 / 12])); ph = 2 * np.pi * np.cumsum(ho * (1 + .004 * np.sin(2 * np.pi * 4.6 * q))) / SR; s.setz(sum(np.sin(ph * k) * a for k, a in ((1, 1), (2, .5), (3, .34), (4, .16), (5, .1))) * np.minimum(1, q / 2.5) * np.minimum(1, (17 - q) / 4), 3, .34)
    s.chor([38, 50, 53, 60], 1, 23, .5, .32, 5, 5); s.chor([65, 69, 77], 9, 21, .3, .25, 4, 5, .5); s.zug(1, 24, 60, 500, .32, .45)
    for i in range(90): t0 = s.r.uniform(1.5, 23); d = .5; z = np.arange(int(d * SR)) / SR; fr = f(s.r.choice(P(72, 96))); s.setz(np.sin(2 * np.pi * np.cumsum(fr * (1 + .5 * z / d)) / SR) * np.exp(-z * 11) * (1 - np.exp(-z * 300)), t0, s.r.uniform(.03, .12), s.r.uniform(.1, .9))
    s.wumms(23.9, .4, 38, 4, .2); return s.fertig(8, 2600, .55)
def m4():                                                 # Glasgarten: hunderte Glastoene, Fluegelschlag
    s = Stueck(24, 105); s.chor([57, 62, 69, 74], 1.5, 21, .45, .28, 4, 4); s.chor([77, 81, 86], 6, 20, .25, .2, 4, 4, .4)
    for i in range(110): s.glas(s.r.choice(P(74, 105)), 1.9 + 4.2 * (i / 110)**.9, s.r.uniform(.03, .12), 2.5); s.glas(s.r.choice(P(69, 98)), 18.4 + 3.2 * (i / 110), s.r.uniform(.03, .10), 2)
    for i in range(150): d = .16; z = np.arange(int(d * SR)) / SR; s.setz(rausch(300 + i % 9, 500, 3500, z.size) * np.sin(np.pi * z / d)**2, s.r.uniform(2.5, 19.5), s.r.uniform(.03, .12), s.r.uniform(.05, .95))
    for i, m in enumerate([62, 65, 69, 74, 77, 81]): s.zupf(m, 6 + i * 1.7, .22); s.zupf(m + 12, 6.4 + i * 1.7, .12)
    return s.fertig(5.5, 7500, .48)
def m5():                                                 # Weltenbaum: Feuer, Stille, ein einzelner heller Ton, neues Laub
    s = Stueck(25, 106); s.zug(2, 14, 300, 4500, .45, .35); s.zug(1, 15, 40, 220, .7, .4); s.wumms(2.6, .8, 34)
    n = 13 * SR; q = np.arange(n) / SR; kn = (s.r.random(n) < 26 / SR) * s.r.uniform(.2, 1, n); s.setz(np.convolve(kn, np.exp(-np.arange(900) / 90) * s.r.normal(size=900), 'same') * np.sin(np.pi * q / 13), 2.5, .35)
    s.chor([38, 45, 53, 57], 2, 14, .7, .6, 3, 3); d = 5 * SR; z = np.arange(d) / SR
    for t0, m in ((5.2, 74), (8.6, 77), (12.4, 81)): fr = f(m) * (1 + .10 * np.sin(np.pi * np.clip(z / 1.6, 0, 1)) + .008 * np.sin(z * 36)); s.setz((np.sin(2 * np.pi * np.cumsum(fr) / SR) + .3 * np.sin(4 * np.pi * np.cumsum(fr) / SR)) * np.sin(np.pi * np.clip(z / 3.2, 0, 1))**1.4, t0, .22, .6)
    s.chor([62, 65, 69, 74], 14.5, 24.5, .6, .3, 3, 3, .3)
    for i in range(60): s.zupf(s.r.choice(P(74, 98)), 15 + 7.5 * (i / 60)**.8, s.r.uniform(.05, .16), 2)
    return s.fertig(5, 3800, .42)
def m6():                                                 # Leviathan: Herzschlag, berstender Boden, Bruellen
    s = Stueck(27, 107)
    for k in range(34):
        t0 = k * 1.2566 / 2 + .3
        if t0 < 25: s.wumms(t0, .34 * min(1, .4 + t0 / 5) * (1 if t0 < 20 else (25 - t0) / 5), 44, .6, .05)
    s.zug(.2, 9, 30, 260, 1.1, .5); s.wumms(1.6, .7, 30); s.wumms(3.2, .5, 34)
    for i in range(60): d = .12; z = np.arange(int(d * SR)) / SR; s.setz(rausch(400 + i % 7, 300, 2600, z.size) * np.exp(-z * 45), s.r.uniform(1.5, 8) if i < 36 else s.r.uniform(18.5, 25), s.r.uniform(.15, .5), s.r.uniform(.1, .9))
    n = int(4.4 * SR); q = np.arange(n) / SR; e = np.minimum(1, q / .5) * np.clip((4.4 - q) / 2.4, 0, 1)**1.2; fr = np.interp(q, [0, .6, 1.6, 4.4], [48, 92, 78, 34]); ph = 2 * np.pi * np.cumsum(fr * (1 + .05 * np.sin(2 * np.pi * 23 * q))) / SR; roh = np.tanh(3 * sum(np.sin(ph * k + .3 * k) / k**.6 for k in range(1, 14))) * (.65 + .35 * np.sin(2 * np.pi * 29 * q)); s.setz((roh * .7 + 1.1 * rausch(777, 90, 1500, n)) * e, 7.6, 1.15); s.wumms(7.6, 1.2, 28, 4)
    s.chor([26, 33, 38, 39], 2, 24, .85, .68, 5, 5); s.zug(12, 24, 40, 160, .5, .4); s.wumms(24.6, 1.1, 28, 4, .7); return s.fertig(6, 1900, .42)
def m7():                                                 # Dreimaster: Eis bricht, dann Segel, Wind und ein Lied fuer die Fahrt
    s = Stueck(44, 108); s.zug(.2, 2.7, 80, 1800, .8, .95); s.wumms(2.5, 1.5, 32, 6, .9); s.wumms(40.6, .9, 34, 4, .8)
    for i in range(60): s.glas(s.r.choice(P(86, 110)), 2.5 + s.r.exponential(.7), s.r.uniform(.04, .16), 2)
    for t0 in (4.4, 5.1, 5.7): n = SR; q = np.arange(n) / SR; s.setz(rausch(int(t0 * 10), 60, 900, n) * np.exp(-q * 9), t0, .8, s.r.uniform(.3, .7))
    s.zug(4, 41, 180, 1600, .26, .4); s.chor([38, 45, 50, 57], 4, 39, .55, .4, 4, 5); s.chor([62, 69, 74], 14, 38, .32, .28, 6, 5, .4)
    lied = [(62, 2), (69, 1), (67, 1), (65, 2), (62, 2), (60, 1), (62, 1), (65, 2), (67, 2), (69, 2), (74, 2), (72, 1), (69, 1), (67, 2), (65, 1), (67, 1), (62, 4)]; t0 = 7.
    for m, l in lied: s.zupf(m, t0, .42, 4); s.zupf(m + 12, t0 + .02, .16, 3); s.zupf(m - 12, t0, .16, 4); t0 += l * 1.03
    for i in range(12): n = int(1.6 * SR); q = np.arange(n) / SR; fr = np.interp(q, [0, .8, 1.6], [820, 1350, 900]) * (1 + .02 * np.sin(q * 60)); s.setz(np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.sin(np.pi * q / 1.6)**2, 9 + i * 2.4 + s.r.uniform(0, 1), .05, s.r.uniform(.1, .9))
    return s.fertig(6, 5000, .42)
def schreib(fn):
    x = fn(); x = np.tanh(x / np.percentile(np.abs(x), 99.8) * .62); w = wave.open(os.path.join(OUT, fn.__name__ + ".wav"), "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32000).astype("<i2").tobytes()); w.close(); print(fn.__name__, flush=True)
WAHL = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
with ThreadPoolExecutor(8) as p: list(p.map(schreib, [f_ for f_ in [nord, ost, sued, west, nordost, suedost, suedwest, nordwest, leer, kosmos, innen, wind, welle, schritt, m0, m1, m2, m3, m4, m5, m6, m7] if not WAHL or f_.__name__ in WAHL]))
