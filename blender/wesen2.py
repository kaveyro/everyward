# Die vier Mischwelten: 4 Nordost (Das Tauen), 5 Suedost (Das Vergluehen), 6 Suedwest (Der Abgrund), 7 Nordwest (Der Traum)
# Aufruf: bash blender/wesen.sh baum2 klein2 luft2 bau2 tier2       art 6 = Rauch
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wesen import *
import bmesh
GLASR, MINT, PERLE = V(.50, .64, .70), V(.45, .85, .62), V(.86, .97, 1.)
GOLD_, ROT, OCKER, RINDE = V(1, .52, .06), V(.72, .06, .02), V(.62, .34, .13), V(.13, .07, .04)
RUSS, KRUSTE, KRIM, KNOCHEN = V(.022, .017, .024), V(.30, .12, .05), V(.85, .03, .16), V(.62, .55, .46)
INDIGO, FROST, TRAUM, HOLZ = V(.05, .06, .24), V(.42, .55, 1.), V(.55, .32, 1.), V(.17, .10, .085)
kreis = lambda a, r=1., z=0.: V(math.cos(a) * r, math.sin(a) * r, z)

def blatt(z, b, d, L, w, col, piv, birth, bogen=.4, n=4, e=0., art=.15, hoch=.45):
    """Schmales gebogenes Blatt von b in Richtung d."""
    s_ = norm(np.cross(d, UP)); vs = []; t = np.linspace(0, 1, n + 1)
    for k in t: p = b + d * L * k + UP * L * (hoch * k - bogen * k * k); q = w * math.sin(math.pi * (k * .9 + .08)); vs += [p - s_*q + UP*q*.4, p, p + s_*q + UP*q*.4]
    em = np.repeat(np.broadcast_to(e, (n + 1,)), 3); c = np.repeat(np.asarray(col).reshape(-1, 3), 3, 0) if np.ndim(col) == 2 else col
    z.add(vs, [g for k in range(n) for g in ((k*3, k*3+1, k*3+4, k*3+3), (k*3+1, k*3+2, k*3+5, k*3+4))], c, piv, birth, e=em, art=art)

# ---------------------------------------------------------------- Baeume
def glasweide(q, H=5.6, seed=41):
    R.seed(seed); z = Netz(); ends = []; geaest(z, V(0,0,-.4), norm(V(.12, -.08, 1)), H, .6, 0, 2, q, ends, 0., .3, GLASR, .16, kids=(4, 3, 3)); wurzeln(z, .6, 6, GLASR, q)
    ns, nk, size = [(11, 9, .5), (6, 5, .85), (3, 3, 1.7)][q]
    for p, d, b in ends:
        m = [26, 10, 3][q]; n = norm(np.random.normal(0, 1, (m, 3)) + V(0, 0, .5)); z.cards(p + n * V(1.25, 1.25, .7), n + UP * .4, size * 1.25, lerp(V(.72, .9, .95), V(1., .82, .9), np.random.random((m, 1))), p, b + .05 + np.random.random(m) * .1, e=.06)
        for i in range(ns):                                                     # haengende Bluetenschnuere
            o = p + kreis(u(0, 6.28), u(.3, 1.7)); L = u(2.2, 5.6) * (H / 5.6); t = np.linspace(.04, 1, nk); c = o - UP * (L * t)[:, None]; b0 = b + .12 + u(0, .12)
            z.cards(c, np.tile(V(math.cos(i), math.sin(i), .3), (nk, 1)), size * (1.15 - .5 * t), lerp(PERLE, V(1., .55, .72), (t**1.5)[:, None]), o, b0 + t * .12, e=.05 + .25 * t**3)
            if q == 0: z.tube([o, o - UP * L], .012, 3, GLASR, o, b0, cap=False, art=.12)
            if q < 2: z.crystal(o - UP * (L + .22), V(0, 0, 1), .42, .07, 5, V(.55, .95, 1), b0 + .14, both=True, e=(.9, .4), piv=o, art=.16)
    return z

def ahornbaum(q, H=5.4, seed=43):
    R.seed(seed); z = Netz(); ends = []; geaest(z, V(0,0,-.4), norm(V(-.1, .1, 1)), H, .7, 0, 2, q, ends, 0., .34, RINDE, .2, kids=(4, 3, 3)); wurzeln(z, .7, 7, RINDE, q); mid = np.mean([e[0] for e in ends], 0)
    m, size = [(120, .66), (42, 1.05), (12, 1.9)][q]
    for p, d, b in ends:
        n = norm(np.random.normal(0, 1, (m, 3))); pos = p + d * .5 + n * u(1.6, 2.3) * np.random.uniform(.5, 1.05, (m, 1)) * V(1.25, 1.25, .7); t = np.clip(ss(-2.5, 3, pos[:, 2] - mid[2]) + np.random.normal(0, .22, m), 0, 1)[:, None]
        z.cards(pos, norm(n * .6 + norm(pos - mid) * .8 + UP * .3), size * np.random.uniform(.8, 1.3, m), np.where(t < .5, lerp(ROT * .55, V(.95, .2, .02), t * 2), lerp(V(.95, .2, .02), V(1, .62, .1), t * 2 - 1)), p, b + .05 + np.random.random(m) * .2, e=.05)
    return z

def raucher(q):
    R.seed(45); z = Netz(); S = [14, 9, 5][q]
    for i, (x, y, h, r) in enumerate(((0, 0, 10.5, 1.25), (1.9, .7, 6.4, .8), (-1.3, 1.6, 7.6, .9), (.4, -1.9, 4.2, .7))[:4 - q]):
        n = [16, 9, 5][q]; t = np.linspace(0, 1, n); p = np.stack([x + .5 * np.sin(t * 5 + i), y + .5 * np.sin(t * 4 + i * 2), -.6 + h * t], -1); rr = r * (1.5 - .75 * t + .16 * np.sin(t * 31 + i) + .8 * np.exp(-t * 9)); rr[-1] *= 1.12; b0 = i * .12
        z.tube(p, rr, S, np.where((np.sin(t * 23 + i) > .35)[:, None], KRUSTE, RUSS * 1.6), V(x, y, -.6), b0, cap=False, smooth=True, e=0.)
        top = p[-1]; a = np.arange(S) / S * 6.283; z.add(np.vstack([top + np.stack([np.cos(a), np.sin(a), 0*a], -1) * rr[-1] * .94, top[None] - UP * .5]), [(k, (k + 1) % S, S) for k in range(S)], V(1, .25, .05), top, b0 + .3, e=1.6)
        for k in range([9, 5, 0][q]): zz = u(.1, .85); w = u(0, 6.28); c = p[int(zz * (n - 1))]; z.crystal(c + kreis(w, rr[int(zz * (n - 1))] * .7), kreis(w, 1, .5), u(.5, 1.2), u(.14, .26), 5, lerp(KRUSTE, RUSS, R.random()), b0 + .3 + u(0, .2), tip=.6)
        m = [15, 8, 3][q]; f = (np.arange(m) + .5) / m                          # Rauchfahne
        z.cards(top + np.stack([f**1.5 * 3.2 + np.random.normal(0, .3, m), f * 1.2 + np.random.normal(0, .3, m), .4 + f * h * 1.25], -1), np.random.normal(0, 1, (m, 3)), (1.7 + 4.2 * f) * r, lerp(V(.16, .05, .035), V(.035, .028, .045), (f**.5)[:, None]), top, b0 + .45 + f * .2, e=.9 * np.exp(-f * 7), art=6.)
    return z

def fontaene(q):
    R.seed(47); z = Netz(); n = [22, 12, 6][q]; k = [12, 8, 5][q]
    for i in range(n):
        a = i * 2.4; f = i / n; d = kreis(a); H = lerp(11, 3.5, f**.8) * u(.85, 1.1); W = lerp(1.2, 6.2, f); t = np.linspace(0, 1, k)[:, None]
        p = d * (.3 + W * t**1.3) + UP * (H * (1.9 * t - 1.15 * t**2) - .4); r = lerp(.42, .06, t[:, 0]**.7) * (1.1 - f * .4)
        z.tube(p, r, 6 - q, lerp(INDIGO * 2.2, FROST, t), V(0, 0, -.4), .05 + f * .5, e=.03 + .7 * t[:, 0]**5)
        if q < 2:
            for j in range(5 - q * 2): c = p[-1] + d * u(.1, .9) - UP * u(-.2, 1.) + np.random.normal(0, .2, 3); z.blob(c, u(.06, .2), 1, V(.7, .8, 1), p[-1], .1 + f * .5 + .2, amp=0, e=1.2)
    for i in range([10, 5, 0][q]): a = i * .63 + .2; z.crystal(kreis(a, u(.8, 1.8), -.3), kreis(a, .7, 1), u(.8, 2.), .2, 6, INDIGO * 3, .1 + u(0, .3), e=(.4, .1))
    return z

# ---------------------------------------------------------------- Mittleres
def gloeckchen(q):
    R.seed(51); z = Netz(); S = [18, 10, 6][q]
    for i in range([5, 4, 2][q]):
        a = i * 2.4 + .3; h = [3.8, 2.9, 2.3, 1.7, 1.2][i]; d = kreis(a); b = d * .3 * i; top = b + d * h * .34 + UP * h * .86; b0 = i * .08; n = [9, 6, 4][q]; t = np.linspace(0, 1, n)[:, None]
        p = b + d * h * (.42 * t**2.2) + UP * h * (1.28 * t - .36 * t**3.2) - UP * .2; z.tube(p, lerp(.085, .035, t[:, 0]) * h * .4, 6 - q, lerp(V(.10, .24, .09), V(.3, .55, .3), t), b, b0, art=.5 * t[:, 0]**2)
        o = p[-1]; g = h * .24; prof = [(.10, 0), (.55, -.22), (.86, -.75), (1.02, -1.35), (1.2, -1.72), (.9, -1.3), (.7, -.7)] if q < 2 else [(.1, 0), (.8, -.6), (1.2, -1.7)]
        lob = lambda an, k: (1 + .17 * k * np.cos(an * 6), -.22 * g * k * np.cos(an * 6) * (k > .3)); k = np.linspace(0, 1, len(prof))[:, None]
        z.lathe(np.array(prof) * g, S, np.array([lerp(V(.60, .80, .86), MINT, ss(.45, .75, x) * .75 * (x < .9)) for x in k[:, 0]]), o, b0 + .3, c=o, wob=lob, e=np.interp(k[:, 0], [0, .55, .8, 1], [.02, .10, .9, .5]), art=.5)
        z.blob(o - UP * g * 1.25, g * .22, 1, V(1, .85, .4), o, b0 + .4, amp=0, e=2., art=.5)
        if q < 2:
            for j in range(2): an = a + 2 + j * 2; blatt(z, b, kreis(an), h * .55, h * .05, lerp(V(.05, .16, .08), MINT * .6, np.linspace(0, 1, 5)[:, None]), b, b0 + .05, hoch=1.1, bogen=.75)
    return z
def lampion(q):
    R.seed(53); z = Netz(); S = [15, 10, 5][q]
    for i in range([5, 4, 2][q]):
        a = i * 1.9; h = [3.4, 2.8, 2.4, 1.8, 1.4][i]; d = kreis(a); b = d * .35 * i; n = [8, 6, 4][q]; t = np.linspace(0, 1, n)[:, None]; b0 = i * .07
        p = b + d * h * .55 * t**1.8 + UP * h * (1.25 * t - .42 * t**2.4) - UP * .2; z.tube(p, lerp(.07, .025, t[:, 0]) * h * .4, 5 - q, RINDE * 1.8, b, b0, art=.4 * t[:, 0]**2)
        for j in range([4, 3, 2][q]):
            f = lerp(.5, 1, j / 3); o = p[int(f * (n - 1))]; g = h * u(.10, .14); pf = np.array([(.05, 0), (.62, -.25), (1., -.9), (.82, -1.5), (.34, -2.05), (.02, -2.4)]) * g; o2 = o - UP * g * .5
            z.lathe(pf, S, np.array([V(1, .42, .05), V(1, .38, .04), V(1, .26, .02), V(.95, .16, .01), V(.8, .08, .01), V(.6, .05, .01)]), o, b0 + .3 + j * .05, c=o2, wob=lambda an, k: 1 - .13 * np.abs(np.sin(an * 2.5)) , e=[.4, 1.0, 1.5, 1.1, .5, .2], art=.45)
            if q < 2: blatt(z, o, kreis(a + j * 2.2), h * .22, h * .055, lerp(ROT * .6, GOLD_, np.linspace(0, 1, 5)[:, None]), o, b0 + .25, hoch=.1, bogen=.5, art=.4)
    return z
def roehren(q):
    R.seed(55); z = Netz(); n = [30, 15, 7][q]
    for i in range(n):
        a = i * 2.4; f = i / n; b = kreis(a, math.sqrt(f) * 1.7); d = norm(kreis(a, .5 * f, 1) + V(u(-.1, .1), u(-.1, .1), 0)); L = lerp(3.4, 1.0, f) * u(.75, 1.2); r = u(.085, .13); k = 4 - min(q, 1); t = np.linspace(0, 1, k)[:, None]
        p = b - UP * .3 + d * L * t + .12 * np.sin(t * 4 + i) * V(1, .4, 0); z.tube(p, r * (1 + .18 * np.sin(t[:, 0] * 9)), 6 - q, lerp(V(.25, .18, .16), KNOCHEN * 1.3, t), b, .05 + f * .5, cap=False, art=.12 * t[:, 0]**2)
        for j in range([7, 4, 2][q]): w = j / [7, 4, 2][q] * 6.283 + i; blatt(z, p[-1], norm(kreis(w, .55, 1)), r * u(4.5, 7), r * 1.1, lerp(KRIM * .5, V(1, .12, .2), np.linspace(0, 1, 4)[:, None]), p[-1], .3 + f * .5, n=3, e=np.array([.1, .3, .8, 1.7]), art=.5, hoch=.5, bogen=.3)
    return z
def frostfarn(q):
    R.seed(57); z = Netz()
    for i in range([7, 4, 3][q]):
        a = i * .9 + u(-.2, .2); d = kreis(a); h = u(2.4, 4.6) * (1 if i else 1.15); b = d * .25; n = [9, 6, 4][q]; t = np.linspace(0, 1, n)[:, None]; lean = u(.2, .7); p = b + d * h * lean * t**1.7 + UP * h * (t - .22 * t**2) - UP * .2; w = V(-d[1], d[0], 0); b0 = i * .06
        z.tube(p, lerp(.07, .015, t[:, 0]) * h * .35, 4, FROST * .8, b, b0, e=.15)
        for k in range(1, n):
            for s in (-1, 1):
                f = k / (n - 1); L = h * .36 * math.sin(math.pi * min(1, f * .8 + .16)); dr = norm(w * s + UP * .75 + d * .2); z.add([p[k], p[k] + dr * L * .45 + UP * L * .10, p[k] + dr * L, p[k] + dr * L * .5 - UP * L * .12], [(0, 1, 2, 3)], np.array([FROST * .6, FROST, V(.8, .85, 1), FROST * .8]), p[k], b0 + .15 + f * .45, e=V(.1, .25, 1.1, .2), smooth=False, art=.1)
                if q == 0:
                    for m in (.4, .62, .82): c = p[k] + dr * L * m; 
                    for m in (.35, .6, .8):
                        c = p[k] + dr * L * m
                        for s2 in (-1, 1): e2 = norm(dr + s2 * UP * .9); z.add([c, c + e2 * L * .22 * (1.1 - m) + d * .02, c + e2 * L * .42 * (1.1 - m), c + e2 * L * .2 * (1.1 - m) - d * .02], [(0, 1, 2, 3)], V(.6, .72, 1), p[k], b0 + .25 + f * .45, e=V(.1, .3, 1., .3), smooth=False, art=.1)
    return z

# ---------------------------------------------------------------- Kleines
def klein2(q, k):
    z = Netz(); s = 3 - min(q, 2); R.seed(60 + k)
    if k == 4:
        for i in range([4, 3, 2][q]): a = i * 2.2; z.blob(kreis(a, .75 * i * .5, .1), 1.25 - i * .22, s, V(.72, .80, .80), V(0,0,0), .05 + i * .08, amp=.22, seed=i, squash=(1.2, 1.1, .55))
        m = [44, 16, 6][q]; n = norm(np.random.normal(0, 1, (m, 3)) + V(0, 0, .8)); z.cards(n * V(1.5, 1.3, .8), n, [.34, .6, 1.][q], np.where(np.random.random((m, 1)) < .5, MINT * .55, V(1, .8, .9)), V(0,0,0), .3 + np.random.random(m) * .4)
        for i in range([8, 4, 0][q]): a = i * 2.4; z.crystal(kreis(a, u(.6, 1.2), .3), kreis(a, .6, 1), u(.4, 1.1), .12, 6, V(.5, .9, 1), .3 + u(0, .4), e=(.5, .2))
    if k == 5:
        for i in range([5, 4, 3][q]): z.blob(V(u(-.15, .15), u(-.15, .15), .25 + i * .42), 1.45 - i * .2 + u(-.15, .15), s, lerp(OCKER, V(.45, .16, .07), i % 2) * u(.8, 1.1), V(0,0,0), .05 + i * .07, amp=.3, seed=i, squash=(1.1, .95, .3), flat=q > 0)
        for i in range([7, 3, 0][q]): a = i * 2.4; b = kreis(a, u(1.2, 1.9), -.05); h = u(.25, .6); z.tube([b, b + UP * h], [h * .16, h * .12], 6, V(.8, .7, .55), b, .4); z.lathe(np.array([(0, .32), (.35, .26), (.6, .02), (.55, -.04), (.1, .02)]) * h * 1.3, 10, V(.75, .12, .03), b, .5, c=b + UP * h, e=.04)
        m = [22, 8, 0][q]; 
        if m: z.cards(np.random.normal(0, 1, (m, 3)) * V(1.1, 1.1, .05) + UP * .12, np.tile(UP, (m, 1)) + np.random.normal(0, .3, (m, 3)), .42, lerp(ROT, GOLD_, np.random.random((m, 1))), V(0,0,0), .3)
    if k == 6:
        for i in range([8, 5, 3][q]): a = i * 2.4; r = u(.55, 1.05); z.blob(kreis(a, math.sqrt(i) * .62, r * .25), r, s, RUSS * u(1.2, 2.2), V(0,0,0), .05 + i * .06, amp=.18, seed=i, squash=(1.15, 1, .75))
        for i in range([5, 3, 0][q]): a = u(0, 6.28); b = kreis(a, u(.7, 1.6), .3); L = u(.5, 1.1); z.tube([b, b + UP * L * .6, b + kreis(a, .2, L)], [.05, .04, .06], 4, np.array([KRIM * .4, KRIM, V(1, .3, .3)]), b, .5, e=V(0, .2, 1.8), art=V(0, .4, .9))
    if k == 7:
        for i in range([9, 6, 3][q]): a = i * 2.4; r = lerp(.95, .22, i / 9) * u(.85, 1.1); z.blob(kreis(a, math.sqrt(i) * .58, r * .72), r, [3, 2, 1][q], lerp(INDIGO * 2, TRAUM * .6, R.random()), kreis(a, math.sqrt(i) * .58, 0), .05 + i * .06, amp=.03, seed=i, e=.05)
    return z

# ---------------------------------------------------------------- In der Luft
def luft2(q, k):
    z = Netz(); R.seed(70 + k)
    if k == 4:
        ns = lambda v: np.array([[x[0], x[1], (x[2] * .14 + .8 * rnd3(x, .15)) if x[2] > 0 else x[2] * (.85 + .8 * abs(rnd3(x * V(1, 1, 0), .28)))] for x in v])
        z.blob(V(0,0,0), 13, 5 - q, V(.3, .62, .8), V(0,0,-6), 0., amp=.3, freq=1.3, seed=8, fn=ns, flat=True); v = z.v[-1]; z.c[-1] = lerp(z.c[-1], V(.88, .95, .97), ss(-1., .3, v[:, 2])[:, None])
        for i in range([16, 9, 5][q]): a = i * 2.4; r = u(2, 9); L = u(5, 13); z.crystal(kreis(a, r, -4 - (9 - r) * .7), V(u(-.15, .15), u(-.15, .15), -1), L, L * .13, 6, lerp(DEEPICE, ICE, u(.4, 1)), .3 + u(0, .3), tip=.5, e=(.1, .7), piv=V(0,0,-4))
        for i, (x, y, s, sd) in enumerate(((2, 3, .9, 41), (-6, -3, .6, 44))): z.merge(glasweide(min(2, q + 1), seed=sd), rot(UP, i * 2.), V(x, y, .7), .3, .95, s)
        for a, w in ((.9, 2.2), (3.6, 1.3), (4.6, .9)):
            d = kreis(a); s_ = V(-d[1], d[0], 0); n = 14; vs, uvs = [], []
            for j in range(n + 1): t = j / n; p = d * (11.8 + 2.4 * min(1, t * 3)**.6) + UP * (1.2 - 58 * t**1.35); b = w * (1 + t * 1.5); vs += [p - s_*b, p + s_*b]; uvs += [[0, t], [1, t]]
            z.add(vs, [(j*2, j*2+1, j*2+3, j*2+2) for j in range(n)], V(.8, .96, 1), d * 11.8, .7, art=2., uv=np.array(uvs))
    if k == 5:
        for i in range([22, 15, 9][q]):                                         # Schwarm Himmelslaternen
            p = V(u(-15, 15), u(-15, 15), u(-13, 13)); g = u(1.0, 2.1); S = [16, 9, 6][q]; pf = np.array([(.62, -1.15), (.78, -.9), (1., .1), (.92, .75), (.55, 1.1), (.0, 1.2)]) * g; b = u(0, .6)
            z.lathe(pf, S, np.array([V(1, .75, .3), V(1, .62, .2), V(1, .42, .1), V(.95, .3, .07), V(.8, .2, .05), V(.7, .15, .04)]), p - UP * 9, b, c=p, wob=lambda a, k_: 1 - .05 * np.abs(np.sin(a * 4)), e=[2.4, 2.0, 1.1, .7, .45, .35])
            z.blob(p - UP * g * .95, g * .24, 1, V(1, .85, .5), p - UP * 9, b, amp=0, e=5.)
    if k == 6:
        n = [84, 46, 22][q]; t = np.linspace(0, 1, n); a = t * 17; r = 5.5 * np.sin(np.pi * np.minimum(1, t * 1.15 + .06))**.6; P_ = np.stack([np.cos(a) * r, np.sin(a) * r, 8 - 34 * t], -1)
        z.tube(P_, .22 * (1.1 - t * .6), 5 - min(q, 1), lerp(V(1, .3, .1), V(.7, .05, .5), t[:, None]), V(0,0,8), .1, e=1.0, art=4.)
        for i in range(0, n, 1 if q else 2): d = norm(P_[i] * V(1, 1, 0) + 1e-3); g = lerp(1.35, .5, t[i]); z.blob(P_[i] + d * g * .5, g, max(1, 2 - q), lerp(V(1, .4, .08), V(.75, .04, .5), t[i]), P_[i], .1 + t[i] * .6, amp=.15, seed=i, squash=(.8, .8, 1.1), e=.35 + .5 * (i % 6 == 0), art=4.)
        for i in range([40, 20, 8][q]): j = int(u(.05, .95) * (n - 1)); L = u(3, 8); w = u(0, 6.28); z.tube([P_[j], P_[j] - UP * L * .5 + kreis(w, .6), P_[j] - UP * L], .035, 3, V(1, .25, .3), P_[j], .5, e=V(.3, .6, 1.8), art=4.)
        z.lathe(np.array([(0, 3.4), (1.6, 3.), (2.7, 1.6), (3., 0), (2.5, -.6), (1.2, .2)]), 18 - q * 5, np.array([V(1, .5, .15)] * 3 + [V(1, .2, .2)] * 3), V(0,0,8), 0., c=V(5.5, 0, 9), e=[.3, .4, .6, 1.6, .8, .3], art=4.)
    if k == 7:                                                                  # Dorf, das nach unten haengt
        ns = lambda v: np.array([[x[0], x[1], (x[2] * (1.5 + .9 * rnd3(x * V(1, 1, 0), .3))) if x[2] > 0 else x[2] * .16 + .5 * rnd3(x, .2)] for x in v])
        z.blob(V(0,0,0), 13, 5 - q, INDIGO * 2.2, V(0,0,10), 0., amp=.35, freq=1.3, seed=14, fn=ns, flat=True); v = z.v[-1]; z.c[-1] = lerp(z.c[-1], V(.62, .72, 1), ss(5, 17, v[:, 2])[:, None])
        for i in range([15, 9, 5][q]):
            a = i * 2.4; r = math.sqrt(i) * 2.6 + .6; w, h = u(1.1, 1.9), u(1.5, 3.4); c = kreis(a, r, -1.6); M_ = rot(UP, a + u(-.5, .5)); b = .3 + i * .03; z.box(c - UP * h * .5, (w, w * 1.1, h), M_, V(.16, .13, .22), c + UP, b, bev=.06)
            q_ = [M_ @ (V(sx * w * .62, sy * w * .66, 0)) + c - UP * h for sx in (-1, 1) for sy in (-1, 1)]; to = [M_ @ V(0, sy * w * .62, 0) + c - UP * (h + w * 1.05) for sy in (-1, 1)]; z.add(q_ + to, [(0, 1, 5, 4), (2, 3, 5, 4), (0, 2, 4), (1, 3, 5)], V(.10, .09, .2), c + UP, b + .05, smooth=False)
            for f in range(4):
                Mf = M_ @ rot(UP, f * 1.5708)
                for zz in np.arange(.5, h - .3, .95):
                    if R.random() < .72: o = c - UP * (zz + .15); y = w * (.5 if f % 2 else .55) + .02; s_ = Mf @ V(1, 0, 0); n_ = Mf @ V(0, 1, 0); z.add([o + n_*y - s_*.17, o + n_*y + s_*.17, o + n_*y + s_*.17 - UP*.4, o + n_*y - s_*.17 - UP*.4], [(0, 1, 2, 3)], V(1, .66, .28), c + UP, b + .1, e=2.2, smooth=False)
        for i in range([24, 10, 4][q]): p = kreis(u(0, 6.28), u(2, 10.5), -1.8); L = u(2, 9); z.tube([p, p - UP * L], .025, 3, FROST, p, .6, e=.2); z.blob(p - UP * L, .2, 1, V(.75, .8, 1), p, .65, amp=0, e=3.)
    return z

# ---------------------------------------------------------------- Bauwerke
KOL2 = {}
def glasgarten():
    z = Netz(); K = []; R.seed(80); MESS = V(.62, .78, .74)
    def kuppel(c, r, sub, b0, dicke, voll):
        z.g = (1, 0)
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bm.verts.ensure_lookup_table()
        for e in bm.edges:
            a, b = [V(*v.co) for v in e.verts]; m = (a + b) / 2
            if m[2] < -.02 * r or (m[2] < .33 * r and min(abs(m[0]), abs(m[1])) < .17 * r): continue
            a[2], b[2] = max(a[2], -.3), max(b[2], -.3); z.tube([a + c, b + c], dicke, 6, MESS, c + norm(m) * r * 1.35 + UP * 6, b0 + .45 * m[2] / r + u(0, .05), e=.03)
        for v in bm.verts:
            if v.co.z > -.02 * r: p = V(*v.co); z.blob(p + c, dicke * 1.9, 1, V(.9, .75, .5), c + p * 1.3, b0 + .45 * p[2] / r + .05, amp=0, e=.25)
        for i, f in enumerate(bm.faces):
            p = np.array([v.co[:] for v in f.verts]); m = p.mean(0)
            if m[2] < .02 * r or (m[2] < .33 * r and min(abs(m[0]), abs(m[1])) < .19 * r) or R.random() > voll: continue
            z.g = (2, (i * .618034) % 1); z.add((m + (p - m) * .95) + c, [(0, 1, 2)], [V(.45, 1, .85), V(1, .62, .8), V(.6, .85, 1), V(1, .92, .65)][int(rnd3(m, .05) * 6 + 40 + i % 2) % 4], c + m * 1.5, b0 + .3 + .4 * m[2] / r + u(0, .08), e=.42, art=5., smooth=False)
        bm.free(); z.g = (0, 0)
    kuppel(V(0,0,0), 44, 3, .1, .42, .46)
    for i in range(4): a = .7854 + i * 1.5708; c = kreis(a, 63); kuppel(c, 13, 2, .3 + i * .05, .22, .55); z.merge(gloeckchen(0), rot(UP, a), c, .4, .95, 2.4); K.append([c[0], c[1], 1.5])
    z.merge(glasweide(0, H=5.6), np.eye(3), V(0,0,0), .15, 1., 2.7); K.append([0, 0, 2.3])
    for i in range(46): a = i * 2.4; r = 11 + i * .62; z.merge(gloeckchen(1 if i % 3 else 0), rot(UP, i), kreis(a, r), .3, .9, u(.8, 1.7))
    for i in range(3):                                                          # Wasserringe
        r = 9 + i * 9; z.lathe([(r, .02), (r + .5, .34), (r + 1.1, .34), (r + 1.5, .02)], 72, V(.8, .84, .82), V(0,0,-3), .1 + i * .05)
    for i in range(24): a = i / 24 * 6.283; c = kreis(a, 50, -.1); z.box(c, (4.5, 8, .5), rot(UP, a), V(.7, .76, .75) * u(.85, 1.1), c - UP * 4, .03 + u(0, .1), bev=.1)
    return z, K

def weltenbaum():
    z = Netz(); K = [[0, 0, 7.6]]; R.seed(82); ends = []
    n = 14; t = np.linspace(0, 1, n); st = np.stack([2.5 * np.sin(t * 3), 2 * np.sin(t * 2.2 + 1) - 1.7, -2 + 44 * t], -1); z.tube(st, 7.2 * (1 - .52 * t) + 7 * np.exp(-t * 8), 26, RINDE * 1.3, V(0,0,-2), 0., art=0.)
    for i in range(11):
        a = i / 11 * 6.283 + u(-.2, .2); L = u(26, 44); z.tube(bez(kreis(a, 5, 9), kreis(a + .25, L * .55, 7), kreis(a + .45, L, -3), 12), np.linspace(2.6, .5, 12) * u(.8, 1.1), 10, RINDE * 1.2, kreis(a, 5, 4), .04)
        K.append([*(kreis(a + .4, L * .8)[:2]), 1.2])
    top = st[-1]; m1 = st[9]
    for i in range(9):
        a = i * 2.4; o = top if i < 5 else m1; d = norm(kreis(a, 1, u(.35, .95))); geaest(z, o, d, u(19, 25), 2.5, 1, 3, 0, ends, .15 + .02 * i, .3, RINDE * 1.2, .14, sides=(12, 10, 7, 5), kids=(4, 3, 3))
    P_ = np.array([e[0] for e in ends]); mid = P_.mean(0); print("Kronenenden", len(ends))
    for p, d, b in ends:
        m = 150; q = norm(np.random.normal(0, 1, (m, 3))); pos = p + q * np.random.uniform(.45, 1.05, (m, 1)) * V(7.2, 7.2, 4.2); h = np.clip(ss(-22, 26, pos[:, 2] - mid[2]) + np.random.normal(0, .2, m), 0, 1)[:, None]
        z.cards(pos, norm(q * .6 + norm(pos - mid) * .8 + UP * .3), 2.5 * np.random.uniform(.8, 1.3, m), np.where(h < .5, lerp(ROT * .6, V(.95, .22, .02), h * 2), lerp(V(.95, .22, .02), V(1, .66, .12), h * 2 - 1)), p, .55 + .3 * (b - .15) + np.random.random(m) * .1, e=.06)
    for i in range(120):                                                        # Wendeltreppe
        f = i / 119; a = f * 6.283 * 2.6; c0 = np.array([np.interp(f * 40 + 1, st[:, 2], st[:, j]) for j in (0, 1)] + [f * 40 + .4]); r = np.interp(f * 40, st[:, 2], 7.2 * (1 - .52 * t) + 7 * np.exp(-t * 8)) + 1.5; c = c0 + kreis(a, r); z.box(c, (3.6, 1.15, .26), rot(UP, a), OCKER * u(.55, .85), c + kreis(a, 7), .2 + f * .4, bev=.05)
        if i % 5 == 0: o = c + kreis(a, 1.5); z.tube([o, o + UP * 1.7], .06, 5, RINDE, o, .25 + f * .4); z.blob(o + UP * 1.95, .3, 1, V(1, .6, .2), o, .28 + f * .4, amp=0, e=3.)
    for i in range(4): f = .32 + i * .2; a = i * 2.1; c = V(*[np.interp(f * 40, st[:, 2], st[:, j]) for j in (0, 1)], f * 40 + .2) + kreis(a, 9.5); z.lathe([(0, .3), (4.2, .3), (4.4, 0), (2.5, -1.2), (.6, -2.2)], 18, OCKER * .6, c, .35 + i * .08, c=c, smooth=False); z.tube([c - UP * 2, c - kreis(a, 5, 6)], .3, 6, RINDE, c, .33 + i * .08); z.box(c + UP * 1.7, (3.2, 3.2, 2.8), rot(UP, a), OCKER * .8, c, .4 + i * .08, bev=.1); z.lathe([(3.2, 3.), (2., 4.), (.1, 5.6)], 6, ROT * .7, c, .45 + i * .08, c=c, smooth=False); [z.add([c + rot(UP, a + w * 1.5708) @ V(x, 1.64, h_) for x, h_ in ((-.45, 1.2), (.45, 1.2), (.45, 2.4), (-.45, 2.4))], [(0, 1, 2, 3)], V(1, .62, .22), c, .5 + i * .08, e=1.6, art=0., smooth=False) for w in range(4)]
    for i in range(90): z.g = (3, i / 90); p, d, b = R.choice(ends); o = p + V(u(-5, 5), u(-5, 5), -2.5); L = u(3, 13); g = u(.5, 1.0); z.tube([o, o - UP * L], .035, 3, RINDE, o, .8); z.lathe(np.array([(.2, .9), (.75, .5), (.85, -.3), (.4, -.9)]) * g, 9, np.array([V(1, .4, .08), V(1, .5, .12), V(1, .6, .2), V(1, .75, .35)]), o, .85, c=o - UP * L, e=[.8, 1.3, 1.9, 2.4], art=.2)
    z.g = (0, 0)
    for i in range(18): a = i / 18 * 6.283; p = kreis(a, 60, -1); h = u(3, 6); z.box(p + UP * h * .5, (1.8, 1.2, h), rot(UP, a) @ rot(V(1, 0, 0), u(-.12, .12)), OCKER * u(.6, .9), p - UP * 4, .05 + i * .015, bev=.2); K.append([p[0], p[1], 1.2])
    return z, K

def gerippe():
    """Leviathan: durch den Brustkorb fuehrt ein Weg, darin haengt sein Herz."""
    z = Netz(); K = []; R.seed(84); n = 58; t = np.linspace(0, 1, n); sp = np.stack([5 * np.sin(t * 5), lerp(78, -82, t), 3 + 27 * np.sin(np.pi * np.clip(t * .92 + .10, 0, 1))**.9 - 4 * ss(.75, 1, t)], -1); D = norm(np.gradient(sp, axis=0))
    for i in range(1, n):                                                       # Wirbel
        z.g = (1, t[i]); f = t[i]; g = lerp(2.4, .7, abs(f - .35) * 1.5) * (1 if f < .7 else lerp(1, .5, (f - .7) / .3)); U, W, d = frame(D[i]); M_ = np.stack([U, W, d], 1); b = .08 + f * .5; up = norm(UP - d * d[2])
        z.lathe(np.array([(.0, -.85), (1.05, -.85), (.72, -.4), (.72, .4), (1.05, .85), (0, .85)]) * g, 12, KNOCHEN * u(.8, 1.1), sp[i] - UP * 12, b, c=sp[i], R=M_, smooth=False); s_ = norm(np.cross(up, d))
        z.tube(bez(sp[i] + up * g * .6, sp[i] + up * g * 1.8, sp[i] + up * g * 3. - d * g * 1.3, 4), np.array([.55, .42, .3, .12]) * g, 6, KNOCHEN, sp[i], b + .03)
        for s in (-1, 1): z.tube([sp[i] + s_ * s * g * .6, sp[i] + s_ * s * g * 2.2 + up * g * .3], np.array([.42, .16]) * g, 5, KNOCHEN * .9, sp[i], b + .03)
    for i in range(17):                                                         # Rippen
        f = .13 + i * .032; z.g = (1, f); j = f * (n - 1); c = np.array([np.interp(j, np.arange(n), sp[:, k]) for k in range(3)]); w = 17 * math.sin(math.pi * (i + 2.2) / 20)**.7; b = .2 + f * .5
        for s in (-1, 1):
            br = (i, s) in ((5, 1), (11, -1), (12, -1)); e_ = V(c[0] + s * w * .62, c[1] - 3, -1.2); p1 = c + V(s * w * 1.05, 0, 3); p2 = V(c[0] + s * w * 1.5, c[1] - 1, c[2] * .42); T_ = np.linspace(0, .55 if br else 1, 16)[:, None]; P_ = (1-T_)**3 * c + 3*(1-T_)**2*T_ * p1 + 3*(1-T_)*T_**2 * p2 + T_**3 * e_
            z.tube(P_, 1.05 * (1 - .55 * T_[:, 0]) * (1 + .1 * np.sin(T_[:, 0] * 14)), 9, lerp(KNOCHEN, KNOCHEN * .55, T_), c, b); 
            if not br: K.append([e_[0], e_[1], 1.])
    H0 = sp[0]; ob = Netz(); ob.g = (2, 0)                                                     # Schaedel, nach +Y
    pr = [(-3, 4.2, 3.8, 1.5), (2, 7.6, 6.2, 2.), (7, 8.6, 6.6, 1.8), (12, 6.8, 4.9, .9), (18, 5.2, 3.3, .1), (25, 4.2, 2.4, -.4), (32, 3., 1.7, -.8), (36.5, 1., .7, -1)]; kk = np.array(pr); yy = np.linspace(-3, 36.5, 34)
    loft(ob, [(y, *[np.interp(y, kk[:, 0], kk[:, i]) for i in (1, 2, 3)]) for y in yy], 26, lambda y, a: KNOCHEN * (.85 + .2 * math.sin(y * 2.1 + a * 3)) * (1 if math.sin(a) > -.6 else .5), shape=lambda a: 1 + .13 * np.cos(a * 4))
    for s in (-1, 1):
        ob.g = (2, 0); ob.blob(V(s*6.6, 7.2, 2.6), 2.7, 3, V(.01, .005, .008), V(0,0,0), 0., amp=.1); ob.blob(V(s*7.6, 7.6, 2.7), .95, 2, V(1, .12, .1), V(0,0,0), 0., amp=0, e=3.)
        ob.tube(bez(V(s*5.5, -1, 4.5), V(s*13, -7, 11), V(s*11, -21, 9), 12), np.linspace(1.5, .12, 12), 9, KNOCHEN * .8, V(0,0,0), 0.); ob.g = (4, 0); ob.tube(bez(V(s*6.6, 1, -3), V(s*5.8, 18, -8.5), V(s*1.2, 34, -8), 14), np.linspace(1.6, .7, 14), 9, KNOCHEN * .9, V(0,0,0), 0.)
        for i in range(13): ob.g = (2, 0); f = i / 12; y = lerp(10, 34.5, f); w = np.interp(y, kk[:, 0], kk[:, 1]) * .86; ob.crystal(V(s*w, y, np.interp(y, kk[:, 0], kk[:, 3] - kk[:, 2]) + .7), V(s*.12, .1, -1), u(2., 3.6), .42, 6, V(.8, .74, .62), 0., tip=.9); wu = np.interp(f, [0, 1], [6.0, 1.8]); ob.g = (4, 0); ob.crystal(V(s*wu, y - .8, lerp(-6.2, -7.2, f)), V(0, 0, 1), u(1.4, 2.6), .36, 6, V(.8, .74, .62), 0., tip=.9)
    z.merge(ob, rot(V(1, 0, 0), -.20) , H0 + V(0, 2, 3.0), .1, .1, 1.0); z.p[-1]
    for p in z.p[-len(ob.p):]: p[:, :3] = H0; p[:, 3] = .12
    K += [[0, 92, 6.5], [-6, 106, 2.5], [6, 106, 2.5]]
    hc = V(1.5, 26, 17); z.g = (3, 0); z.blob(hc, 4.6, 4, V(1, .06, .10), hc, .75, amp=.32, freq=1.5, seed=3, e=1.7, squash=(1, 1.1, 1.25), art=0.)
    for i in range(16): d = norm(V(*np.random.normal(0, 1, 3))); q = hc + d * 4; e_ = hc + V(d[0] * 13, d[1] * 16, abs(d[2]) * 11 + 1); z.tube(bez(q, q + d * 6 + V(u(-3, 3), u(-3, 3), 0), e_, 9), np.linspace(.62, .10, 9), 6, lerp(V(1, .08, .1), KRIM * .5, np.linspace(0, 1, 9)[:, None]), q, .8, e=np.linspace(1.4, .3, 9))
    z.g = (0, 0)
    for i in range(34): a = i * 2.4; r = 26 + i * 1.1; p = kreis(a, r); z.merge(roehren(1), rot(UP, i), p, .3, .9, u(.9, 2.1)) if i % 3 else z.merge(raucher(1), rot(UP, i), kreis(a, r + 8), .2, .85, u(.5, .95))
    return z, K

def schiff():
    """Ein Dreimaster, im Kamm einer gefrorenen Welle gefangen."""
    z = Netz(); K = []; R.seed(86); T_ = Netz(); T_.g = (1, 0); n = 34; S = 20; ys = np.linspace(-32, 32, n)
    br = lambda y: 6.8 * (1 - max(0, (y - 6) / 27)**2.1) * (1 - .22 * max(0, (-y - 12) / 20)) + .12; so = lambda y: 1.2 + 5.5 * max(0, (y - 12) / 20)**2.4 + 1.5 * max(0, (-y - 22) / 10)**2; dk = lambda y: 8.6 + 2.6 * max(0, (y - 14) / 18)**1.6 + 3.8 * ss(-17, -20, y)
    ro, cc = [], []
    for y in ys:
        for j in range(S + 1): a = math.pi * j / S; x = -math.cos(a); zz = math.sin(a); ro.append((br(y) * np.sign(x) * abs(x)**.55, y, lerp(dk(y) + 1.1, so(y), zz**.8))); cc.append(HOLZ * (1.7 if (j * 3) % 4 else .9) * (1 + .25 * math.sin(y * 7 + j)))
    T_.add(ro, [(i*(S+1)+j, i*(S+1)+j+1, (i+1)*(S+1)+j+1, (i+1)*(S+1)+j) for i in range(n-1) for j in range(S)] + [tuple(range(S+1))], np.array(cc), V(0,0,-6), .1, smooth=False)
    for i in range(n - 1): y0, y1 = ys[i], ys[i+1]; b0, b1 = br(y0) * .98, br(y1) * .98; T_.add([(-b0, y0, dk(y0)), (b0, y0, dk(y0)), (b1, y1, dk(y1)), (-b1, y1, dk(y1))], [(0, 1, 2, 3)], HOLZ * u(1.6, 2.5), V(0, y0, 0), .2 + i * .004, smooth=False)
    for s in (-1, 1):
        T_.tube([(s * br(y) * 1.02, y, dk(y) + 1.25) for y in ys], .2, 5, HOLZ * 2.6, V(0,0,0), .25)
        for y in ys[2:-3:1]: T_.tube([(s * br(y), y, dk(y)), (s * br(y), y, dk(y) + 1.2)], .1, 4, HOLZ * 2.2, V(0, y, 4), .25)
        for y in np.linspace(-15, 13, 8): T_.box(V(s * br(y) * .985, y, 5.9), (.5, 1.25, 1.25), np.eye(3), V(1, .62, .25), V(0, y, 4), .3, e=1.1, bev=.05)
    for i in range(5): T_.add([(-3.9 + i * 1.75, -32.1, 9.4), (-2.6 + i * 1.75, -32.1, 9.4), (-2.6 + i * 1.75, -32.1, 11.3), (-3.9 + i * 1.75, -32.1, 11.3)], [(0, 1, 2, 3)], V(1, .68, .3), V(0, -30, 8), .35, e=2.2, smooth=False)
    T_.tube([(0, 30, 12), (0, 47, 18.5)], [.55, .16], 8, HOLZ * 2, V(0, 30, 10), .4)
    for m, (y, h) in enumerate(((17, 37), (0, 45), (-17, 33))):
        T_.tube([(0, y, 2), (0, y - 1.2, 8 + h)], [.8, .22], 10, HOLZ * 1.9, V(0, y, 8), .35 + m * .05); T_.lathe([(.4, 0), (1.5, .3), (1.6, 1.1)], 12, HOLZ * 2, V(0, y, 8), .45, c=V(0, y - .8, 8 + h * .66))
        for k, (zz, w, hh) in enumerate(((.18, 11.5, 11), (.50, 9.5, 9.5), (.78, 6.8, 6.4))):
            Z0 = 8 + h * zz + hh; Z1 = Z0 - hh * .92; w_ = w * (h / 45); T_.tube([(-w_, y, Z0), (w_, y, Z0)], [.26, .26], 6, HOLZ * 2, V(0, y, Z0), .45 + k * .08); N1, N2 = 44, 26; vs, cs, uv = [], [], []
            for a in range(N2 + 1):
                for b in range(N1 + 1): fx, fz = b / N1 * 2 - 1, a / N2; vs.append((fx * w_ * lerp(.92, 1.04, fz), y + .4 + 3.0 * math.sin(math.pi * min(1, fz * .85 + .1)) * (1 - fx**2 * .75), lerp(Z0, Z1, fz) + .6 * fx**2 * fz)); cs.append(lerp(V(.55, .6, .85), V(.30, .30, .62), fz * .6 + .3 * abs(fx)))
            fs = [(a*(N1+1)+b, a*(N1+1)+b+1, (a+1)*(N1+1)+b+1, (a+1)*(N1+1)+b) for a in range(N2) for b in range(N1) if not (rnd3((a * .13 + m * 3, b * .11, k * 5.), 1.3) > .40 - .17 * (a / N2) and a > 3)]
            T_.g = (2, (m * 3 + k) / 9); T_.add(vs, fs, np.array(cs), V(0, y, Z0), .52 + k * .08, e=.16, art=.05); T_.g = (1, 0)
        for s in (-1, 1):
            for k in range(4): T_.tube([(s * br(y - 3 + k * 2), y - 3 + k * 2, dk(y) + 1), (0, y - .8, 8 + h * .66)], .05, 3, HOLZ * 2.5, V(0, y, 9), .55)
    for i in range(26): y = u(-28, 26); x = u(-5, 5); L = u(.8, 3); T_.crystal(V(R.choice((-1, 1)) * br(y), y, dk(y) + u(-4, .5)), V(0, 0, -1), L, .16, 5, FROST, .6, tip=.95, e=(.1, .5))
    for p in ((0, -31, 16), (0, 34, 14), (4, 0, 13), (-4, 10, 13)): T_.blob(V(*p), .5, 2, V(1, .7, .35), V(*p), .6, amp=0, e=4.)
    z.merge(T_, rot(V(0, 1, 0), .13) @ rot(V(1, 0, 0), .20), V(0, 4, 15), .15, .85, 1.)
    A_, B_ = 64, 30; vs, cs, em = [], [], []                                     # Welle: rollt unter dem Schiff hoch und ueber den Bug
    for i in range(A_ + 1):
        f = i / A_; x = lerp(-62, 62, f); hf = math.sin(math.pi * f)**.8; dreh = .5 * (x / 62)**2
        for j in range(B_ + 1): t = j / B_; H_ = 9 + 41 * hf; k = rnd3((x * .07, t * 4, 0)); y = lerp(-46, 34, t**.8) + 22 * hf * max(0, t - .72)**1.3 * -4.6 * 0 + 13 * hf * math.sin(math.pi * t) * .3 + dreh * 20; zz = H_ * t**2.6 + k * 1.6 * t - 1.5; 
        for j in range(B_ + 1):
            t = j / B_; H_ = 7 + 40 * hf; k = rnd3((x * .07, t * 4, 0)); w = t * 2.55; y = -44 + 74 * t**.75 - (30 * hf * max(0., t - .70) / .30)**1. * 1.0 * (t > .70) + dreh * 22; zz = H_ * (t**2.4 if t < .80 else .8**2.4 + (t - .80) * 1.7 - 4.2 * (t - .80)**2) + 1.8 * k * t - 1.6
            vs.append((x + 4 * k, y, zz)); cs.append(lerp(lerp(INDIGO * 1.6, V(.16, .3, .75), t), V(.75, .85, 1), ss(.8, 1, t + k * .2))); em.append(.05 + .5 * ss(.86, 1, t))
    z.g = (3, 0); z.add(vs, [(i*(B_+1)+j, i*(B_+1)+j+1, (i+1)*(B_+1)+j+1, (i+1)*(B_+1)+j) for i in range(A_) for j in range(B_)], np.array(cs), V(0, -30, -3), .02, e=np.array(em))
    W_ = np.array(vs).reshape(A_ + 1, B_ + 1, 3)
    for i in range(150): z.g = (4, i / 150); a = R.randrange(3, A_ - 3); p = W_[a, B_]; L = u(1.2, 5.5); z.crystal(p + V(0, 1, 0), norm(V(u(-.4, .4), -.6, u(-1.1, -.1))), L, L * .13, 5, V(.75, .86, 1), .1 + u(0, .2), tip=.9, e=(.15, .7))
    for i in range(70): z.g = (4, i / 70); a = R.randrange(4, A_ - 4); p = W_[a, B_] + V(u(-5, 5), u(-15, 3), u(-6, 9)); z.blob(p, u(.15, .75), 1, V(.7, .8, 1), p, .3 + u(0, .3), amp=.1, e=.6)
    z.g = (0, 0)
    for x in np.arange(-34, 35, 7.5): K += [[x, -6, 6], [x, 6, 6]]
    for i in range(20): a = i * 2.4; r = u(52, 74); p = kreis(a, r); z.merge(fontaene(1), rot(UP, i), p, .2, .8, u(.5, 1.)) if i % 2 else z.merge(frostfarn(0), rot(UP, i), p, .2, .8, u(1., 2.2))
    return z, K

# ---------------------------------------------------------------- Tiere (Blick +Y)
def kranich():
    """Origami: nur Faltflaechen."""
    z = Netz(); A_, B_, C_ = V(.93, .98, 1), V(.62, .86, .88), V(1, .72, .80)
    def fl(p, col, e=.12): z.add(p, [tuple(range(len(p)))], col, V(0,0,0), 0., e=e, smooth=False)
    k, h, b, r = V(0, 1.6, .15), V(0, -1.6, .15), V(0, 0, -.85), V(0, -.1, .75)
    for s in (-1, 1):
        fl([k, r, b], A_); fl([h, b, r], B_)
        fl([V(0, 1.2, .2), V(s*.16, 1.9, .35), V(0, 4.3, 1.55)], A_); fl([V(0, 1.2, -.2), V(s*.16, 1.9, .35), V(0, 4.3, 1.55)], B_); fl([V(0, 4.3, 1.55), V(s*.09, 4.35, 1.4), V(0, 5.5, .95)], C_, .4)
        fl([V(0, -1.2, .2), V(s*.15, -2, .4), V(0, -4.8, 1.75)], B_); fl([V(0, -1.2, -.3), V(s*.15, -2, .4), V(0, -4.8, 1.75)], A_)
        a = [V(s*.05, 1.15, .45), V(s*2.7, .95, .7), V(s*6., .1, .75)]; c = [V(s*.05, -1.15, .45), V(s*2.7, -1.25, .55), V(s*6., .1, .75)]; m = [V(s*.05, .1, .7), V(s*2.7, -.15, .95), V(s*6., .1, .75)]
        for i in range(2): fl([a[i], a[i+1], m[i+1], m[i]] if i == 0 else [a[i], a[i+1], m[i]], A_); fl([m[i], m[i+1], c[i+1], c[i]] if i == 0 else [m[i], c[i+1], c[i]], B_ if i else C_)
    return z

def phoenix():
    z = Netz(); K = [(-6, .5, .5, 0), (-3.5, 1.5, 1.4, 0), (0, 2.3, 2.2, -.1), (3, 2.1, 2.1, .1), (5.5, 1.2, 1.3, .9), (8, .75, .8, 2.2), (9.6, .95, .95, 3.), (10.8, .55, .5, 3.), (12.6, .05, .06, 2.4)]; kk = np.array(K); ys = np.linspace(-6, 12.6, 40)
    loft(z, [(y, *[np.interp(y, kk[:, 0], kk[:, i]) for i in (1, 2, 3)]) for y in ys], 18, lambda y, a: lerp(V(.9, .12, .01), V(1, .6, .08), ss(-.4, .7, math.sin(a) + .3 * math.sin(y * 5))), e=.35)
    def feder(b, d, L, w, c0, c1, e0, e1, n=6, senk=0.):
        d = norm(d); s_ = norm(np.cross(d, UP) + 1e-6); vs, cc, em = [], [], []
        for k in range(n + 1): t = k / n; p = b + d * L * t - UP * senk * t * t; q = w * (math.sin(math.pi * min(1, t * .75 + .22))**.8); vs += [p - s_*q, p + UP * q * .25, p + s_*q]; cc += [lerp(c0, c1, t)] * 3; em += [lerp(e0, e1, t**2) * .7, lerp(e0, e1, t**2) * 1.2, lerp(e0, e1, t**2) * .7]
        z.add(vs, [g for k in range(n) for g in ((k*3, k*3+1, k*3+4, k*3+3), (k*3+1, k*3+2, k*3+5, k*3+4))], np.array(cc), V(0,0,0), 0., e=np.array(em))
    for s in (-1, 1):
        ar = bez(V(s*1.6, 2.4, .8), V(s*9, 6.5, 2.2), V(s*21, 1.5, 1.), 26); z.tube(ar, np.linspace(.95, .16, 26), 8, V(.85, .12, .01), V(0,0,0), 0., e=.3)
        for i in range(26):
            f = i / 25; d = norm(V(s * lerp(.05, 1.15, f**1.6), -1, -.04)); feder(ar[i], d, lerp(6.5, 11.5, math.sin(f * 2.4)), lerp(.75, .95, f), V(.8, .06, .01), V(1, .62, .1), .25, 1.5); feder(ar[i] + UP * .18, d, lerp(3., 4.6, f), .7, V(1, .3, .02), V(1, .75, .2), .3, .9, n=4)
        z.blob(V(s*.72, 10., 3.3), .2, 2, V(1, .95, .7), V(0,0,0), 0., amp=0, e=6.)
    for i in range(9): f = (i - 4) / 4; feder(V(f * .5, -5, .1), V(f * .30, -1, .04), 27 - abs(f) * 9, .75, V(.85, .10, .01), V(1, .55, .08), .4, 1.8, n=22, senk=2 + abs(f)); 
    for i in range(6): feder(V(0, 9.4 - i * .35, 3.8), V((i % 2 - .5) * .5, -1, .9), 3.2 - i * .2, .22, V(1, .3, .02), V(1, .85, .3), .5, 2.5, n=5, senk=-.4)
    return z

def anglerfisch():
    z = Netz(); K = [(-24, .7, 2.6, .5), (-19, 1.6, 2.2, .4), (-12, 4.6, 5.4, .2), (-3, 8.2, 9., 0), (5, 9.4, 10.2, 0), (11, 9., 9.2, .4), (15, 7.8, 6.8, 2.), (17.5, 6., 4., 4.), (18.6, 4.4, 1.6, 5.4)]; kk = np.array(K); ys = np.linspace(-24, 18.6, 54); RN = lambda y, a: rnd3((y * .3, math.cos(a) * 3, math.sin(a) * 3), 1.)
    loft(z, [(y, *[np.interp(y, kk[:, 0], kk[:, i]) for i in (1, 2, 3)]) for y in ys], 44, lambda y, a: lerp(V(.05, .025, .06), V(.22, .04, .10), .5 + .5 * math.sin(y * 1.3 + 4 * math.sin(a * 2))), shape=lambda a: 1 + .035 * np.sin(a * 9)); v = z.v[-1]; z.e[-1][:, 0] = [2.0 if (hash((round(p[1] * 1.7), round(p[2] * 1.2), p[0] > 0)) % 13 == 0) else .0 for p in v]
    J = [(1, 7.6, 2.4, -7.4), (8, 8.8, 2.4, -8.6), (14, 8.4, 2., -8.), (19, 6.8, 1.6, -6.2), (22, 3.4, 1., -5.)]; jj = np.array(J); loft(z, [(y, *[np.interp(y, jj[:, 0], jj[:, i]) for i in (1, 2, 3)]) for y in np.linspace(1, 22, 20)], 26, lambda y, a: V(.10, .03, .06))
    z.blob(V(0, 11.5, -2.2), 5.6, 3, V(.9, .08, .05), V(0,0,0), 0., amp=.2, e=.9, squash=(1.15, .9, .8))
    for i in range(30): a = lerp(-.25, math.pi + .25, i / 29); p = V(math.cos(a) * 7.6, 13.5 + 7.2 * max(0, math.sin(a)), -5.4 + .5 * math.sin(a)); z.crystal(p, norm(V(-math.cos(a) * .25, -.15, 1)), u(2.6, 6.4) * (.6 + .4 * math.sin(max(a, 0) % 3.14)), .36, 6, V(.75, .7, .62), 0., tip=.95, e=(.0, .25)); p = V(math.cos(a) * 6.8, 11.8 + 6. * max(0, math.sin(a)), 3.4 + 1.2 * math.sin(a)); z.crystal(p, norm(V(-math.cos(a) * .15, -.1, -1)), u(1.8, 4.4), .3, 6, V(.75, .7, .62), 0., tip=.95)
    z.tube(bez(V(0, 9, 8.6), V(0, 14, 27), V(0, 31, 17), 22), np.linspace(.62, .16, 22), 8, V(.14, .04, .08), V(0,0,0), 0.); z.blob(V(0, 31.4, 15.2), 2.1, 4, V(1, .55, .2), V(0,0,0), 0., amp=.1, e=6.)
    for i in range(12): a = i * .52; z.tube(bez(V(0, 31.4, 14), V(math.cos(a) * 1.8, 31.4 + math.sin(a) * 1.8, 10), V(math.cos(a) * 1.1, 31.4 + math.sin(a) * 1.1, 7), 6), .08, 3, V(1, .3, .15), V(0,0,0), 0., e=np.linspace(2, .3, 6))
    for s in (-1, 1):
        z.blob(V(s*6.9, 12., 5.4), 1.35, 3, V(1, .8, .4), V(0,0,0), 0., amp=0, e=1.8); z.blob(V(s*7.6, 12.8, 5.5), .7, 2, V(0, 0, 0), V(0,0,0), 0., amp=0); flosse(z, (s*8.6, 0, -2), (s*18, -7, -5), 7.5, .5, V(.2, .04, .10), 1.5, 3); 
    flosse(z, (0, -7, 6.5), (0, -14, 17), 8, .5, V(.2, .04, .10), 0, 2); flosse(z, (0, -23, 1), (0, -33, 11), 7, .4, V(.3, .05, .12), 0, 0); flosse(z, (0, -23, 0), (0, -32, -9), 7, .4, V(.3, .05, .12), 0, 0); return z

def narwal():
    z = Netz(); K = [(-9, .25, .3, .1), (-7, .7, .85, .1), (-3, 1.5, 1.6, 0), (1, 1.95, 1.9, 0), (4.5, 1.75, 1.7, .05), (6.6, 1.25, 1.25, .1), (7.8, .6, .65, .0), (8.2, .1, .15, 0)]; kk = np.array(K); ys = np.linspace(-9, 8.2, 36)
    loft(z, [(y, *[np.interp(y, kk[:, 0], kk[:, i]) for i in (1, 2, 3)]) for y in ys], 24, lambda y, a: lerp(lerp(V(.12, .15, .42), V(.6, .68, .95), ss(.1, -.6, math.sin(a))), V(.75, .82, 1), .8 * (rnd3((y * 1.3, math.cos(a) * 2, math.sin(a) * 2), 1.) > .22)), e=.03)
    n = 40; t = np.linspace(0, 1, n); z.tube(np.stack([.05 * np.sin(t * 60) * (1 - t), 8 + 9 * t, .1 + .25 * t], -1), .24 * (1 - t) + .015, 7, lerp(V(.8, .8, .95), V(.6, .75, 1), t[:, None]), V(0,0,0), 0., e=.3 + 1.6 * (np.sin(t * 60) > .3) + t * 1.5)
    for s in (-1, 1): flosse(z, (s*1.6, 3, -.8), (s*4.2, 1, -2.2), 1.8, .2, V(.12, .15, .42), .4, 1.); flosse(z, (s*.15, -8.4, .2), (s*3.2, -10, .4), 1.9, .15, V(.12, .15, .42), .3, .8); z.blob(V(s*1.38, 6.2, .3), .14, 1, V(.8, .9, 1), V(0,0,0), 0., amp=0, e=2.)
    return z

G2 = {
 "baum2": lambda: [bau(f"T{i+4}_{q}", f(q), i*22, dist=3) for i, f in enumerate((glasweide, ahornbaum, raucher, fontaene)) for q in range(3)],
 "klein2": lambda: [bau(f"M{i+4}_{q}", f(q), i*22, dist=2) for i, f in enumerate((gloeckchen, lampion, roehren, frostfarn)) for q in range(3)] + [bau(f"S{i}_{q}", klein2(q, i), i*22, dist=1.5) for i in range(4, 8) for q in range(3)],
 "luft2": lambda: [bau(f"A{i}_{q}", luft2(q, i), i*60, dist=8, boden=False) for i in range(4, 8) for q in range(3)],
 "bau2": lambda: [(lambda r: (KOL2.__setitem__(i, r[1]), bau(f"L{i+4}_0", r[0], i*200, dist=9)))(f()) for i, f in enumerate((glasgarten, weltenbaum, gerippe, schiff))] + [json.dump([[[float(x) for x in k] for k in KOL2[i]] for i in range(4)], open(os.path.join(ROOT, "data", "kollision2.json"), "w"))],
 "tier2": lambda: [bau(n, f(), i*90, dist=5, boden=False) for i, (n, f) in enumerate((("kranich", kranich), ("phoenix", phoenix), ("anglerfisch", anglerfisch), ("narwal", narwal)))],
}
if __name__ == "__main__": los(G2)
