# Bodenschichten (R Helligkeit, G Hoehe, BA Normale) und Blattkarten, alles nahtlos.
import sys, os, numpy as np, bpy, math
sys.argv = [sys.argv[0], "--", "nichts"]
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "gelaende.py"), encoding="utf8").read().split("TMP = ")[0].replace("N = 2048 ", "N = 1024 ")
exec(src)
def png(name, a):
    a = np.clip(a, 0, 1).astype(np.float32); im = bpy.data.images.new(name, a.shape[1], a.shape[0], alpha=True); im.colorspace_settings.name = "Non-Color"; im.alpha_mode = "CHANNEL_PACKED"
    im.pixels.foreach_set(a[::-1].ravel()); im.filepath_raw = os.path.join(OUT, name + ".png"); im.file_format = "PNG"; im.save()
n01 = lambda a: (a - a.min()) / (a.max() - a.min())
def schicht(i, h, lum, st):
    h = n01(h); gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * st; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * st; l = np.sqrt(gx**2 + gy**2 + 1)
    png(f"boden{i}", np.stack([lum, h, .5 - .5 * gx / l, .5 - .5 * gy / l], -1)); print("boden", i, flush=True)
w = fbm(4, 4, 1) * 60; w2 = fbm(4, 4, 2) * 60
a = np.sin((X * 9 + Y * 4) * 2 * np.pi / N + fbm(5, 5, 3) * 7); h = .5 * a + fbm(8, 7, 4) * 2.2 + .25 * fbm(120, 3, 5); schicht(0, h, .86 + .14 * n01(h), 26)            # Schnee
f1, f2 = worley(9, 3, X + w, Y + w2); g1, g2 = worley(23, 4, X + w, Y + w2); c = np.minimum(ss(0, .035, f2 - f1), .45 + .55 * ss(0, .03, g2 - g1)); schicht(1, c * .6 + .3 * n01(fbm(6, 6, 6)), .35 + .5 * n01(fbm(7, 7, 8)) + .5 * (1 - c), 14)   # Eis
h = fbm(16, 6, 9) + .7 * fbm(150, 2, 10) + .5 * np.abs(fbm(64, 3, 12)); schicht(2, h, .45 + .55 * n01(h), 30)                                        # Gras, Moos
s_ = Y + fbm(4, 6, 13) * 170; st = np.sin(s_ * 2 * np.pi * 9 / N) * .5 + np.sin(s_ * 2 * np.pi * 23 / N + 1) * .3; h = st * .5 + ridged(6, 7, 14) * 1.6 + .3 * fbm(60, 4, 16); schicht(3, h, .4 + .6 * n01(h), 44)   # Fels
f1, f2 = worley(11, 15, X + w * .6, Y + w2 * .6); c = ss(0, .16, f2 - f1); g1, g2 = worley(60, 17); h = c * .9 + .25 * fbm(12, 7, 18) + .12 * g1 * c; schicht(4, h, .3 + .5 * c * n01(fbm(10, 7, 19)) + .1, 34)      # Basalt
r = np.sin((Y * 26 + X * 5) * 2 * np.pi / N + fbm(5, 4, 20) * 9); h = .45 * np.abs(r)**.8 + .5 * fbm(9, 6, 22) + .1 * fbm(200, 1, 23); schicht(5, h, .55 + .45 * n01(h), 30)                                       # Sand
# Rauschen: R fbm, G Worley-Rand, B fein, A gedreht
f1, f2 = worley(12, 40); png("rauschen", np.stack([n01(fbm(6, 7, 41)), np.clip(f2 - f1, 0, 1), n01(fbm(40, 4, 42)), n01(ridged(8, 6, 43))], -1))
# Karten 2x2: Bluetenbueschel | Laub / Glutblatt | Farn
K = 512; yy, xx = np.meshgrid(np.linspace(-1, 1, K), np.linspace(-1, 1, K), indexing="ij"); at = np.zeros((1024, 1024, 4), np.float32); rng = np.random.default_rng(3)
def setz(im, m, col): m = m[..., None]; im[..., :3] = im[..., :3] * (1 - m) + col * m; im[..., 3:] = np.maximum(im[..., 3:], m)
def bluete():
    im = np.zeros((K, K, 4), np.float32); im[..., :3] = .8
    for i in range(24):
        a, d = rng.random() * 6.28, math.sqrt(rng.random()) * .66; r = rng.uniform(.2, .31); x, y = xx - d * math.cos(a), yy - d * math.sin(a); t = np.arctan2(y, x) + a * 3; q = np.hypot(x, y) / r
        rim = .72 + .28 * np.abs(np.cos(t * 2.5))**.6 - .1 * (np.abs(np.cos(t * 2.5)) > .985); m = ss(1, .94, q / rim); br = rng.uniform(.72, 1.05); lum = br * (.72 + .28 * ss(0, .8, q)) * (1 - .22 * (1 - np.abs(np.cos(t * 2.5)))**4)
        col = np.stack([lum, lum * (.86 + .14 * ss(.1, .6, q)), lum * (.86 + .14 * ss(.1, .6, q))], -1); k = ss(.2, .14, q)[..., None]; col = col * (1 - k) + np.array([1, .75, .35]) * k; setz(im, m, col)
    return im
def laub(nb, spitz):
    im = np.zeros((K, K, 4), np.float32); im[..., :3] = .6
    for i in range(nb):
        a = rng.random() * 6.28; d = rng.uniform(.05, .6); x, y = xx - d * math.cos(a), yy - d * math.sin(a); b = a + rng.normal(0, .7); u_, v_ = x * math.cos(b) + y * math.sin(b), -x * math.sin(b) + y * math.cos(b); L = rng.uniform(.26, .4)
        t = u_ / L * .5 + .5; wd = L * .42 * np.sin(np.clip(t, 0, 1) * np.pi)**spitz * (1.15 - .5 * t); m = ss(1, .92, np.abs(v_) / (wd + 1e-4)) * (t > 0) * (t < 1); l_ = rng.uniform(.6, 1.05) * (.85 + .15 * np.sign(v_)) * (1 - .3 * np.exp(-(v_ / .008)**2)); setz(im, m, np.stack([l_, l_, l_ * .9], -1))
    return im
def ahorn():
    im = np.zeros((K, K, 4), np.float32); t = np.arctan2(xx, -yy); q = np.hypot(xx, yy); rim = .25 + .68 * np.maximum.reduce([np.exp(-((t - c) / .2)**2) * h_ for c, h_ in ((0, 1), (.95, .85), (-.95, .85), (1.9, .6), (-1.9, .6))]); m = ss(1, .95, q / rim); l_ = .55 + .45 * q / rim; im[..., :3] = l_[..., None]; im[..., 3] = m; return im
at[:K, :K] = bluete(); at[:K, K:] = laub(26, .8); at[K:, :K] = ahorn(); at[K:, K:] = laub(44, 1.4); png("karten", at)
