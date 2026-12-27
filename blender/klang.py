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
        ir = r.normal(size=n) * np.exp(-q * 6.9 / sek); F = np.fft.rfft(ir, N); F *= 1 / (1 + (np.fft.rfftfreq(N, 1 / SR) / dunkel)**2); F /= np.sqrt((np.abs(F)**2).mean()); out.append(np.fft.irfft(np.fft.rfft(x[:, c]) * F, N))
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
def schreib(fn):
    x = fn(); x = np.tanh(x / np.percentile(np.abs(x), 99.8) * .62); w = wave.open(os.path.join(OUT, fn.__name__ + ".wav"), "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32000).astype("<i2").tobytes()); w.close(); print(fn.__name__, flush=True)
WAHL = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
with ThreadPoolExecutor(8) as p: list(p.map(schreib, [f_ for f_ in [nord, ost, sued, west, nordost, suedost, suedwest, nordwest, leer, kosmos, innen, wind, welle, schritt] if not WAHL or f_.__name__ in WAHL]))
