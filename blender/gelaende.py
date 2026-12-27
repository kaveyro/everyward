# Vier Gelaende desselben Ortes (Nord, Ost, Sued, West), nahtlos gekachelt.
# Aufruf: bash blender/gelaende.sh (rechnet die vier Wahrheiten gleichzeitig)
import numpy as np, os, json, time, sys
TEIL = sys.argv[sys.argv.index('--') + 1]          # nord, ost, sued, west oder fertig
N = 2048          # Pixel = Meter
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "data")
Y, X = np.meshgrid(np.arange(N, dtype=np.float32), np.arange(N, dtype=np.float32), indexing="ij")

def perlin(per, seed, x=X, y=Y):
    rng = np.random.default_rng(seed)
    a = rng.random((per, per)) * 2 * np.pi
    gx, gy = np.cos(a).astype(np.float32), np.sin(a).astype(np.float32)
    u, v = x * per / N, y * per / N
    iu, iv = np.floor(u).astype(int), np.floor(v).astype(int)
    fu, fv = u - iu, v - iv
    su, sv = fu**3 * (fu * (fu * 6 - 15) + 10), fv**3 * (fv * (fv * 6 - 15) + 10)
    def g(di, dj):
        ii, jj = (iu + di) % per, (iv + dj) % per
        return gx[jj, ii] * (fu - di) + gy[jj, ii] * (fv - dj)
    return ((g(0,0)*(1-su) + g(1,0)*su)*(1-sv) + (g(0,1)*(1-su) + g(1,1)*su)*sv) * 1.5

def fbm(per, octv, seed, gain=.5, x=X, y=Y):
    s, a, t = 0, 1., 0
    for o in range(octv):
        s = s + a * perlin(per * 2**o, seed + o * 17, x, y); t += a; a *= gain
    return s / t

def ridged(per, octv, seed, gain=.5, x=X, y=Y):
    s, a, t, w = 0, 1., 0, 1.
    for o in range(octv):
        n = np.clip(1 - np.abs(perlin(per * 2**o, seed + o * 31, x, y)), 0, 1)**2.4
        s = s + a * n * w; w = np.clip(n * 1.6, 0, 1); t += a; a *= gain
    return s / t

def worley(per, seed, x=X, y=Y):
    rng = np.random.default_rng(seed)
    px, py = rng.random((per, per)).astype(np.float32), rng.random((per, per)).astype(np.float32)
    u, v = x * per / N, y * per / N
    iu, iv = np.floor(u).astype(int), np.floor(v).astype(int)
    f1 = np.full(x.shape, 9, np.float32); f2 = f1.copy()
    for dj in (-1, 0, 1):
        for di in (-1, 0, 1):
            ii, jj = iu + di, iv + dj
            d = np.hypot(ii + px[jj % per, ii % per] - u, jj + py[jj % per, ii % per] - v)
            m = d < f1
            f2 = np.where(m, f1, np.minimum(f2, d)); f1 = np.where(m, d, f1)
    return f1, f2

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def blur(h, r):
    f = np.fft.fftfreq(N); k = np.exp(-2 * (np.pi * r)**2 * (f[:, None]**2 + f[None, :]**2))
    return np.fft.ifft2(np.fft.fft2(h) * k).real.astype(np.float32)

def erode(h, drops, steps, seed, cap=4., ero=.3, dep=.25, evap=.015):
    """Regentropfen, alle zugleich gerechnet. Liefert Hoehe und Flusskarte."""
    rng = np.random.default_rng(seed); h = h.copy().astype(np.float32).ravel()
    flow = np.zeros(N * N, np.float32)
    for rnd in range(6):
        n = drops // 6
        x, y = rng.random(n) * N, rng.random(n) * N
        dx = np.zeros(n); dy = np.zeros(n); w = np.ones(n); sed = np.zeros(n); v = np.ones(n)
        for s in range(steps):
            ix, iy = x.astype(int) % N, y.astype(int) % N; fx, fy = x - np.floor(x), y - np.floor(y)
            i00 = iy*N + ix; i10 = iy*N + (ix+1) % N; i01 = ((iy+1) % N)*N + ix; i11 = ((iy+1) % N)*N + (ix+1) % N
            a, b, c, d = h[i00], h[i10], h[i01], h[i11]
            gx = (b-a)*(1-fy) + (d-c)*fy; gy = (c-a)*(1-fx) + (d-b)*fx
            h0 = a*(1-fx)*(1-fy) + b*fx*(1-fy) + c*(1-fx)*fy + d*fx*fy
            dx = dx*.12 - gx*.88; dy = dy*.12 - gy*.88
            l = np.hypot(dx, dy) + 1e-6; dx /= l; dy /= l
            x += dx; y += dy
            jx, jy = np.floor(x).astype(int), np.floor(y).astype(int); ex, ey = x - jx, y - jy
            jx %= N; jy %= N
            h1 = (h[jy*N+jx]*(1-ex)*(1-ey) + h[jy*N+(jx+1) % N]*ex*(1-ey)
                  + h[((jy+1) % N)*N+jx]*(1-ex)*ey + h[((jy+1) % N)*N+(jx+1) % N]*ex*ey)
            dh = h1 - h0
            c_ = np.maximum(-dh, .01) * v * w * cap
            give = np.where(dh > 0, np.minimum(dh, sed), np.where(sed > c_, (sed - c_) * dep, 0))
            take = np.where((dh <= 0) & (sed <= c_), np.minimum((c_ - sed) * ero, -dh), 0) * .5
            q = give - take; sed -= q
            for i, k in ((i00, (1-fx)*(1-fy)), (i10, fx*(1-fy)), (i01, (1-fx)*fy), (i11, fx*fy)):
                np.add.at(h, i, (q * k).astype(np.float32))
            np.add.at(flow, i00, w.astype(np.float32))
            v = np.sqrt(np.clip(v*v - dh * .6, .02, 9)); w *= 1 - evap
    return h.reshape(N, N), flow.reshape(N, N)

TMP = lambda n: os.path.join(ROOT, 'blender', 'tmp_' + n + '.npz')
t0 = time.time()
wx = fbm(5, 4, 900) * 90; wz = fbm(5, 4, 950) * 90
x1, y1 = X + wx, Y + wz
B = fbm(3, 5, 11, x=x1, y=y1)                     # gemeinsame Grundform: Taeler liegen ueberall gleich
land = ss(-.22, .22, B)

# --- NORD: scharfe Gipfel, gefrorene Fjorde
if TEIL == 'nord':
    r = ridged(6, 7, 21, .5, x1, y1)
    nord = -9 + land * 26 + 190 * land * ss(.18, .95, r) ** 1.35 + 5 * fbm(24, 4, 77)
    nord, f = erode(nord, 420000, 70, 1); fn = np.clip(np.log1p(blur(f, .8)) / 4.2, 0, 1)
    np.savez(TMP('nord'), h=nord, m=fn); sys.exit()

# --- OST: weiche Huegel mit Terrassen und Seen
if TEIL == 'ost':
    o = -7 + 52 * land + 26 * fbm(8, 5, 210, x=x1, y=y1) * (0.4 + land)
    o, f = erode(o, 200000, 50, 2, cap=2.2); fe = np.clip(np.log1p(blur(f, 1.2)) / 4, 0, 1)
    st = 7.; q = o / st; fr = q - np.floor(q)
    ter = (np.floor(q) + ss(.62, .98, fr)) * st
    ost = np.where(o > 3, o + (ter - o) * .8 * ss(3, 14, o) * ss(-.1, .25, fbm(6, 3, 222)), o)
    np.savez(TMP('ost'), h=ost, m=fe); sys.exit()

# --- SUED: Lavaschollen, Tafelberge, Vulkane
if TEIL == 'sued':
    f1, f2 = worley(26, 5, X + wx * .35 + fbm(40, 3, 33) * 9, Y + wz * .35 + fbm(40, 3, 34) * 9); crack = f2 - f1
    g1, g2 = worley(90, 6, X + fbm(60, 2, 35) * 5, Y + fbm(60, 2, 36) * 5); small = g2 - g1
    mesa = ss(.02, .30, B + .35 * fbm(9, 4, 310))
    s = 3.4 + 1.6 * fbm(30, 4, 320) - 15 * (1 - ss(.03, .21, crack)) * (1 - mesa) - 1.0 * (1 - ss(0, .12, small))
    s += mesa * (34 + 26 * ss(.3, .6, ridged(7, 5, 330, x=x1, y=y1))) + ss(.35, .9, land) * 14 * fbm(20, 5, 340)
    heat = (1 - ss(.06, .27, crack)) * (1 - mesa) + .55 * (1 - ss(0, .16, small)) * (1 - mesa * .8)
    for cx, cy, R, H in ((540, 480, 260, 170), (1560, 1320, 210, 130), (1420, 380, 150, 95), (420, 1540, 180, 118)):
        dx = (X - cx + N/2) % N - N/2; dy = (Y - cy + N/2) % N - N/2
        d = np.hypot(dx, dy) * (1 + .12 * fbm(12, 3, 350)); an = np.arctan2(dy, dx)
        cone = H * np.clip(1 - d / R, 0, 1) ** 1.7 * 1.25
        cone = np.minimum(cone, H * .78 - 22 * (1 - ss(R*.05, R*.16, d)))
        s = np.maximum(s, cone + s * .25)
        gul = np.abs(np.sin(an * 3.5 + d * .012 + 2.2 * fbm(9, 3, 351)))
        heat = np.maximum(heat, (1 - ss(R*.06, R*.13, d)) + (1 - ss(.02, .12, gul)) * ss(R*.95, R*.3, d) * .9)
    sued, f = erode(s, 200000, 45, 3, cap=3)
    heat = np.clip(blur(heat, .7), 0, 1)
    np.savez(TMP('sued'), h=sued, m=heat); sys.exit()

# --- WEST: Meeresboden, runde Riffkuppen, Rinnen, Rippel
if TEIL == 'west':
    b1 = np.abs(fbm(9, 5, 410, x=x1, y=y1)); dome = np.sqrt(np.clip(b1 * 2.6, 0, 1))
    w1, w2 = worley(34, 8, X + wx * .5, Y + wz * .5)
    w = -8 + 30 * land + 44 * dome * (0.25 + land) + 15 * ss(.75, .1, w1) * ss(.0, .35, B) + .5 * np.sin((X + 14 * fbm(20, 2, 7)) * 2 * np.pi * 220 / N) * ss(14, 2, dome * 20)
    west, f = erode(w, 90000, 40, 4, cap=1.5)
    vein = np.clip((1 - ss(.0, .09, np.abs(fbm(16, 4, 420, x=x1, y=y1)))) + (1 - ss(0, .08, w2 - w1)) * .8, 0, 1)
    np.savez(TMP('west'), h=west, m=vein); sys.exit()

# --- NORDOST: Sinterterrassen mit Schmelzwasserbecken
if TEIL == 'nordost':
    r = ridged(5, 6, 521, .5, x1, y1)
    o = -6 + 44 * land + 66 * land * ss(.25, .9, r) ** 1.4 + 9 * fbm(10, 5, 522)
    o, f = erode(o, 150000, 45, 5, cap=2)
    st = 5.5; q = (blur(o, 2.5) + 2.2 * fbm(30, 3, 523)) / st; fr = q - np.floor(q); zone = ss(-.2, .05, fbm(5, 3, 524)) * ss(1.5, 5, o)
    ter = st * (np.floor(q) + ss(0, .30, fr)) + .55 * np.exp(-((fr - .33) / .05)**2)      # Rand des Beckens steht etwas hoch
    no = o + (ter - o) * zone * .94; pool = ss(.40, .52, fr) * ss(1.0, .93, fr) * zone
    np.savez(TMP('nordost'), h=no, m=pool); sys.exit()

# --- SUEDOST: Weizenhuegel und rote Sandsteintuerme
if TEIL == 'suedost':
    o = -5 + 32 * land + 17 * fbm(7, 5, 531, x=x1, y=y1) * (.4 + land)
    f1, f2 = worley(14, 9, X + wx * .4 + 12 * fbm(40, 3, 532), Y + wz * .4 + 12 * fbm(40, 3, 533)); sel = ss(.02, .16, fbm(6, 3, 534)) * ss(0, .25, B)
    hb = 46 + 40 * fbm(5, 3, 535); o = o + sel * (hb * ss(.40, .30, f1) * .8 + hb * .2 * ss(.31, .22, f1) + 13 * ss(.70, .36, f1))
    so, f = erode(o, 150000, 45, 6, cap=2.2); feld = ss(-.05, .2, fbm(12, 4, 536))
    np.savez(TMP('suedost'), h=so, m=feld); sys.exit()

# --- SUEDWEST: Kissenlava, Graeben, Schlotkegel
if TEIL == 'suedwest':
    f1, f2 = worley(80, 12, X + wx * .2 + 4 * fbm(60, 2, 541), Y + wz * .2 + 4 * fbm(60, 2, 542)); kis = np.sqrt(np.clip(1 - (f1 * 1.45)**2, 0, 1)) * 2.4
    g1, g2 = worley(18, 13, X + wx * .4, Y + wz * .4); kegel = np.clip(1 - g1 * 2.5, 0, 1); gr = np.abs(fbm(5, 5, 543, x=x1, y=y1)); graben = 1 - ss(.012, .085, gr)
    o = 2 + 28 * land + 20 * np.abs(fbm(8, 5, 544, x=x1, y=y1)) + 24 * kegel**1.6 - 5 * ss(.80, .93, kegel)
    o = o * (1 - .0 * graben) - graben * (9 + o * .92); sw = np.maximum(o, -9) + kis * (1 - graben)
    glut = np.clip(ss(.13, .03, gr) * .75 + (1 - ss(0, .10, f2 - f1)) * .5 * ss(.1, .3, fbm(9, 4, 545) + .15) + ss(.80, .92, kegel), 0, 1)
    np.savez(TMP('suedwest'), h=blur(sw, .7), m=glut); sys.exit()

# --- NORDWEST: Spiegelebene mit gefrorenen Riesenwellen
if TEIL == 'nordwest':
    def woge(kx, ky, seed, steil):
        fr = ((kx * X + ky * Y) / N + .42 * fbm(4, 4, seed)) % 1.; return fr**2.7 * ss(1., 1 - steil, fr)
    a = ss(-.12, .16, B) * ss(-.12, .22, fbm(5, 4, 551)); b = ss(-.02, .2, fbm(7, 4, 552))
    o = -1.1 + 58 * a * woge(5, 3, 553, .045) + 17 * b * woge(-4, 9, 554, .06) + 2.2 * a * fbm(30, 4, 555) + 5 * ss(.05, .3, B) * a
    f1, f2 = worley(20, 14, X + wx * .3, Y + wz * .3); riss = 1 - ss(0, .045, f2 - f1)
    np.savez(TMP('nordwest'), h=blur(o, .8), m=np.clip(riss + ss(20, 50, o) * .35, 0, 1)); sys.exit()

# --- Plaetze der Bauwerke: k = 0..3 nur Himmelsrichtungen, 4..7 nur Mischwelten, 8 alle
PL = [(1024, 700, 0), (1350, 1010, 1), (1040, 1370, 2), (690, 1040, 3), (180, 200, 8), (260, 1130, 8), (1790, 1830, 8), (1840, 760, 8), (960, 60, 8),
      (1264, 784, 4), (1264, 1264, 5), (784, 1264, 6), (784, 784, 7), (1194, 404, 4), (1624, 254, 0), (6, 444, 4), (166, 844, 0), (2014, 1264, 4), (1624, 1444, 0)]
T = [np.load(TMP(n)) for n in ('nord', 'ost', 'sued', 'west', 'nordost', 'suedost', 'suedwest', 'nordwest')]
hs = [t['h'] for t in T]; ms = [t['m'].astype(np.float32) for t in T]; plaetze = []
for px, py, k in PL:
    d = np.hypot((X - px + N/2) % N - N/2, (Y - py + N/2) % N - N/2)
    m = ss(135, 62, d); z = 9.
    gilt = [k == 8 or (k < 4) == (i < 4) for i in range(8)]; hs = [h + (z - h) * m if g else h for h, g in zip(hs, gilt)]
    for i in (2, 4, 6, 7):
        if gilt[i]: ms[i] = ms[i] * (1 - ss(70, 48, d))
    plaetze.append([px - N//2, py - N//2, z, 2 if k == 8 else int(k > 3)])
# Geburtsort in der Mitte: sanft
d = np.hypot(X - N/2, Y - N/2); m = ss(110, 25, d)
hs = [h + (6. - h) * m * .92 for h in hs]

H = np.stack(hs, -1).astype(np.float32)
H = np.roll(H, (N//2, N//2), (0, 1))              # Pixel 0 = Weltursprung
M = np.stack(ms, -1); M = np.roll(M, (N//2, N//2), (0, 1))
for k, n_ in ((0, ""), (4, "2")):
    H[..., k:k+4].copy().tofile(os.path.join(OUT, f"hoehe{n_}.bin"))
    (np.clip(M[..., k:k+4], 0, 1) * 255).astype(np.uint8).tofile(os.path.join(OUT, f"maske{n_}.bin"))
json.dump(plaetze, open(os.path.join(OUT, "plaetze.json"), "w"))
assert np.isfinite(H).all() and np.isfinite(M).all()
print("Hoehen:", [(round(float(h.min())), round(float(h.mean())), round(float(h.max())), f"{(h<0).mean():.0%} Wasser") for h in hs], f"{time.time()-t0:.0f}s")

# Vorschau
import bpy
pre = []
for i, h in enumerate(hs):
    gy, gx = np.gradient(h); l = np.clip(.55 - gx * .35 - gy * .35, 0, 1)
    c = np.array([[.8, .9, 1], [.6, .85, .5], [.75, .5, .4], [.55, .6, .85], [.85, .95, .9], [.95, .75, .35], [.6, .35, .45], [.5, .55, .9]][i]) * l[..., None]
    c = np.where((h < 0)[..., None], np.array([.1, .25, .5]) if i not in (2, 6) else np.array([1, .3, .05]), c); pre.append(c[::2, ::2])
im = np.vstack([np.hstack(pre[4:6]), np.hstack(pre[6:])])
a = np.ones((N, N, 4), np.float32); a[..., :3] = im[::-1]
img = bpy.data.images.new("v", N, N); img.pixels.foreach_set(a.ravel()); img.filepath_raw = os.path.join(ROOT, "shots", "gelaende.png"); img.file_format = "PNG"; img.save()
