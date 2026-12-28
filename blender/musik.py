# Musik zum Rundflug, auf den Takt des Drehbuchs geschrieben: python blender/musik.py -> data/klang/rundflug.ogg (braucht numpy und ffmpeg)
# 80 Schlaege je Minute, ein Takt ist drei Sekunden, d-Moll wie alle Klangschichten der Welten. Einsaetze und Wechsel liegen auf den Wellen und Rahmen aus data/rundflug.json.
import json, os, subprocess, wave, numpy as np
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); D = json.load(open("data/rundflug.json", encoding="utf8")); T = D["takt"]; SR = 32000
AB = np.concatenate([[0], np.cumsum([a["dauer"] for a in D["buch"]])]); ENDE = AB[-1]; N = int((ENDE * T + 5) * SR); S = T / 4
WELLE = [AB[i] + r[0] for i, a in enumerate(D["buch"]) for r in a.get("rufe", [])]; RAHMEN = [float(x) for x in AB[1:-1]]
f = lambda m: 440 * 2 ** ((np.asarray(m, float) - 69) / 12); rng = np.random.default_rng(7)
def spur(): return np.zeros((N, 2), np.float32)
def setz(b, takt, s, laut=1., pan=.5):              # Klang s bei Takt (auch zwischen den Schlaegen) einsetzen
    i = int(max(takt, 0) * T * SR); s = s[:max(N - i, 0)]; b[i:i + len(s)] += (s * laut)[:, None].astype(np.float32) * np.array([np.cos(pan * np.pi / 2), np.sin(pan * np.pi / 2)], np.float32)
def klavier(m, dauer, hart=.5):                      # weich angeschlagene Saite: verstimmte Obertoene, hohe klingen schneller aus
    q = np.arange(int(dauer * SR)) / SR; g = f(m); s = np.zeros(q.size)
    for k in range(1, 12):
        fr = g * k * np.sqrt(1 + .0004 * k * k)
        if fr > SR * .45: break
        s += sum(np.sin(2 * np.pi * fr * (1 + v) * q + k) for v in (-.0004, .0005)) * .5 * (hart ** (k - 1)) / k ** .4 * np.exp(-q * (.55 + .28 * k) * (g / 260) ** .45)
    return s * (1 - np.exp(-q * 260)) * np.clip((dauer - q) / .25, 0, 1)
def glocke(m, dauer=4.):
    q = np.arange(int(dauer * SR)) / SR; g = f(m); return sum(a * np.sin(2 * np.pi * g * k * q) * np.exp(-q * d) for k, a, d in ((1, 1, 1.3), (2.005, .35, 1.9), (3.01, .16, 3), (5.43, .10, 5)) if g * k < SR * .45) * (1 - np.exp(-q * 500))
def streicher(m, dauer, an=.9, aus=1.4, hell=.62, seed=0):      # sechs Stimmen, leicht verstimmt, mit Vibrato
    r = np.random.default_rng(seed + int(m) * 7); n = int((dauer + aus) * SR); q = np.arange(n) / SR; h = np.clip(q / an, 0, 1) ** 1.6 * np.clip((dauer + aus - q) / aus, 0, 1) ** 1.5; o = np.zeros((n, 2), np.float32)
    for v in range(6):
        ph = 2 * np.pi * np.cumsum(f(m) * 2 ** (r.normal(0, 6) / 1200) * (1 + .0022 * np.sin(2 * np.pi * r.uniform(4.6, 5.6) * q + r.uniform(0, 6)) * np.clip(q - .3, 0, 1))) / SR + r.uniform(0, 6); s = sum(hell ** (k - 1) / k ** .6 * np.sin(k * ph) for k in range(1, 11) if f(m) * k < SR * .42); p = r.uniform(.12, .88); o += (s * h)[:, None] * np.array([np.cos(p * np.pi / 2), np.sin(p * np.pi / 2)]) / 6
    return o
def legs(b, takt, s, laut): i = int(max(takt, 0) * T * SR); s = s[:max(N - i, 0)]; b[i:i + len(s)] += (s * laut).astype(np.float32)
def chor(m, dauer, seed=0):                          # Vokal a aus drei Formanten
    r = np.random.default_rng(seed + int(m)); n = int((dauer + 2) * SR); q = np.arange(n) / SR; h = np.clip(q / 1.4, 0, 1) ** 1.5 * np.clip((dauer + 2 - q) / 2, 0, 1) ** 1.5; o = np.zeros((n, 2), np.float32)
    for v in range(5):
        g = f(m) * 2 ** (r.normal(0, 9) / 1200); ph = 2 * np.pi * np.cumsum(g * (1 + .004 * np.sin(2 * np.pi * r.uniform(4.8, 5.8) * q + r.uniform(0, 6)))) / SR; s = sum(sum(a * np.exp(-((g * k - c) / w) ** 2) for c, w, a in ((700, 160, 1), (1150, 190, .55), (2600, 300, .16), (g, 60, .5))) * np.sin(k * ph + k) for k in range(1, 22) if g * k < 4000); p = r.uniform(.1, .9); o += (s * h)[:, None] * np.array([1 - p, p]) / 5
    return o
def pauke(m=33, dauer=2.4, hell=.12):
    q = np.arange(int(dauer * SR)) / SR; g = f(m); r = rng.normal(size=q.size); r = np.convolve(r, np.ones(24) / 24, "same"); return np.sin(2 * np.pi * (g * q + 5 * (1 - np.exp(-q * 26)) / 5)) * np.exp(-q * 2.6) + hell * 6 * r * np.exp(-q * 20)
def zug(dauer, lo, hi, auf=True):                    # Rauschen, das aufzieht oder verweht
    n = int(dauer * SR); r = rng.normal(size=(n, 2)); F = np.fft.rfft(r, axis=0); q = np.fft.rfftfreq(n, 1 / SR); F *= np.exp(-((np.log(np.maximum(q, 1)) - np.log((lo * hi) ** .5)) / (np.log(hi / lo) / 2)) ** 2)[:, None]; x = np.fft.irfft(F, n, axis=0); x /= np.abs(x).max(); h = np.linspace(0, 1, n); return x * ((h ** 2.6 if auf else (1 - h) ** 2.2)[:, None])

# ------------------------------------------------------------------ Harmonie: je Takt ein Akkord (Bass, Toene)
A = {"Dm": (38, [62, 65, 69]), "B": (34, [62, 65, 70]), "F": (41, [60, 65, 69]), "C": (36, [60, 64, 67]), "Gm": (31, [62, 67, 70]), "Am": (33, [60, 64, 69]), "Bj": (34, [62, 65, 69, 74]), "Fj": (41, [64, 69, 72]), "Gm9": (31, [62, 65, 69, 70]), "D5": (26, [62, 69]), "Es": (27, [63, 67, 70]), "D": (38, [62, 66, 69]), "G": (31, [62, 67, 71]), "A": (33, [61, 64, 69]), "Cs": (36, [60, 65, 67])}
PLAN = {0: "- - Dm Dm B F C Dm B C F C Dm B F C B".split(), 1: "Fj C Dm".split(), 2: "Dm Dm B Gm Dm Es D5 D5 Es D5 B Gm A".split(), 3: "Gm C F C".split(), 4: "Bj Bj Gm9 Gm9 Bj Gm9 F C Dm B F C C".split(), 5: "F B C".split(), 6: "F C B F C Dm B F C Gm B C".split(), 7: "Dm B Cs".split(), 8: "Dm B F C Gm Dm B D G D G A A".split(), 9: "D G D Bj F C D D".split()}
AKK = [x for i in range(len(D["buch"])) for x in PLAN[i]]; assert len(AKK) == ENDE, (len(AKK), ENDE)
THEMA = [(0, 69, 2), (2, 74, 1), (3, 76, 1), (4, 77, 3), (7, 76, 1), (8, 72, 2), (10, 69, 2), (12, 67, 3), (15, 69, 1), (16, 70, 2), (18, 74, 1), (19, 79, 1), (20, 77, 2), (22, 76, 1), (23, 74, 1), (24, 74, 3), (27, 72, 1), (28, 76, 4)]
def kraft(b): return np.interp(b, *zip(*STAERKE))
STAERKE = [(0, 0), (2, .15), (3, .45), (6, .6), (9.8, .7), (10.6, 1), (15, .8), (17, .35), (20, .3), (20.5, .75), (25, 1), (25.6, .35), (30, .45), (33, .25), (37, .3), (40, .6), (42.6, .85), (47, .75), (50, .3), (53, .5), (57.8, .7), (58.6, 1), (63, .8), (65, .3), (68, .8), (71, 1), (75, 1.1), (75.6, .5), (79, .9), (81, .35), (85, .5), (89, .0)]

def lage_streicher():
    b = spur(); j = 0
    while j < ENDE:
        k = j
        while k + 1 < ENDE and AKK[k + 1] == AKK[j] and k - j < 3: k += 1
        if AKK[j] != "-":
            ba, to = A[AKK[j]]; d = (k - j + 1) * T; l = kraft(j + .5) * .085
            for m in to: legs(b, j - .08, streicher(m, d, seed=j), l); legs(b, j - .08, streicher(m - 12, d, hell=.5, seed=j + 50), l * .8)
            if kraft(j + .5) > .7: legs(b, j - .05, streicher(to[-1] + 12, d, hell=.42, seed=j + 90), l * .5)
        j = k + 1
    return b
def lage_bass():
    b = spur()
    for j, a in enumerate(AKK):
        if a != "-" and kraft(j + .5) > .28: legs(b, j - .03, streicher(A[a][0], T * .97, .25, .7, .55, j), .16 * kraft(j + .5)); setz(b, j, klavier(A[a][0], 3.2, .35), .10 * kraft(j + .5))
    return b
def lage_figur():                                    # Achtel, die die Akkorde aufloesen: die Bewegung der Kamera
    b = spur()
    for j, a in enumerate(AKK):
        i = int(np.searchsorted(AB, j, "right") - 1); saal = D["buch"][i]["raum"] == "saal"
        if a == "-" or i == 2 or i == 9 and j > 86: continue
        to = sorted(A[a][1]); to = to + [x + 12 for x in to]; mu = [0, 2, 1, 3, 2, 4, 3, 1] if not saal else [0, None, 2, None, 4, None, 3, None]
        if i == 4: mu = [0, 2, 3, 5, 4, 3, 2, 1]
        for e, n in enumerate(mu):
            if n is None: continue
            m = to[min(n, len(to) - 1)]; l = (.05 + .07 * min(kraft(j), 1)) * (1 if e % 4 == 0 else .7) * rng.uniform(.8, 1.1)
            if saal or i in (4, 6): setz(b, j + e / 8 + rng.normal(0, .0012), glocke(m + 12, 3), l * .55, .25 + .5 * (e % 4) / 3)
            if i != 4: setz(b, j + e / 8 + rng.normal(0, .0015), klavier(m, 2.2, .42), l, .35 + .3 * (e % 3) / 2)
    return b
def melodie(b, takt, von=0, bis=32, hoch=0, art="klavier", laut=.2, dur=False):
    for s, m, d in THEMA:
        if not von <= s < bis: continue
        if dur: m = {65: 66, 77: 78, 72: 73, 60: 61, 70: 71}.get(m, m)
        z = takt + (s - von) / 4 + rng.normal(0, .001)
        if art == "klavier": setz(b, z, klavier(m + hoch, d * S + 2.2, .5), laut, .46); setz(b, z, klavier(m + hoch - 12, d * S + 1.6, .4), laut * .4, .54)
        elif art == "glocke": setz(b, z, glocke(m + hoch, 4.5), laut, .4)
        elif art == "streicher": legs(b, z - .02, streicher(m + hoch, d * S * .98, .16, .5, .66, s), laut); legs(b, z - .02, streicher(m + hoch - 12, d * S * .98, .2, .5, .6, s + 9), laut * .7)
        else: legs(b, z - .04, chor(m + hoch, d * S * .95, s), laut)
def lage_melodie():
    b = spur()
    for z, m in ((.25, 69), (.75, 74), (1.25, 76), (1.5, 77), (2.0, 76)): setz(b, z, klavier(m, 6, .45), .16, .5)      # die ersten Schritte
    melodie(b, 4, 4, 28, 0, "klavier", .17); melodie(b, 11, 0, 24, 0, "streicher", .17); melodie(b, 11, 0, 24, 12, "glocke", .05)
    melodie(b, 17, 8, 16, 12, "glocke", .10); melodie(b, 21, 16, 24, -12, "streicher", .16); melodie(b, 22, 20, 28, -12, "streicher", .15)
    for z, m in ((26.5, 50), (28.2, 51), (30, 50), (31, 53)): setz(b, z, klavier(m, 6, .6), .17, .4)
    melodie(b, 33, 8, 16, 12, "glocke", .10); melodie(b, 38, 0, 16, 0, "chor", .13); melodie(b, 45, 0, 16, 0, "klavier", .17); melodie(b, 45, 0, 16, 12, "glocke", .06)
    melodie(b, 50, 16, 24, 12, "glocke", .09); melodie(b, 54, 8, 24, 0, "klavier", .15); melodie(b, 58, 0, 28, 0, "streicher", .2); melodie(b, 58, 0, 28, 12, "streicher", .06)
    melodie(b, 65, 20, 32, 12, "glocke", .10); melodie(b, 68, 0, 28, 0, "streicher", .22); melodie(b, 68, 0, 28, -12, "chor", .16); melodie(b, 68, 0, 28, 12, "glocke", .06)
    melodie(b, 75, 0, 16, 0, "chor", .17, True); melodie(b, 78, 16, 28, 12, "glocke", .07, True)
    for z, m, l in ((81.5, 69, 1), (82, 74, 1), (82.25, 76, .9), (82.5, 78, 1), (83.25, 76, .8), (83.5, 74, 1), (84, 77, 1), (84.75, 76, .8), (85, 72, 1), (85.5, 69, .9), (86, 67, .9), (86.75, 69, .8), (87, 74, 1), (87.5, 69, .6), (88, 62, .8)): setz(b, z, klavier(m, 6, .42), .19 * l, .48)
    return b
def lage_pauken():
    b = spur()
    for j in range(11, 16): setz(b, j, pauke(38), .16); setz(b, j + .75, pauke(33, 1.6), .07)
    for j in range(20, 25):                          # die Glut: Achtel mit Betonungen
        for e, l in enumerate((1, .25, .35, .8, .25, .55, .75, .35)): setz(b, j + e / 8, pauke(33 if e in (0, 3, 6) else 40, 1.3, .2), .20 * l * kraft(j + .3), .5 + .2 * ((e % 3) - 1))
    for j in (25.4, 27, 28.5, 30, 31.5): setz(b, j, pauke(26, 4, .05), .30)
    for j in range(43, 47): setz(b, j, pauke(38, 2, .06), .12)
    for j in range(58, 64): setz(b, j, pauke(38), .17); setz(b, j + .5, pauke(33, 1.6), .07); setz(b, j + .75, pauke(40, 1.2), .06)
    for j in range(68, 75):
        for e, l in ((0, 1), (.375, .5), (.5, .35), (.75, .6)): setz(b, j + e, pauke(33 if e == 0 else 38, 2), .24 * l)
    for j in np.arange(75.2, 81, 1): setz(b, j, pauke(26, 3, .03), .20); setz(b, j + .12, pauke(26, 2, .02), .11)      # das Herz der Welt schlaegt
    return b
def lage_wellen():
    b = spur()
    for k, w in enumerate(WELLE):
        g = .10 if 69 < w < 74 else .17; legs(b, w - .85, zug(.85 * T, 300, 6000), g); legs(b, w, zug(4.5, 200, 7000, False), g * .8); setz(b, w, pauke(26, 4, .1), .34 if g > .1 else .15)
        a = A[AKK[min(int(w + .2), ENDE - 1)]][1]
        for e, m in enumerate(a + [x + 12 for x in a]): setz(b, w + e * .045, glocke(m + 12, 5), .055, .2 + .1 * e)
    for r in RAHMEN:                                 # durch den Rahmen: ein Atemzug und ein Glasklang
        legs(b, r - .5, zug(.5 * T, 900, 9000), .05); a = A[AKK[min(int(r), ENDE - 1)]][1]; setz(b, r, glocke(a[-1] + 24, 5), .05, .4); setz(b, r + .04, glocke(a[0] + 24, 5), .045, .6)
    return b
def lage_chor():
    b = spur()
    for von, bis, l in ((11, 16, .07), (37, 42, .10), (59, 64, .08), (68, 75, .10), (75, 81, .16), (87, 88, .10)):
        for j in range(von, bis): a = A[AKK[j]][1]; [legs(b, j - .06, chor(m, T, j), l) for m in a[:3]]
    return b
def hall(x, sek, dunkel, seed):
    r = np.random.default_rng(seed); n = int(sek * SR); q = np.arange(n) / SR; M = 1 << int(np.ceil(np.log2(N + n))); o = []
    for c in range(2): ir = r.normal(size=n) * np.exp(-q * 6.9 / sek) * np.clip(q / .02, 0, 1); F = np.fft.rfft(ir, M) / (1 + (np.fft.rfftfreq(M, 1 / SR) / dunkel) ** 2); F /= np.sqrt((np.abs(F) ** 2).mean()); o.append(np.fft.irfft(np.fft.rfft(x[:, c], M) * F, M)[:N])
    return np.stack(o, -1)
if __name__ == "__main__":
    lagen = {"streicher": (lage_streicher, 1., .55), "bass": (lage_bass, 1., .2), "figur": (lage_figur, 1., .45), "melodie": (lage_melodie, 1.15, .5), "pauken": (lage_pauken, 1., .35), "wellen": (lage_wellen, 1., .6), "chor": (lage_chor, 1.1, .7)}
    with ThreadPoolExecutor(7) as p: roh = dict(zip(lagen, p.map(lambda n: lagen[n][0](), lagen)))
    for n, x in roh.items(): print("%-10s Spitze %.2f  Effektiv %.3f" % (n, np.abs(x).max(), np.sqrt((x ** 2).mean())))
    x = sum(roh[n] * lagen[n][1] for n in lagen); x = x * .82 + hall(sum(roh[n] * lagen[n][2] for n in lagen), 4.2, 3400, 3) * .62
    F = np.fft.rfft(x, axis=0); q = np.fft.rfftfreq(N, 1 / SR); F *= (q ** 2 / (q ** 2 + 28 ** 2))[:, None]; x = np.fft.irfft(F, N, axis=0); x[:int(.02 * SR)] *= np.linspace(0, 1, int(.02 * SR))[:, None]; x[-int(4 * SR):] *= np.linspace(1, 0, int(4 * SR))[:, None] ** 1.5
    x = np.tanh(x / np.percentile(np.abs(x), 99.9) * .85) * .92; os.makedirs("shots", exist_ok=True); w = wave.open("shots/rundflug.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32000).astype("<i2").tobytes()); w.close()
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", "shots/rundflug.wav", "-c:a", "libvorbis", "-q:a", "4", "data/klang/rundflug.ogg"], check=True); print("data/klang/rundflug.ogg %.1f MB, %.0f s" % (os.path.getsize("data/klang/rundflug.ogg") / 1e6, N / SR))
