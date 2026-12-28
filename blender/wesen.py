# Alle Gewaechse, Steine, Bauwerke und Tiere der vier Wahrheiten.
# Aufruf: bash blender/wesen.sh [gruppe ...]      Gruppen: klein baum luft bau tier
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
import json
R = random.Random(3)
def u(a, b): return R.uniform(a, b)
SNOW, ICE, DEEPICE = V(.86, .93, 1), V(.34, .66, .9), V(.08, .28, .55)
BARK, MOSS, PINK, ROSE, CREAM = V(.10, .055, .04), V(.16, .3, .06), V(.95, .42, .55), V(.85, .16, .3), V(1, .82, .74)
ASH, OBS, FIRE = V(.035, .03, .032), V(.012, .011, .015), V(1, .26, .03)
ABYSS, TEAL, VIOL, MAG = V(.05, .09, .2), V(.05, .75, .72), V(.36, .13, .75), V(.9, .15, .6)

def bez(p0, p1, p2, n):
    t = np.linspace(0, 1, n)[:, None]; return (1-t)**2 * p0 + 2*t*(1-t) * p1 + t*t * p2

# ---------------------------------------------------------------- Baeume
def fichte(q):
    z = Netz(); H = 17; z.tube([(0,0,-.6), (.1,0,H*.5), (0,.05,H)], [.42,.25,.03], [7,5,3][q], BARK*1.3, V(0,0,0), 0.)
    tiers, seg = [19, 13, 7][q], [5, 4, 2][q]
    for i in range(tiers):
        t = i / (tiers - 1); h = lerp(2.0, H - .4, t**.92); r = 4.5 * (1 - t)**.85 + .35; m = [11, 8, 5][q] if t < .8 else 5
        for j in range(m):
            a = j / m * 6.283 + i * 1.7 + u(-.2, .2); d = V(math.cos(a), math.sin(a), 0); w = V(-d[1], d[0], 0); L = r * u(.82, 1.12); vs, col = [], []
            for k in range(seg + 1):
                s = k / seg; p = d * L * s + UP * (h + .35 * L * s * .3 - .62 * L * s**1.7); b = L * .3 * math.sin(min(1, s * 1.25 + .12) * math.pi)**.7 * (1 - s * .25) + .02
                n = u(-.05, .05)
                vs += [p - w * b - UP * b * (.55 + n), p + UP * .05, p + w * b - UP * b * (.55 - n)]; g = lerp(V(.02, .09, .1), V(.05, .17, .17), s); col += [g, lerp(g, SNOW, .92), lerp(g, SNOW, .25)]
            f = [q_ for k in range(seg) for q_ in ((k*3, k*3+1, k*3+4, k*3+3), (k*3+1, k*3+2, k*3+5, k*3+4))]
            z.add(vs, f, np.array(col), V(0, 0, h), .15 + .7 * t, art=.12)
    return z

def geaest(z, p, d, L, r, lvl, maxl, q, ends, b, curl, col, up=.2, sides=(9, 6, 5, 4), kids=(4, 3, 3), e=0.):
    n = [7, 5, 4, 3][min(lvl, 3)] if q == 0 else [5, 4, 3, 2][min(lvl, 3)] if q == 1 else 3
    pts, dd = [p], d
    for i in range(n - 1):
        dd = norm(dd + V(u(-curl, curl), u(-curl, curl), u(-curl, curl) * .5) + UP * up * .3); pts.append(pts[-1] + dd * L / (n - 1))
    pts = np.array(pts); rr = np.linspace(r, r * .52, n)
    if lvl == 0: rr = rr + r * .9 * np.exp(-np.linspace(0, 7, n))
    z.tube(pts, rr, max(3, sides[min(lvl, 3)] - q * 2), col, pts[0], b, art=.02 * lvl, e=e)
    if lvl >= maxl: ends.append((pts[-1], dd, b + .1)); return
    k = kids[min(lvl, len(kids) - 1)]; a0 = u(0, 6.28)
    for i in range(k):
        t = lerp(.55, 1, (i + 1) / k); j = t * (n - 1); i0 = min(int(j), n - 2); s = pts[i0] + (pts[i0+1] - pts[i0]) * (j - i0)
        U, W, D = frame(dd); a = a0 + i * 6.283 / k + u(-.4, .4); sp = u(.65, 1.05); nd = norm(D * math.cos(sp) + (U * math.cos(a) + W * math.sin(a)) * math.sin(sp) + UP * up)
        geaest(z, s, nd, L * u(.6, .82), r * .52, lvl + 1, maxl, q, ends, b + .17, curl, col, up, sides, kids, e)

def wurzeln(z, r, n, col, q):
    for i in range(n):
        a = i / n * 6.28 + u(-.3, .3); d = V(math.cos(a), math.sin(a), 0); z.tube(bez(UP * r * 1.3 + d * r * .4, d * r * 2.2 + UP * .3, d * r * 5 - UP * .6, 5 - q), np.linspace(r * .5, r * .12, 5 - q), 5 - q, col, V(0,0,0), .02)

def bluetenbaum(q, H=6.2, seed=5):
    R.seed(seed); z = Netz(); ends = []; geaest(z, V(0,0,-.4), norm(V(.18, .05, 1)), H, .62, 0, 2, q, ends, 0., .28, BARK, .22); wurzeln(z, .62, 7, BARK, q)
    m, size = [(135, .72), (46, 1.15), (12, 2.1)][q]; mid = np.mean([e[0] for e in ends], 0)
    for p, d, b in ends:
        c = p + d * .5; rr = u(1.5, 2.25); n = norm(np.random.normal(0, 1, (m, 3))); n[:, 2] = np.abs(n[:, 2]) * 1.0 - .25; n = norm(n)
        pos = c + n * rr * np.random.uniform(.55, 1.05, (m, 1)) * V(1.2, 1.2, .75); hang = np.random.random(m) < .12; pos[hang, 2] -= np.random.uniform(.3, 1.6, hang.sum())
        t = ss(-1, 1, (pos[:, 2] - c[2]) / rr)[:, None]; col = lerp(ROSE * .75, lerp(PINK, CREAM, np.random.random((m, 1)) * .8), t) * lerp(.45, 1., ss(-2.5, 3, pos[:, 2] - mid[2]))[:, None]
        z.cards(pos, norm(n * .6 + norm(pos - mid) * .8 + UP * .3), size * np.random.uniform(.8, 1.3, m), col, p, b + .05 + np.random.random(m) * .2)
    return z

def glutbaum(q):
    R.seed(12); z = Netz(); ends = []; geaest(z, V(0,0,-.4), norm(V(-.2, .1, 1)), 6.6, .6, 0, 3, q, ends, 0., .55, ASH, .1, kids=(3, 3, 2)); wurzeln(z, .6, 6, ASH, q)
    m, size = [(13, .38), (6, .6), (2, 1.2)][q]
    for p, d, b in ends:
        pos = p + np.random.normal(0, .55, (m, 3)); t = np.random.random((m, 1))
        z.cards(pos, np.random.normal(0, 1, (m, 3)) + UP, size * np.random.uniform(.7, 1.4, m), lerp(V(.55, .03, .01), FIRE, t), p, b + .1 + np.random.random(m) * .15, e=lerp(.25, 1.7, t**2))
    return z

def schirm(z, c, h, r, q, lean, b0, col, glow):
    """Leuchtpilz: Stiel, gelappter Hut, Lamellen, Fransen."""
    n = [9, 6, 4][q]; S = [40, 22, 10][q]; top = c + V(lean[0], lean[1], h); path = bez(c - UP * .4, c + V(0, 0, h * .6), top, n); t = np.linspace(0, 1, n)
    z.tube(path, r * (.15 + .1 * np.exp(-t * 7) + .06 * t**4), [12, 8, 5][q], lerp(col * .7, V(.5, .6, .8), t[:, None]), c, b0, cap=False, e=.05 + .25 * t**3)
    prof = [(.0, .62), (.25, .6), (.5, .5), (.75, .3), (.93, .05), (1, -.18), (.97, -.25), (.86, -.12), (.5, .06), (.12, .1)]
    if q == 2: prof = [prof[i] for i in (0, 2, 4, 5, 8)]
    lob = u(4, 7) // 1; ph = u(0, 6); wob = lambda a, i: (1 + .07 * i * np.sin(a * lob + ph), -.09 * r * i * np.cos(a * lob * 1. + ph) * (i > .3))
    pa = np.array(prof) * r; k = np.linspace(0, 1, len(prof))[:, None]
    cc = np.array([lerp(col * 1.1, glow, ss(.2, .62, x)) if x < .62 else lerp(glow * .8, V(.3, .3, .6), ss(.62, 1, x)) for x in k[:, 0]]); e = np.interp(k[:, 0], [0, .35, .56, .62, .8, 1], [.02, .06, .9, 1.1, .55, .25])
    z.lathe(pa, S, cc, top - UP * .2, b0 + .22, c=top - UP * r * .1, wob=wob, e=e, art=.06)
    if q < 2:
        for i in range([26, 12][q]):                                            # Lamellen
            a = i / [26, 12][q] * 6.283; d = V(math.cos(a), math.sin(a), 0); b = top - UP * r * .1
            z.add([b + d*r*.14 + UP*r*.08, b + d*r*.9 - UP*r*.12, b + d*r*.8 - UP*r*.26, b + d*r*.16 - UP*r*.12], [(0, 1, 2, 3)], np.array([glow*.3, glow, glow, glow*.4]), top, b0 + .3, e=V(.1, .6, .5, .2), smooth=False)
        for i in range([22, 9][q]):                                             # Fransen
            a = u(0, 6.283); d = V(math.cos(a), math.sin(a), 0); L = u(.35, 1.25) * r; p = top - UP * r * .3 + d * r * u(.75, .97)
            z.tube([p, p - UP*L*.5 + d*.1, p - UP*L], [r*.012, r*.008, r*.02], 3, glow, p, b0 + .42 + u(0, .2), e=V(.3, .5, 2.), art=V(.1, .5, 1.))

def pilz(q):
    R.seed(4); z = Netz(); schirm(z, V(0,0,0), 10.5, 5.4, q, (1.2, .5), 0., ABYSS*1.6, TEAL)
    for i in range([5, 3, 2][q]):
        a = i * 2.4 + 1; d = V(math.cos(a), math.sin(a), 0) * u(2.2, 4.2); s = u(.22, .5); schirm(z, d, 10*s, 4.6*s, min(2, q+1), (d[0]*.25, d[1]*.25), .25 + .07*i, ABYSS*2, lerp(TEAL, VIOL*1.3, R.random()))
    return z

# ---------------------------------------------------------------- Mittleres
def kristalle(q):
    R.seed(9); z = Netz(); n = [15, 9, 4][q]
    for i in range(n):
        a = i * 2.4; k = i / n; d = norm(V(math.cos(a) * k * 1.1, math.sin(a) * k * 1.1, 1)); L = lerp(6.2, 1.2, k**.6) * u(.8, 1.15)
        z.crystal(V(math.cos(a), math.sin(a), 0) * k * 1.7 - UP * .5, d, L, L * u(.1, .15), 6, lerp(DEEPICE, ICE, u(.3, 1)), .1 + k * .6, e=(.5, .06), twist=u(0, 1))
    return z
def blume(q):
    R.seed(21); z = Netz()
    for s in range([4, 3, 1][q]):
        h = [3.6, 2.5, 1.7, 1.1][s]; a = s * 1.9; b = V(math.cos(a), math.sin(a), 0) * (s * .55); top = b + V(math.cos(a) * .5, math.sin(a) * .5, h); b0 = s * .12; Rr = h * .34
        z.tube(bez(b - UP * .2, b + UP * h * .6, top, 6 - q), np.linspace(.09, .05, 6 - q), 5 - q, MOSS, b, b0, art=np.linspace(0, .5, 6 - q))
        for row, (np_, op, sc) in enumerate(((8, .35, 1.), (7, .95, .82), (5, 1.35, .55))[:3 - q]):
            for i in range(np_):
                an = (i + row * .5) / np_ * 6.283; d = V(math.cos(an), math.sin(an), 0); w = V(-d[1], d[0], 0); N1 = 5 - q; vs, cc = [], []
                for k in range(N1 + 1):
                    t = k / N1; an2 = op + (t - .3) * -.55; p = top + (d * math.cos(an2) + UP * math.sin(an2)) * Rr * sc * t * 1.3; bw = Rr * sc * .42 * math.sin(math.pi * min(1, t * .82 + .1))**.8
                    vs += [p - w*bw + UP*bw*.3, p, p + w*bw + UP*bw*.3]; cc += [lerp(V(1, .6, .25), [V(.98, .3, .42), V(.75, .28, .9), V(1, .55, .3), V(.4, .45, 1)][s], ss(0, .45, t)) * lerp(1, .8, t)] * 3
                z.add(vs, [g for k in range(N1) for g in ((k*3, k*3+1, k*3+4, k*3+3), (k*3+1, k*3+2, k*3+5, k*3+4))], np.array(cc), top, b0 + .3 + row * .09 + i * .012, art=.45, e=np.repeat(np.linspace(.5, .08, N1+1), 3))
        z.blob(top + UP * .06, Rr * .2, 2 - min(q, 1), V(1, .75, .2), top, b0 + .5, amp=.1, e=1.1, art=.45)
        if q < 2:
            for i in range(4):
                an = i * 1.57 + s; d = V(math.cos(an), math.sin(an), 0); w = V(-d[1], d[0], 0); vs = []
                for k in range(5): t = k / 4; p = b + d * h * .45 * t + UP * h * (.42 * t - .4 * t*t); bw = h * .085 * math.sin(math.pi * (t * .9 + .08)); vs += [p - w*bw + UP*bw*.5, p, p + w*bw + UP*bw*.5]
                z.add(vs, [g for k in range(4) for g in ((k*3, k*3+1, k*3+4, k*3+3), (k*3+1, k*3+2, k*3+5, k*3+4))], MOSS * u(1, 1.6), b, b0 + .05, art=.15)
    return z
def basalt(q):
    R.seed(8); z = Netz(); r = .62
    for i in range(-4, 5):
        for j in range(-4, 5):
            x, y = r * 1.75 * (i + j * .5), r * 1.52 * j; d = math.hypot(x, y)
            if d > [3.9, 3.5, 2.6][q] or (q == 2 and (i + j) % 2): continue
            h = max(.4, 6.5 * math.exp(-(d / 2.3)**2) + u(-.5, 1.1)); a = np.arange(6) / 6 * 6.283 + .5236; ring = lambda k, zz: np.stack([x + r*k*np.cos(a), y + r*k*np.sin(a), np.full(6, zz)], -1); lean = V(x, y, 0) * .05
            v = np.vstack([ring(.96, -.6), ring(.96, h - .09) + lean, ring(.8, h) + lean]); f = [(k*6+m, k*6+(m+1) % 6, k*6+6+(m+1) % 6, k*6+6+m) for k in range(2) for m in range(6)] + [tuple(range(12, 18))]
            z.add(v, f, ASH * u(.8, 1.7), V(x, y, -.6), .1 + d * .16, e=np.repeat([1.5, 0, 0], 6), smooth=False)
    return z
def koralle(q):
    R.seed(31); z = Netz()
    def ast(p, d, L, r, l, b):
        n = 4 - min(q, 2); pts = [p]; dd = d
        for i in range(n - 1): dd = norm(dd + V(u(-.25, .25), u(-.25, .25), .12)); pts.append(pts[-1] + dd * L / (n - 1))
        last = l == 4 - q; t = np.linspace(0, 1, n)[:, None]; k = (l + t) / (5 - q)
        z.tube(pts, np.linspace(r, r * (.95 if last else .7), n), 6 - q, lerp(V(.35, .03, .22), V(1, .35, .45), k**1.5), p, b, e=(.02 + (1.5 if last else 0) * t[:, 0]**2), art=.05 * l)
        if not last:
            U, W, D = frame(dd); a = u(0, 6)
            for i in range(3 if l < 2 else 2): an = a + i * (2.09 if l < 2 else 3.14); ast(pts[-1], norm(D * .75 + (U * math.cos(an) + W * math.sin(an)) * .62 + UP * .15), L * u(.68, .85), r * .7, l + 1, b + .15)
    ast(V(0, 0, -.3), UP, 1.3, .3, 0, 0.); return z

# ---------------------------------------------------------------- Kleines
def fels(q, kind):
    z = Netz(); s = 3 - min(q, 2)
    if kind == 0: z.blob(V(0, 0, .3), 1.5, s, V(.2, .25, .32), V(0, 0, 0), .2, amp=.55, freq=1.1, seed=1, squash=(1.2, .9, .8), flat=True)
    if kind == 1:
        z.blob(V(0, 0, .25), 1.4, s, V(.23, .22, .19), V(0, 0, 0), .1, amp=.45, seed=5, squash=(1.2, 1, .7)); m = [90, 34, 10][q]; n = norm(np.random.normal(0, 1, (m, 3))); n[:, 2] = abs(n[:, 2]); n = norm(n)
        z.cards(n * V(1.6, 1.4, .95) + V(.5, .3, .1), n, [.42, .7, 1.2][q], lerp(MOSS * .6, V(.38, .5, .1), np.random.random((m, 1))), V(0, 0, 0), .3 + np.random.random(m) * .4)
    if kind == 2:
        R.seed(2)
        for i in range([9, 6, 3][q]): a = i * 2.4; k = i / 9; z.crystal(V(math.cos(a), math.sin(a), 0) * k * 1.4 - UP * .4, norm(V(math.cos(a) * .9 * k, math.sin(a) * .9 * k, 1)), u(1.2, 3.4) * (1.2 - k), u(.22, .42), 5, OBS, .1 + k * .5, tip=.7, e=(1.1, 0))
    if kind == 3:
        R.seed(6); z.blob(V(0, 0, .1), .9, s, V(.14, .05, .2), V(0, 0, 0), .05, squash=(1, 1, .55), e=.05)
        for i in range([42, 18, 8][q]):
            a = i * 2.4; k = math.sqrt(i / 42); d = V(math.cos(a), math.sin(a), 0); p = d * k * .75 + UP * .4; L = u(.7, 1.3); z.tube([p, p + UP * L * .6 + d * k * .35, p + UP * L + d * k * .8], [.07, .055, .075], 4 if q == 0 else 3, np.array([VIOL * .4, VIOL, MAG]), p, .15 + k * .5, e=V(.02, .15, 1.4), art=V(.05, .5, 1.))
    return z

# ---------------------------------------------------------------- In der Luft
def luft(q, kind):
    z = Netz(); R.seed(40 + kind)
    if kind == 0:
        z.crystal(V(0, 0, 0), norm(V(.12, .05, 1)), 34, 5.4, 7, ICE * .9, .0, both=True, e=(.7, .1))
        for i in range([22, 12, 5][q]): a = i * 2.4; L = u(2, 7); rr = u(8, 15); p = V(math.cos(a) * rr, math.sin(a) * rr, u(-7, 7)); z.crystal(p, norm(V(u(-.4, .4), u(-.4, .4), 1)), L, L * .16, 6, lerp(DEEPICE, ICE, u(.4, 1)), .3 + u(0, .5), both=True, e=(.6, .1), piv=V(0, 0, 0))
    if kind == 1:
        ns = lambda v: np.array([[x[0], x[1], (x[2] * .12 + .6 * rnd3(x, .13)) if x[2] > 0 else x[2] * (1.05 + .55 * rnd3(x * V(1, 1, 0), .33)) * (1 + .5 * abs(rnd3(x, .7)))] for x in v])
        z.blob(V(0, 0, 0), 14, 5 - q, V(.24, .19, .15), V(0, 0, -6), .0, amp=.25, freq=1.2, seed=4, fn=ns)
        v = z.v[-1]; g = ss(-1.2, .2, v[:, 2])[:, None]; z.c[-1] = lerp(z.c[-1], MOSS * 1.25, g)
        for i, (x, y, s, sd) in enumerate(((3, 4, 1., 5), (-6, -2, .75, 8), (4, -7, .6, 13))):
            z.merge(bluetenbaum(min(2, q + 1), seed=sd), rot(UP, i * 2.), V(x, y, .6), .3, .95, s)
        for a, w in ((2.2, 1.7), (5.2, 1.1)):
            d = V(math.cos(a), math.sin(a), 0); s_ = V(-d[1], d[0], 0); n = 14; vs, cc, uvs = [], [], []
            for k in range(n + 1): t = k / n; p = d * (12.6 + 2.6 * min(1, t * 3)**.6 * 1) + UP * (1.0 - 62 * t**1.35); b = w * (1 + t * 1.4); vs += [p - s_*b, p + s_*b]; uvs += [[0, t], [1, t]]
            z.add(vs, [(k*2, k*2+1, k*2+3, k*2+2) for k in range(n)], V(.75, .92, 1), d * 12.6, .75, art=2., uv=np.array(uvs))
        for i in range([18, 9, 0][q]): a = u(0, 6.28); r = u(4, 11); p = V(math.cos(a) * r, math.sin(a) * r, -12 + r * .7); z.tube([p, p - UP * u(2, 4), p - UP * u(5, 9) + V(u(-1, 1), u(-1, 1), 0)], [.16, .1, .03], 4, BARK, p, .6, art=V(0, .3, .8))
    if kind == 2:
        z.blob(V(0, 0, 0), 6.5, 4 - q, V(1, .3, .05), V(0, 0, 0), 0., amp=.25, e=2.2)
        for i in range([46, 26, 12][q]):
            n = norm(V(*np.random.normal(0, 1, 3))); s = u(2.4, 5.2) * (1, 1.2, 1.6)[q]; z.blob(n * u(7.2, 9.6), s, 2 - min(q, 1), ASH * u(.8, 1.6), V(0, 0, 0), .2 + u(0, .5), amp=.8, freq=1.5, seed=i, flat=True, squash=(1, .8, 1.1))
        for a, w in ((.6, 1.1), (3.4, .8)):
            d = V(math.cos(a), math.sin(a), 0); s_ = V(-d[1], d[0], 0); n = 12; vs, uvs = [], []
            for k in range(n + 1): t = k / n; p = d * 5 - UP * (5 + 60 * t); b = w * (1 - t * .5); vs += [p - s_*b, p + s_*b]; uvs += [[0, t], [1, t]]
            z.add(vs, [(k*2, k*2+1, k*2+3, k*2+2) for k in range(n)], FIRE, d * 5 - UP * 5, .8, art=2., uv=np.array(uvs), e=1.5)
    if kind == 3: z.merge(qualle(q), scale=9.)
    return z

def qualle(q, nah=False):              # nah: die eine Mutterqualle, unter die man fliegen kann
    z = Netz(); S = 160 if nah else [64, 32, 14][q]; R.seed(77)
    t = np.linspace(0, 1, 40 if nah else [18, 10, 6][q]); a = t * 1.72; prof = np.stack([np.sin(a) * (1 + .1 * t**6), np.cos(a) * .82], -1); inn = prof[::-1] * V(.93, .9) - V(0, .02); pr = np.vstack([prof, inn])
    k = np.concatenate([t, t[::-1]]); lob = lambda a_, i: (1 + .035 * np.cos(a_ * 16) * math.sin(math.pi * i)**2, 0)
    z.lathe(pr, S, np.array([lerp(VIOL * .8, TEAL, x**3) for x in k]), V(0, 0, .3), 0., wob=lob, e=.12 + 1.1 * k**7, art=4.)
    for i in range([30, 16, 6][q]):
        an = i / [30, 16, 6][q] * 6.283; d = V(math.cos(an), math.sin(an), 0); L = u(2.2, 4.6); n = 30 if nah else [10, 6, 4][q]; tt = np.linspace(0, 1, n)[:, None]
        z.tube(d * .97 * (1 - tt * .25) - UP * (.12 + L * tt) + .1 * np.sin(tt * 9 + i) * V(-d[1], d[0], 0), np.linspace(.016, .005, n), 7 if nah else 3, lerp(VIOL, TEAL, tt), d * .9, .4 + u(0, .2), e=.25 + .9 * tt[:, 0], art=4.)
    for i in range([7, 5, 3][q]):
        an = i * .9; d = V(math.cos(an), math.sin(an), 0); w = V(-d[1], d[0], 0); n = 90 if nah else [16, 9, 5][q]; vs, cc = [], []
        for k_ in range(n + 1): s = k_ / n; p = d * (.22 + .1 * math.sin(s * 7 + i)) + UP * (.35 - 3.1 * s); b = .24 * (1 - s)**.7 * (1 + .5 * math.sin(s * 40)); vs += [p - w*b, p + d * .07 * math.sin(s * 23), p + w*b]; cc += [MAG, VIOL, MAG]
        z.add(vs, [g for k_ in range(n) for g in ((k_*3, k_*3+1, k_*3+4, k_*3+3), (k_*3+1, k_*3+2, k_*3+5, k_*3+4))], np.array(cc), UP * .3, .3, e=.5, art=4.)
    z.blob(V(0, 0, .28), .3, 5 if nah else 3 - q, MAG, V(0, 0, .28), .2, amp=.5, freq=2, e=1.6, art=4.); return z

# ---------------------------------------------------------------- Bauwerke (Stein fuer Stein)
KOL = {}
def dom():
    """Eiskathedrale: Mittelschiff aus Spitzboegen, Strebepfeiler, Vierungsturm."""
    z = Netz(); K = []; R.seed(50); nx = 6; W, L, Hs = 11., 11., 24.
    def bogen(a, b, h, r, b0, n=13, col=ICE):
        m = (a + b) / 2 + UP * h; ax = norm(b - a)
        for s_, e_ in ((a, m), (b, m)):
            ctl = V(s_[0], s_[1], lerp(s_[2], m[2], .86)); p = bez(s_, ctl, m, n)
            for i in range(n - 1): c = (p[i] + p[i+1]) / 2; d = p[i+1] - p[i]; U, Wd, D = frame(d); z.box(c, (r, r * 1.35, np.linalg.norm(d) * 1.06), np.stack([U, Wd, D], 1), lerp(col, SNOW, u(0, .35)), c - UP * 7, b0 + i * .02 + u(0, .02), bev=r * .16, e=.03)
    def pfeiler(p, h, r, b0, spitze=True):
        K.append([p[0], p[1], r * 1.25]); n = max(3, int(h / 4))
        for i in range(n): z.crystal(p + UP * (h * i / n - (.6 if i == 0 else 0)), UP, h / n * 1.0 + .4, r * (1.18 if i == 0 else 1), 8, lerp(DEEPICE * 1.4, ICE, u(.3, 1)), b0 + .03 * i, tip=.06, e=(.05, .02), piv=p + UP * (h * i / n - 6), twist=.39)
        if spitze: z.crystal(p + UP * h, UP, h * .55, r * 1.05, 8, ICE, b0 + .03 * n, tip=.96, e=(.02, .7))
    for i in range(-nx, nx + 1):
        y = i * L; b = .08 + abs(i) * .045
        if i == 0: continue
        for s in (-1, 1):
            pfeiler(V(s * W, y, 0), Hs, 1.15, b, False); pfeiler(V(s * W * 2.05, y, 0), Hs * .62, .95, b + .05)
            a_ = V(s * W * 2.05, y, Hs * .55); e_ = V(s * W, y, Hs * .95); p = bez(a_, V(s * W * 1.75, y, Hs * .98), e_, 7)
            for k in range(6): c = (p[k] + p[k+1]) / 2; U, Wd, D = frame(p[k+1] - p[k]); z.box(c, (.7, .8, 3.1), np.stack([U, Wd, D], 1), ICE, c - UP * 5, b + .2 + k * .015, bev=.12)
        bogen(V(-W, y, Hs), V(W, y, Hs), 15, 1.0, b + .2)
        if i < nx and i != -1:
            for s in (-1, 1):
                bogen(V(s * W, y, Hs * .62), V(s * W, y + L, Hs * .62), 7.5, .6, b + .15, 7)
                for k in range(3):                                              # Glasscheiben
                    x = s * W; y0 = y + 1.4 + k * 2.8; hh = [17, 20.5, 17][k]; z.add([(x, y0, 3), (x, y0 + 2.5, 3), (x, y0 + 2.5, hh), (x, y0 + 1.25, hh + 1.6), (x, y0, hh)], [(0, 1, 2, 3, 4)], [V(.2, .75, 1), V(.55, .4, 1), V(.15, .95, .85)][(k + i) % 3], V(x, y0 + 1.2, 3), b + .3 + k * .03, e=.75, art=5., smooth=False)
            a_, b_ = V(0, y, Hs + 15), V(0, y + L, Hs + 15); c = (a_ + b_) / 2; z.box(c, (1.1, L, 1.1), np.eye(3), ICE, c - UP * 9, b + .4, bev=.2); 
            z.g = (5, (i + 6) / 12)
            for k in range(3): z.crystal(a_ + (b_ - a_) * k / 3 + UP * .5, UP, 3.6, .35, 5, SNOW, b + .45, tip=.9, e=(0, .6))
            z.g = (0, 0)
    for sx in (-1, 1):
        for sy in (-1, 1): pfeiler(V(sx * W, sy * W, 0), 40, 1.9, .1); bogen(V(sx * W, -W, Hs + 10), V(sx * W, W, Hs + 10), 9, 1.1, .35) if sy == 1 else bogen(V(-W, sx * W, Hs + 10), V(W, sx * W, Hs + 10), 9, 1.1, .35)
    for k in range(8): z.g = (1, k / 8); a = k * .7854; p = V(math.cos(a) * 9, math.sin(a) * 9, 46); q_ = V(0, 0, 122); d = q_ - p; z.crystal(p, d, np.linalg.norm(d), .95, 6, lerp(ICE, SNOW, .3), .5 + k * .02, tip=.3, e=(.05, .9), piv=p - UP * 30)
    for lv, (h, r) in enumerate(((52, 8.4), (66, 6.7), (80, 5.0), (94, 3.2))):
        for k in range(16): z.g = (2, (lv * 16 + k) / 64); a = k * .3927; c = V(math.cos(a) * r, math.sin(a) * r, h); z.box(c, (.7, r * .42, .9), rot(UP, a), SNOW, c - UP * 20, .62 + lv * .05 + k * .006, bev=.12, e=.1)
    z.g = (3, 0); z.crystal(V(0, 0, 58), UP, 30, 3.4, 6, V(.5, .9, 1), .8, both=True, e=(1.8, 1.8), piv=V(0, 0, 58))
    for i in range(26): z.g = (4, i / 26); a = i * .2417 + u(-.05, .05); r = u(78, 96); h = u(6, 26); p = V(math.cos(a) * r, math.sin(a) * r, -1); z.crystal(p, norm(V(math.cos(a) * .35, math.sin(a) * .35, 1)), h, h * .12, 6, lerp(DEEPICE, ICE, u(.3, 1)), .2 + u(0, .5), e=(.5, .05)); K.append([p[0], p[1], h * .12])
    return z, K

def pagode():
    z = Netz(); K = []; R.seed(51); RED, GOLD, ROOF, STONE = V(.55, .05, .035), V(1, .62, .18), V(.03, .16, .17), V(.4, .38, .34)
    def dach(c, r, h, b0, up=1.):
        S, n = 48, 8; vs, col = [], []
        for i in range(n + 1):
            t = i / n; rr = lerp(r, r * .34, t**.62); zz = h * t**1.7
            for j in range(S):
                a = j / S * 6.283 + .7854; m = max(abs(math.cos(a)), abs(math.sin(a))); k = 1 / m; cr = ss(1.12, 1.4142, k); vs.append(c + V(math.cos(a) * k * rr, math.sin(a) * k * rr, zz + cr**1.6 * r * .19 * (1 - t)**2.2 * up)); col.append(lerp(ROOF * (1.5 if j % 2 else .75), GOLD, .85 if i == 0 else 0))
        f = [(i*S+j, i*S+(j+1) % S, (i+1)*S+(j+1) % S, (i+1)*S+j) for i in range(n) for j in range(S)]; z.add(vs, f, np.array(col), c + UP * 14, b0)
        lo = [v - UP * r * .05 for v in vs[:S]]; ce = [c + V((v - c)[0] * .55, (v - c)[1] * .55, -r * .06) for v in vs[:S]]; z.add(lo + vs[:S] + ce, [(j, (j+1) % S, S+(j+1) % S, S+j) for j in range(S)] + [(2*S+j, 2*S+(j+1) % S, (j+1) % S, j) for j in range(S)], np.vstack([np.tile(GOLD*.8, (2*S, 1)), np.tile(RED*.6, (S, 1))]), c + UP * 14, b0, smooth=False)
        for sx in (-1, 1):
            for sy in (-1, 1): p = c + V(sx * r * .97, sy * r * .97, r * .1); z.tube([p, p - UP * .9], .03, 4, GOLD, p, b0 + .05); g = z.g; z.g = (3, g[1]); z.blob(p - UP * 1.4, .55, 2, V(1, .5, .15), p, b0 + .06, amp=0, e=2.4, squash=(1, 1, 1.25), art=.3); z.g = g
    for i, (r, h) in enumerate(((44, 1.1), (37, 2.2), (30, 3.3))):                # Terrassen
        n = 32
        for k in range(n):
            a = (k + .5) / n * 6.283; c = V(math.cos(a) * r, math.sin(a) * r, h - 1.6); z.box(c, (7.6, r * 6.283 / n * 1.0, 3.2), rot(UP, a), STONE * u(.8, 1.15), c - UP * 6, .02 + i * .04 + u(0, .06), bev=.14)
    z.lathe([(0, 3.32), (28.5, 3.32)], 48, V(.5, .47, .4), V(0, 0, -4), .14, smooth=False)
    hz = 3.3; r = 17.
    for t in range(7):
        z.g = (1, t / 8); h = 9.2 * .9**t; b = .16 + t * .085; m = 5 if t < 3 else 4
        for s in range(4):
            Rm = rot(UP, s * 1.5708)
            for k in range(m):
                p = Rm @ V(lerp(-r, r, k / (m - 1)) * .78, r * .78, 0) + UP * hz; z.tube([p, p + UP * h * .8], .42 * .92**t, 9, RED, p - UP * 5, b + k * .008, cap=False)
                if t == 0: K.append([p[0], p[1], .8])
            if t > 0:
                for k in range(m - 1): x0 = lerp(-r, r, (k + .12) / (m - 1)) * .78; x1 = lerp(-r, r, (k + .88) / (m - 1)) * .78; q = [Rm @ V(x0, r * .76, h * .12) + UP * hz, Rm @ V(x1, r * .76, h * .12) + UP * hz, Rm @ V(x1, r * .76, h * .72) + UP * hz, Rm @ V(x0, r * .76, h * .72) + UP * hz]; z.add(q, [(0, 1, 2, 3)], V(1, .72, .38), (q[0] + q[1]) / 2, b + .05, e=.95, art=5., smooth=False)
            c = Rm @ V(0, r * .8, h * .82) + UP * hz; z.box(c, (r * 1.7, .7, .8), Rm, RED * .8, c + UP * 6, b + .03, bev=.08)
            c = Rm @ V(0, r * .86, .9) + UP * hz
            if t > 0: z.box(c, (r * 1.8, .16, .2), Rm, GOLD * .7, c, b + .05, bev=.03)
        dach(V(0, 0, hz + h * .84), r * 1.34, h * .5, b + .055); hz += h * 1.02
        z.box(V(0, 0, hz - .2), (r * 1.62, r * 1.62, .5), np.eye(3), RED * .5, V(0, 0, hz - 6), b + .07, bev=.1); r *= .835
    z.g = (1, 7 / 8); z.tube([(0, 0, hz - 1), (0, 0, hz + 15)], [.5, .08], 8, GOLD, V(0, 0, hz), .85, e=.2)
    for k in range(7): z.lathe([(1.7 - k * .17, 0), (1.85 - k * .18, .25), (1.7 - k * .17, .5)], 16, GOLD, V(0, 0, hz + 2), .86 + k * .012, c=V(0, 0, hz + 2 + k * 1.5), e=.25)
    z.blob(V(0, 0, hz + 15.5), .9, 2, GOLD, V(0, 0, hz + 15), .95, amp=0, e=2.5)
    for s in range(4):                                                          # Torii-Wege
        Rm = rot(UP, s * 1.5708)
        for k in range(5):
            z.g = (2, k / 8); y = 50 + k * 9.5; sc = 1 + .08 * k; b = .1 + k * .09
            for sx in (-1, 1): p = Rm @ V(sx * 4.2 * sc, y, -.6); z.tube([p, p + UP * 8.4 * sc + Rm @ V(-sx * .35, 0, 0)], .42, 10, RED, p, b); K.append([p[0], p[1], .7])
            c = Rm @ V(0, y, 6.3 * sc); z.box(c, (9.4 * sc, .5, .55), Rm, RED, c - UP * 6, b + .06, bev=.06)
            xs = np.linspace(-6.6, 6.6, 13) * sc; pts = [Rm @ V(x, y, 8.05 * sc + abs(x / 6.6 / sc)**2.4 * .9) for x in xs]
            for i in range(12): c = (pts[i] + pts[i+1]) / 2; d = pts[i+1] - pts[i]; A = norm(d); B = Rm @ V(0, 1, 0); z.box(c, (np.linalg.norm(d) * 1.03, 1.1, .75), np.stack([A, B, np.cross(A, B)], 1), lerp(V(.03, .03, .035), RED, .1), c - UP * 7, b + .07 + abs(i - 5.5) * .006, bev=.05)
    z.g = (0, 0)
    for i in range(8): a = (i + .5) * .7854; p = V(math.cos(a) * 47, math.sin(a) * 47, 0); z.merge(bluetenbaum(0 if i % 4 == 0 else 1, seed=60 + i), rot(UP, i), p, .3, .95, 1.5); K.append([p[0], p[1], 1.2])
    return z, K

def ring():
    """Zerbrochener Ring, in dem eine Sonne haengt."""
    z = Netz(); K = []; R.seed(52); Rr = 46; c0 = V(0, 0, 38); n = 56
    for i in range(n):
        z.g = (1, i / n); a = -1.5708 + (i + .5) / n * 6.283; t = abs(i + .5 - n / 2) / (n / 2); d = V(math.cos(a), 0, math.sin(a)); off = d * (0 if i not in (30, 31, 32, 40) else u(4, 12)) + V(0, u(-3, 3), 0) * (i in (30, 31, 32, 40)); c = c0 + d * Rr + off
        M_ = np.stack([d, V(0, 1, 0), np.cross(d, V(0, 1, 0))], 1); b = .1 + (1 - t) * .6; w = 6.283 * Rr / n
        z.box(c, (8.5, 9, w * .97), M_, ASH * u(.9, 1.7), c + d * 18 + V(0, u(-20, 20), 0), b, bev=.45); z.box(c - d * 3.4, (3.4, 6.2, w * .8), M_, OBS * 2, c, b + .04, bev=.3)
        for sy in (-1, 1): z.box(c + V(0, sy * 4.55, 0), (3.6, .25, w * .42), M_, FIRE, c, b + .12, bev=.08, e=2.0 * (R.random() < .8)); z.box(c + V(0, sy * 4.4, 0) + d * 3, (.6, .4, w * .9), M_, FIRE, c, b + .13, bev=.05, e=1.1)
    z.g = (3, 0); z.blob(c0, 13, 4, V(1, .35, .05), c0, .72, amp=.12, freq=2.4, e=3.2)
    for i in range(60): z.g = (4, i / 60); v = norm(V(*np.random.normal(0, 1, 3))); z.blob(c0 + v * u(15, 21), u(.6, 2.6), 1, ASH, c0, .75 + u(0, .15), amp=.8, seed=i, flat=True)
    for i in range(12):                                                         # Pfeiler im Kreis
        z.g = (0, 0); a = i / 12 * 6.283 + .26; p = V(math.cos(a) * 62, math.sin(a) * 62, 0); h = u(18, 34); m = 5; K.append([p[0], p[1], 3.0])
        for k in range(m): c = p + UP * (h * (k + .5) / m - .5); s = 4.6 * (1 - k * .09); z.box(c, (s, s, h / m * .98), rot(UP, a + k * .12), ASH * u(.9, 1.6), c - UP * 12, .15 + k * .06 + u(0, .05), bev=.3); z.box(c, (s * 1.02, s * .22, h / m * .6), rot(UP, a + k * .12), FIRE, c, .3 + k * .06, bev=.05, e=1.8)
        z.crystal(p + UP * h, UP, 7, 2., 4, OBS * 2, .55, tip=.95, twist=a, e=(1.2, 0))
        z.g = (5, i / 12); z.tube([p + UP * h * .82, (p + c0) / 2 + UP * 0, c0 + norm(p - c0) * 20], .22, 5, ASH * 2, p + UP * h * .8, .65) if i % 2 == 0 else None
    z.g = (0, 0)
    for i in range(40): a = i * 2.4; r = 12 + i * .95; c = V(math.cos(a) * r, math.sin(a) * r, -.25); z.box(c, (u(5, 8), u(5, 8), 1.), rot(UP, a), ASH * u(1, 2), c - UP * 4, u(.02, .2), bev=.12)
    return z, K

def nautilus():
    """Schneckenpalast: logarithmische Spirale, Kammer fuer Kammer."""
    z = Netz(); K = []; R.seed(53); turns = 2.75; n = 150; S = 40; g = .165; th = np.linspace(0, turns * 6.283, n); sc = 27 / math.exp(g * th[-1]); Cc = V(0, 0, 33)
    rad = sc * np.exp(g * th) ; a0 = -1.5708 - th[-1] - .25; PEARL, STR = V(.82, .74, .8), V(.5, .1, .28); seg = 5
    def ringp(i, k=1.):
        a = a0 + th[i]; d = V(math.cos(a), 0, math.sin(a)); r = rad[i] * .60 * k; c = Cc + d * rad[i] * 1.03; f = np.arange(S) / S * 6.283; rib = 1 + .045 * math.sin(i * 1.2566)
        return c + (np.cos(f)[:, None] * d + np.sin(f)[:, None] * V(0, 1.12, 0)) * r * rib, c
    for i in range(0, n - 1, seg):
        z.g = (1, i / n); e = min(n - 1, i + seg); rows = []; cols = []; em = []
        for k in range(i, e + 1):
            p, c = ringp(k); rows.append(p); f = np.arange(S) / S * 6.283; m = ss(.15, .75, .5 + .5 * np.sin(th[k] * 9 + 1.6 * np.sin(f * 2)) * np.clip(np.cos(f) * 1.4 + .3, 0, 1)); cols.append(lerp(PEARL, STR, m[:, None])); em.append(np.full(S, .05) + .5 * (k == i))
        m = len(rows); inn = [ringp(k, .93)[0] for k in range(i, e + 1)]; v = np.vstack(rows + inn); f = []
        for a in range(m - 1):
            for j in range(S): q = (a*S+j, a*S+(j+1) % S, (a+1)*S+(j+1) % S, (a+1)*S+j); f.append(q[::-1]); f.append(tuple(x + m*S for x in q))
        if e == n - 1: b = (m-1)*S; f += [(b+j, b+(j+1) % S, b+m*S+(j+1) % S, b+m*S+j)[::-1] for j in range(S)]
        z.add(v, f, np.vstack(cols + [np.tile(V(.55, .45, .85), (m*S, 1))]), ringp(i)[1], .05 + .75 * i / n, e=np.concatenate(em + [np.full(m*S, .55)]))
    p, c = ringp(n - 1); d = norm(np.cross(p[0] - c, p[S//4] - c))
    for i in range(14): z.g = (2, i / 14); a = i / 14 * 6.283; q = p[int(i / 14 * S)]; z.tube(bez(q, q - d * -9 + (q - c) * .3, q + d * 15 + (q - c) * .7 - UP * 3, 8), np.linspace(.8, .15, 8), 7, np.array([lerp(VIOL, MAG, t) for t in np.linspace(0, 1, 8)]), q, .82 + u(0, .08), e=np.linspace(.1, 1.3, 8), art=np.linspace(0, .7, 8))
    z.g = (0, 0)
    for i in range(16):
        a = i / 16 * 6.283 + .2; r = u(56, 72); p = V(math.cos(a) * r, math.sin(a) * r, 0)
        if i % 2: s = u(1.4, 2.6); t_ = Netz(); schirm(t_, V(0, 0, 0), 11, 5., 1, (0, 0), 0, ABYSS * 2, [TEAL, MAG, VIOL * 1.4][i % 3]); z.merge(t_, np.eye(3), p, .2 + u(0, .2), .95, s * .8); K.append([p[0], p[1], 1.4 * s])
        else: z.merge(koralle(1), rot(UP, a), p, .2, .8, u(4, 7))
    for i in range(7): z.g = (3, i / 7); a = i * .9 + .4; p = V(math.cos(a) * 40, math.sin(a) * 34, 0); q = V(math.cos(a + 1.1) * 40, math.sin(a + 1.1) * 34, 0); m = (p + q) / 2 + UP * u(16, 30); z.tube(bez(p, m, q, 16), 1 + .25 * np.sin(np.arange(16) * 1.9), 8, lerp(MAG * .5, PEARL, u(0, .6)), p, .15 + i * .04, e=.12)
    return z, K

# ---------------------------------------------------------------- Tiere (Laenge entlang +Y)
def loft(z, prof, S, colf, shape=None, e=0., art=0.):
    """prof: (y, Breite, Hoehe, z). art=0; Bewegung uebernimmt der Shader ueber die Lage."""
    vs, cc, em = [], [], []; a = np.arange(S) / S * 6.283
    for y, w, h, zz in prof:
        x_, z_ = np.cos(a), np.sin(a); s = shape(a) if shape else 1; vs.append(np.stack([w * x_ * s, np.full(S, y), zz + h * z_ * s], -1)); cc.append(np.array([colf(y, q) for q in a]))
    v = np.vstack(vs); n = len(prof); f = [(i*S+j, (i+1)*S+j, (i+1)*S+(j+1) % S, i*S+(j+1) % S)[::-1] for i in range(n-1) for j in range(S)]; f += [tuple(range(S))[::-1], tuple(range((n-1)*S, n*S))]
    z.add(v, f, np.vstack(cc), V(0, 0, 0), 0., e=e, art=art)
def flosse(z, root, tip, chord, thick, col, bend=0., sweep=0., n=9):
    vs = []; root, tip = np.asarray(root, float), np.asarray(tip, float); d = tip - root
    for i in range(n + 1): t = i / n; p = root + d * t + V(0, -sweep * t**1.8, bend * math.sin(t * math.pi)); c = chord * (1 - t)**.55 * (1 + .25 * math.sin(t * 3)) + .1; th = thick * (1 - t) + .05; vs += [p + V(0, c*.5, 0), p + V(0, .1*c, th), p - V(0, c*.5, 0), p + V(0, .1*c, -th)]
    z.add(vs, [(i*4+j, i*4+(j+1) % 4, i*4+4+(j+1) % 4, i*4+4+j) for i in range(n) for j in range(4)], col, V(0, 0, 0), 0.)
def wal():
    z = Netz(); K = [(-34, .6, .5, 1), (-31, 1.2, 1.4, 1), (-24, 2.2, 2.8, .7), (-15, 4.2, 4.8, .2), (-5, 6.4, 6.6, 0), (4, 7.6, 7.3, -.1), (12, 7.7, 7.0, -.3), (19, 6.6, 5.9, -.6), (25, 4.8, 4.2, -.9), (29, 2.8, 2.5, -1.1), (31.5, .8, .9, -1.2)]
    ys = np.linspace(-34, 31.5, 70); kk = np.array(K); pr = [(y, *[np.interp(y, kk[:, 0], np.convolve(np.pad(kk[:, i], 0), [1], 'same')) for i in (1, 2, 3)]) for y in ys]; pr = np.array(pr)
    for i in (1, 2, 3): pr[1:-1, i] = np.convolve(np.pad(pr[:, i], 3, mode="edge"), np.ones(7) / 7, "valid")[1:-1]
    def col(y, a):
        s = math.sin(a); g = .5 + .5 * math.sin(a * 34); base = lerp(V(.09, .16, .28), V(.8, .84, .86) * (.72 + .28 * g if y > -2 else 1), ss(-.18, -.5, s)); sp = rnd3((y * .35, a * 3, 1)); return lerp(base, V(.6, .75, .8), .6 * (sp > .35))
    loft(z, pr, 64, col)
    for s in (-1, 1):
        flosse(z, (s*6.4, 11, -3), (s*23, 1, -8), 6.5, .7, V(.12, .2, .33), 2., 5); flosse(z, (s*.6, -32, 1), (s*11.5, -38, 1.6), 6., .5, V(.1, .17, .3), .8, 3); z.blob(V(s*6.1, 20.5, -.2), .55, 2, V(.02, .02, .03), V(0,0,0), 0., amp=0); z.blob(V(s*6.35, 20.7, 0), .2, 1, V(1, .9, .6), V(0,0,0), 0., amp=0, e=3.)
    R.seed(70)                                                                  # Garten auf dem Ruecken
    top = lambda y: np.interp(y, pr[:, 0], pr[:, 2] + pr[:, 3])
    pos = []; 
    for i in range(1500): y = u(-20, 20); a = 1.5708 + random.gauss(0, .42); w, h, zz = [np.interp(y, pr[:, 0], pr[:, j]) for j in (1, 2, 3)]; pos.append(((w * math.cos(a), y, zz + h * math.sin(a) + u(-.1, .3)), (math.cos(a), 0, math.sin(a))))
    P_ = np.array([p[0] for p in pos]); N_ = np.array([p[1] for p in pos]); z.cards(P_, N_, 1.5, lerp(MOSS * .7, V(.45, .55, .12), np.random.random((1500, 1))), P_, .0)
    for i, (y, s) in enumerate(((13, .85), (7, 1.15), (1, .95), (-5, 1.2), (-11, .8), (-16, .55))): z.merge(bluetenbaum(1, seed=80 + i), rot(UP, i * 2.), V(u(-1.6, 1.6), y, top(y) - .5), 0, 0, s)
    for i in range(10): y = u(-15, 15); s = R.choice((-1, 1)); w, h, zz = [np.interp(y, pr[:, 0], pr[:, j]) for j in (1, 2, 3)]; p = V(s * w * .93, y, zz + h * .35); L = u(3, 8); z.tube([p, p - UP * L * .5 + V(s * .5, 0, 0), p - UP * L], [.12, .08, .05], 4, MOSS * 1.6, p, 0.)
    return z
def manta():
    z = Netz(); S, n = 26, 44; vs, cc, em = [], [], []
    for i in range(n + 1):
        x = (i / n * 2 - 1); ax = abs(x); front = 3.4 - 2.6 * ax**1.4 - 3.0 * ax**5; back = -2.6 + 1.2 * ax**1.1 - 2.6 * ax**6 * 0 - .9 * ax**3; th = .95 * (1 - ax**.7) + .05
        for j in range(S): a = j / S * 6.283; y = lerp(back, front, .5 + .5 * math.cos(a)); zz = th * math.sin(a) * (.6 + .4 * math.cos(a)); vs.append((x * 7.5, y, zz)); t = ss(-.2, .3, math.sin(a)); cc.append(lerp(V(.8, .95, 1), V(.05, .16, .34), t)); em.append(.1 + 1.6 * (abs(math.sin(x * 14) * math.cos(y * 1.6)) > .93) * t + .7 * ax**6)
    z.add(vs, [(i*S+j, i*S+(j+1) % S, (i+1)*S+(j+1) % S, (i+1)*S+j) for i in range(n) for j in range(S)], np.array(cc), V(0,0,0), 0., e=np.array(em))
    for s in (-1, 1): z.tube(bez(V(s*1., 3., 0), V(s*1.4, 4.4, .1), V(s*.8, 5.2, -.3), 6), np.linspace(.32, .1, 6), 6, V(.05, .16, .34), V(0,0,0), 0.)
    z.tube([(0, y, .15) for y in np.linspace(-2.2, -13, 14)], np.linspace(.16, .02, 14), 5, V(.3, .7, .9), V(0,0,0), 0., e=np.linspace(0, 2, 14)); return z
def drache():
    """Gerade gebaut (Y von 0 = Kopfansatz bis -180), der Shader legt ihn auf seine Flugbahn."""
    z = Netz(); n = 220; ys = np.linspace(0, -180, n); t = np.linspace(0, 1, n); r = 3.9 * (np.minimum(1, .62 + t * 5) * (1 - t)**.55) + .05
    def col(y, a): s = math.sin(a); k = .5 + .5 * math.sin(y * 3.1 + 2.2 * abs(math.sin(a * 6))); return lerp(V(.05, .02, .02) * (1 + k), V(.75, .2, .04), ss(-.45, -.8, s))
    loft(z, [(y, q, q * 1.1, 0) for y, q in zip(ys, r)], 22, col, e=0.); y_all = z.v[-1][:, 1]; a_all = np.tile(np.arange(22) / 22 * 6.283, n); z.e[-1][:, 0] = 1.5 * (np.abs(np.sin(y_all * 1.55 + 2.2 * np.abs(np.sin(a_all * 6)))) < .1) + 1.0 * (np.sin(a_all) < -.8)
    for i in range(1, 150):
        y = -i * 1.18; q = np.interp(-y / 180, t, r); h = q * .95 + .35; z.add([(0, y + .7, q * 1.0), (-.22 * q * .5, y, q * 1.0), (.22 * q * .5, y, q * 1.0), (0, y - 1.3 - h * .3, q + h)], [(0, 2, 3), (2, 1, 3), (1, 0, 3)], np.array([ASH*2, ASH*2, ASH*2, FIRE]), V(0,0,0), 0., e=V(0, 0, 0, 1.8), smooth=False)
    K = [(-1, 2.6, 2.8, .0), (1, 3.5, 3.2, .3), (3, 3.7, 3.0, .5), (5.5, 2.9, 2.0, .3), (8, 2.1, 1.35, .1), (10.5, 1.75, 1.1, .05), (12, 1.2, .8, 0), (12.6, .4, .3, 0)]; kk = np.array(K); yy = np.linspace(-1, 12.6, 26)
    loft(z, [(y, *[np.interp(y, kk[:, 0], kk[:, i]) for i in (1, 2, 3)]) for y in yy], 20, lambda y, a: lerp(ASH * 1.6, V(.5, .1, .03), ss(.2, -.6, math.sin(a))))
    J = [(0, 2.2, .8, -2.2), (4, 1.9, .7, -2.9), (8, 1.35, .5, -3.5), (10.6, .7, .3, -3.7)]; jj = np.array(J); loft(z, [(y, *[np.interp(y, jj[:, 0], jj[:, i]) for i in (1, 2, 3)]) for y in np.linspace(0, 10.6, 12)], 12, lambda y, a: ASH * 1.8)
    for s in (-1, 1):
        z.blob(V(s*2.5, 5.2, 1.5), .62, 2, V(1, .75, .2), V(0,0,0), 0., amp=0, e=6.); z.tube(bez(V(s*1.7, 1.2, 2.8), V(s*3.5, -4, 8.5), V(s*2.6, -12, 8.2), 12), np.linspace(.75, .06, 12), 8, lerp(ASH*2, V(.8, .5, .3), np.linspace(0, 1, 12)[:, None]), V(0,0,0), 0.)
        z.tube(bez(V(s*1.3, 11, .1), V(s*9, 8, 1), V(s*7, -16, -2), 16), np.linspace(.2, .04, 16), 5, FIRE, V(0,0,0), 0., e=np.linspace(.3, 2.2, 16))
        for i in range(7): z.crystal(V(s*(1.7 - i*.12), 5 + i*.95, -.9), V(0, .1, -1), .95, .17, 5, V(.9, .85, .7), 0., tip=.9)
        for i in range(12): a = u(-.3, 1.3); p = V(s * 3.2 * math.cos(a), -1 + u(-1, 1.5), 3 * math.sin(a)); z.tube(bez(p, p + V(s*2, -4, 1.5), p + V(s*2.6, -u(7, 12), u(-1, 2)), 5), np.linspace(.35, .03, 5), 4, np.array([ASH, V(.3,.05,.02), FIRE, FIRE, FIRE]), V(0,0,0), 0., e=np.linspace(0, 2, 5))
    z.blob(V(0, 3.5, -1.4), 1.3, 2, FIRE, V(0,0,0), 0., amp=.1, e=4., squash=(1, 2.2, .5)); return z

G = {
 "baum": lambda: [bau(f"T{i}_{q}", f(q), i*22 + q*0, dist=3) for i, f in enumerate((fichte, bluetenbaum, glutbaum, pilz)) for q in range(3)],
 "klein": lambda: [bau(f"M{i}_{q}", f(q), i*22, dist=2) for i, f in enumerate((kristalle, blume, basalt, koralle)) for q in range(3)] + [bau(f"S{i}_{q}", fels(q, i), i*22, dist=1.5) for i in range(4) for q in range(3)],
 "luft": lambda: [bau(f"A{i}_{q}", luft(q, i), i*60, dist=8, boden=False) for i in range(4) for q in range(3)],
 "bau": lambda: [(lambda r: (KOL.__setitem__(i, r[1]), bau(f"L{i}_0", r[0], i*200, dist=9)))(f()) for i, f in enumerate((dom, pagode, ring, nautilus))] + [json.dump([KOL[i] for i in range(4)], open(os.path.join(ROOT, "data", "kollision.json"), "w"))],
 "tier": lambda: [bau(n, f(), i*90, dist=5, boden=False) for i, (n, f) in enumerate((("manta", manta), ("wal", wal), ("drache", drache), ("qualle", lambda: qualle(0, True))))],
}
def los(G):
    g = sys.argv[sys.argv.index("--") + 1]; start(); G[g]()
    if "MARKEN" in os.environ: return
    for o in bpy.context.scene.objects: o.hide_render = False
    os.makedirs(os.path.join(ROOT, "blender", "szenen"), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, "blender", "szenen", g + ".blend"), compress=True)
if __name__ == "__main__": los(G)
