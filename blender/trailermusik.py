# Musik zum Trailer: python blender/trailermusik.py -> shots/trailer.wav. 120 Schlaege je Minute, ein Takt ist zwei Sekunden, Takt 0 liegt auf der ersten Welle bei 1 s, jeder Schnitt auf einer Eins.
import subprocess, wave, numpy as np, musik as M
from concurrent.futures import ThreadPoolExecutor
from musik import setz, legs, klavier, glocke, streicher, chor, pauke, zug, A, SR, THEMA
M.T = T = 2.; M.S = S = T / 4; M.N = N = 60 * SR; V = .5; rng = np.random.default_rng(11)
AKK = "Dm B F C Dm B Gm A  Dm B F C Bj A  Gm A  Dm B F C  B C D A  D G D D D".split()
KR = [(0, .22), (3, .4), (7, .75), (7.9, .85), (8, 1.15), (13.9, 1.3), (14, .4), (15.9, .75), (16, .2), (19, .45), (19.9, .55), (20, .8), (21.9, .95), (22, 1.1), (23.9, 1.2), (24, 1.2), (26, .8), (27, .35), (29, .1)]
kraft = lambda b: np.interp(b, *zip(*KR))
def streich():
    b = M.spur()
    for j, a in enumerate(AKK):
        l = kraft(j + .3) * .085; ba, to = A[a]; an = .12 if j < 14 or j >= 20 else .5
        for m in to: legs(b, V + j - .02, streicher(m, T, an, .6, seed=j), l); legs(b, V + j - .02, streicher(m - 12, T, an, .6, .5, j + 50), l * .8)
        if l > .07: legs(b, V + j - .02, streicher(to[-1] + 12, T, an, .6, .45, j + 90), l * .5)
        legs(b, V + j - .02, streicher(ba, T * .97, .08, .4, .6, j), .17 * kraft(j + .3))
        if j < 14 or 20 <= j < 24:                     # gestossene Achtel in den tiefen Streichern: der Motor
            for e in range(8): legs(b, V + j + e / 8, streicher(ba + 12, .13, .012, .10, .74, j + e), (.24 if e % 4 == 0 else .15 if e % 2 == 0 else .11) * min(kraft(j), 1.))
    return b
def figur():
    b = M.spur()
    for j, a in enumerate(AKK[:27]):
        to = sorted(A[a][1]); to = to + [x + 12 for x in to]; schnell = 8 <= j < 14; mu = [0, 2, 1, 3, 2, 4, 3, 1] * (2 if schnell else 1); n = len(mu)
        for e, k in enumerate(mu):
            m = to[min(k + (1 if schnell and e >= 8 else 0), len(to) - 1)]; l = (.075 + .05 * min(kraft(j), 1)) * (1 if e % (n // 2) == 0 else .7) * rng.uniform(.85, 1.1) * (.75 if schnell else 1)
            setz(b, V + j + e / n, klavier(m, 1.6, .46), l, .35 + .3 * (e % 3) / 2)
            if 14 <= j < 20: setz(b, V + j + e / n, glocke(m + 12, 2.2), l * .5, .25 + .5 * (e % 4) / 3)
    return b
def melodie():
    b = M.spur()
    def thema(takt, von, bis, hoch, art, l, tempo=1., dur=False):
        for s, m, d in THEMA:
            if not von <= s < bis: continue
            if dur: m = {65: 66, 77: 78, 72: 73, 60: 61, 70: 71}.get(m, m)
            z = V + takt + (s - von) / 4 * tempo; d = d * S * tempo
            if art == "k": setz(b, z, klavier(m + hoch, d + 1.8, .5), l, .46); setz(b, z, klavier(m + hoch - 12, d + 1.4, .4), l * .4, .54)
            elif art == "g": setz(b, z, glocke(m + hoch, 3.5), l, .4)
            elif art == "s": legs(b, z - .01, streicher(m + hoch, d * .98, .07, .35, .68, s), l); legs(b, z - .01, streicher(m + hoch - 12, d * .98, .09, .35, .62, s + 9), l * .7)
            else: legs(b, z - .06, chor(m + hoch, d * .95, s), l)
    setz(b, .02, klavier(38, 5, .6), .22, .4); setz(b, .02, klavier(69, 4, .5), .16, .55)      # ein Ton auf leerem Papier
    thema(0, 0, 32, 0, "k", .17); thema(4, 16, 32, 0, "s", .15); thema(8, 0, 24, 0, "s", .24); thema(8, 0, 24, 12, "g", .06); thema(8, 0, 24, -12, "c", .15)
    thema(16, 0, 16, 0, "k", .19); thema(16, 0, 16, 12, "g", .05); thema(20, 0, 8, 0, "s", .19); thema(22, 0, 8, 0, "s", .24, 1, True); thema(22, 0, 8, 12, "g", .06, 1, True)
    thema(24, 0, 8, 0, "s", .22, 1, True); thema(24, 0, 8, 0, "c", .18, 1, True)
    for z, m, l in ((26, 78, 1), (26.5, 76, .8), (26.75, 74, .9), (27, 74, 1), (27.5, 69, .7), (28, 62, .9)): setz(b, V + z, klavier(m, 6, .42), .19 * l, .48)
    return b
def pauken():
    b = M.spur()
    for j in range(24):
        if 16 <= j < 20: setz(b, V + j, pauke(26, 3, .03), .12); continue
        mu = ((0, 1), (.375, .5), (.75, .6)) if j < 4 else ((0, 1), (.25, .3), (.375, .6), (.5, .4), (.75, .75), (.875, .4)) if j < 8 or j >= 14 else ((0, 1.1), (.1875, .4), (.375, .8), (.5, .6), (.625, .4), (.75, .9), (.875, .6), (.9375, .4))
        for e, l in mu: setz(b, V + j + e, pauke(33 if e in (0, .75) else 40, 1.5, .18), .25 * l * min(kraft(j), 1.1), .5 + .15 * np.sin(e * 9))
    for e in range(8): setz(b, V + 7.5 + e / 16, pauke(38, 1., .25), .08 + .02 * e); setz(b, V + 23.5 + e / 16, pauke(38, 1., .25), .07 + .02 * e)
    for k in range(7): setz(b, V + 14.25 + k / 4, pauke(45, .8, .5), .13, .3 + .06 * k)      # je Malstil ein Schlag
    return b
def treffer():
    b = M.spur()
    for j in range(8):
        l = .8 + .05 * j; legs(b, V + j - .32, zug(.64, 400, 7000), .13 * l); legs(b, V + j, zug(2.2, 250, 7000, False), .13 * l); setz(b, V + j, pauke(26, 3, .12), .34 * l)
        for e, m in enumerate(A[AKK[j]][1] + [x + 12 for x in A[AKK[j]][1]]): setz(b, V + j + e * .03, glocke(m + 12, 3), .05, .2 + .1 * e)
    for j, l in ((8, 1.3), (9, .8), (10, .8), (11, .9), (12, .8), (13, .8), (14, .7), (20, 1.), (21.75, .8), (24, 1.4)):
        legs(b, V + j - .5, zug(1., 300, 8000), .16 * l); setz(b, V + j, pauke(24, 4, .15), .40 * l); legs(b, V + j, zug(3.2, 150, 7000, False), .15 * l)
    for k in range(7): a = A[AKK[14 + k // 4]][1]; setz(b, V + 14.25 + k / 4, glocke(a[k % 3] + 24, 3), .10, .25 + .07 * k); legs(b, V + 14.25 + k / 4 - .06, zug(.24, 1500, 9000, False), .10)
    for z in (17.45, 19.5): legs(b, V + z - .4, zug(.8, 900, 9000), .08); setz(b, V + z, glocke(86, 4), .07, .4); setz(b, V + z + .03, glocke(81, 4), .06, .6)      # durch den Rahmen
    return b
def chorlage():
    b = M.spur()
    for j, l in [(j, .09) for j in range(6, 8)] + [(j, .15) for j in range(8, 14)] + [(j, .13) for j in range(20, 24)] + [(j, .16) for j in range(24, 27)]:
        for m in A[AKK[j]][1][:3]: legs(b, V + j - .1, chor(m, T, j), l)
    return b
lagen = {"streich": (streich, 1., .4), "figur": (figur, 1., .35), "melodie": (melodie, 1.15, .45), "pauken": (pauken, 1.1, .3), "treffer": (treffer, 1., .5), "chor": (chorlage, 1.1, .6)}
with ThreadPoolExecutor(6) as p: roh = dict(zip(lagen, p.map(lambda n: lagen[n][0](), lagen)))
for n, x in roh.items(): print("%-8s Spitze %.2f  Effektiv %.3f" % (n, np.abs(x).max(), np.sqrt((x ** 2).mean())))
x = sum(roh[n] * lagen[n][1] for n in lagen); x = x * .85 + M.hall(sum(roh[n] * lagen[n][2] for n in lagen), 3.2, 3800, 5) * .5
F = np.fft.rfft(x, axis=0); q = np.fft.rfftfreq(N, 1 / SR); F *= (q ** 2 / (q ** 2 + 30 ** 2))[:, None]; x = np.fft.irfft(F, N, axis=0); e = int(2.6 * SR); ende = int(58.6 * SR); x[ende - e:ende] *= np.linspace(1, 0, e)[:, None] ** 1.4; x[ende:] = 0
x = np.tanh(x / np.percentile(np.abs(x), 99.95) * .8) * .9; w = wave.open("shots/trailer.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32000).astype("<i2").tobytes()); w.close()
subprocess.run(["ffmpeg", "-hide_banner", "-i", "shots/trailer.wav", "-af", "ebur128=framelog=quiet", "-f", "null", "-"])
subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", "shots/trailer.wav", "-filter_complex", "showwavespic=s=1600x200,format=rgb24", "-frames:v", "1", "shots/tw.png"])
