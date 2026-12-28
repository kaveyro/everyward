# Prueft das Drehbuch des Rundflugs ohne Spiel: Tempo, Drehung, Abstand zu Boden und Bauwerken, wie nah die Tiere kommen.  python tests/flug.py [-v]
import json, struct, sys, os, numpy as np
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..'); D = json.load(open('data/rundflug.json', encoding='utf8')); A = json.load(open('data/galerie/ansichten.json')); S = json.load(open('data/galerie/saal.json')); TK = D['takt']; V = D['schwelle']
B = {b['k']: b for b in S['bilder'] + S['staffelei']}; H = [np.fromfile(f'data/{n}.bin', np.float32).reshape(2048, 2048, 4) for n in ('hoehe', 'hoehe2')]
def grund(x, z, w):
    f = H[w // 4 if w < 8 else 0][int(np.floor(z)) % 2048, int(np.floor(x)) % 2048]; return max(float(f[w % 4]) if w < 8 else float(f.mean() * .32 + 3), 0)
def bas(y, p): cy, sy, cp, sp = np.cos(y), np.sin(y), np.cos(p), np.sin(p); return np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
def blick(o, z): d = np.subtract(z, o).astype(float); return np.arctan2(-d[0], -d[2]), np.arctan2(d[1], np.hypot(d[0], d[2]))
def ansicht(k): a = A[k]; h = {'w': 2.24, 'b': 1.4, 't': 1.4, 'o': 9.84, 'i': 4.74}[k[0]]; f = bas(a['gier'], a['neig']) @ [0, 0, -1]; return np.array(a['p']) + f * h * .5 / np.tan(np.radians(a['sicht'] / 2)), a['gier'], a['neig'], f
def saalbild(k):
    if k == 'oben': return np.array([0, 8.69, 0]), np.array([0, -1., 0])
    if k == 'innen': return np.array([0, .004, 0]), np.array([0, 1., 0])
    return np.array(B[k]['p']), np.array(B[k]['n'])
def spline(t, y, v0, v1):      # zweimal stetig ableitbar, feste Geschwindigkeit an den Enden
    n = len(t); M = np.zeros((n, n)); r = np.zeros(n); h = np.diff(t); s = np.diff(y) / h; M[0, 0] = M[-1, -1] = 1; r[0] = v0; r[-1] = v1
    for i in range(1, n - 1): M[i, i - 1] = h[i]; M[i, i] = 2 * (h[i] + h[i - 1]); M[i, i + 1] = h[i - 1]; r[i] = 3 * (h[i] * s[i - 1] + h[i - 1] * s[i])
    m = np.linalg.solve(M, r)
    def f(x): i = min(max(np.searchsorted(t, x, 'right') - 1, 0), n - 2); u = (x - t[i]) / h[i]; return y[i] * (1 + 2 * u) * (1 - u)**2 + m[i] * h[i] * u * (1 - u)**2 + y[i + 1] * u * u * (3 - 2 * u) + m[i + 1] * h[i] * u * u * (u - 1)
    return f
def punkte(w):
    b = open(f'data/netze/L{w}_0.netz', 'rb').read(); nv, ni = struct.unpack('<ii', b[:8]); v = np.frombuffer(b, np.float32, nv * 3, 8).reshape(-1, 3); i = np.frombuffer(b, np.int32, ni, len(b) - ni * 4).reshape(-1, 3); t = v[i]; r = np.random.default_rng(0); a = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1); k = r.choice(len(t), 60000, p=a / a.sum()); u = r.random((60000, 2)); m = u.sum(1) > 1; u[m] = 1 - u[m]; q = t[k]
    q = q[:, 0] + u[:, :1] * (q[:, 1] - q[:, 0]) + u[:, 1:] * (q[:, 2] - q[:, 0]); d = [0, 0, 0, 0, -np.pi / 4, 0, -np.pi / 4, np.pi / 4][w]; q = q @ bas(d, 0).T; o = (0, -324) if w < 4 else (240, -240); return q + [o[0], 8.9, o[1]]
P = [punkte(w) for w in range(8)]
def tier(w, i, z, m):
    c, s = np.cos, np.sin
    if w == 2: u = z * .13; return np.array(m) + [c(u) * (165 + 40 * s(3 * u)), 92 + 30 * s(2 * u + .7) + 9 * s(7 * u), s(u) * (165 + 40 * s(3 * u)) + 20 * s(5 * u)]
    u, r, y = {0: (z * .085 + i * .13 + .2 * s(i * 5), 150 + 26 * s(i * 2.4), 78), 1: (z * .042 - .9, 165, 92), 3: (z * .02 + i * 2.3 + 3.6, 210 + i * 60, 128 + i * 18), 4: (z * .1 - (i + 1) // 2 * .055, 135, 62), 5: (z * .115, 150 + 25 * s(z * .13), 78 + 16 * s(z * .24)), 6: (-z * .035 + 2.4, 150, 58), 7: (z * .075 + i * .11 + .16 * s(i * 3.7), 112 + 30 * s(i * 2.1), 46)}[w]
    return np.array(m) + [c(u) * r, y, s(u) * r]
T0 = 0; alt = None
for n, a in enumerate(D['buch']):
    k = [[0, None, None]] if 0 else []; ws = a['raum'] == 'welt'; W = [list(x) for x in a['weg']]; t = [x[0] for x in W]; o = [np.array(x[1:4], float) for x in W]; g = [list(blick(x[1:4], x[4:7])) for x in W]; v0 = v1 = np.zeros(3)
    if alt is not None:
        if ws: p, gi, ne, f = ansicht(alt); t.insert(0, 0); o.insert(0, p); g.insert(0, [gi, ne]); v0 = f * V * TK
        else: p, no = saalbild(alt); t.insert(0, 0); o.insert(0, p); g.insert(0, list(blick([0, 0, 0], no)) if abs(no[1]) < .5 else [np.pi, np.pi / 2]); v0 = no * V * TK
    if ws and a.get('tor'):
        g[-1] = [g[-1][0] if a['tor'] != 'innen' else g[-2][0], 0 if a['tor'] != 'innen' else -np.pi / 2]; v1 = bas(*g[-1]) @ [0, 0, -1] * V * TK
    if not ws and a['bild']: p, no = saalbild(a['bild']); t.append(a['dauer']); o.append(p); g.append(list(blick([0, 0, 0], -no)) if abs(no[1]) < .5 else [np.pi, np.pi / 2]); v1 = -no * V * TK
    for i in range(1, len(g)): g[i][0] = g[i - 1][0] + (g[i][0] - g[i - 1][0] + np.pi) % (2 * np.pi) - np.pi
    t = np.array(t, float); o = np.array(o); g = np.array(g); F = [spline(t, o[:, c], v0[c], v1[c]) for c in range(3)] + [spline(t, g[:, c], 0, 0) for c in range(2)]
    print(f'--- Abschnitt {n} {a["raum"]} {a["dauer"]} Takte ab {T0 * TK:.0f} s'); m = {'v': 0, 'd': 0}; w = a.get('welt', 0)
    for x in np.arange(0, a['dauer'], .1):
        q = np.array([f(x) for f in F[:3]]); q2 = np.array([f(x + .02) for f in F[:3]]); v = np.linalg.norm(q2 - q) / .02 / TK; dg = np.degrees(np.hypot((F[3](x + .02) - F[3](x)) * np.cos(F[4](x)), F[4](x + .02) - F[4](x))) / .02 / TK; zeile = f'{x:5.1f} ({q[0]:7.1f},{q[1]:6.1f},{q[2]:7.1f}) v {v:5.1f} dreh {dg:4.0f}/s gier {np.degrees(F[3](x)):5.0f} neig {np.degrees(F[4](x)):4.0f}'; warn = ''
        if ws:
            for r in a['rufe']:
                if x >= r[0] and w != r[1]: w0 = w; w = r[1]; tw = x
            h = grund(q[0], q[2], w); zeile += f' Welt {w} Boden {q[1] - h:6.1f}'
            if q[1] - h < 3.5 and x > .5 and w < 8 and not (a.get('innen') and x > a['innen'] - .3): warn += ' TIEF'
            if w < 8 and q[1] < 200:
                d = np.linalg.norm(P[w] - q, axis=1).min(); zeile += f' Bau {d:5.1f}'
                if d < 4: warn += ' BAU'
            if str(w) in a['tiere']:
                m_ = a['tiere'][str(w)]; f = bas(F[3](x), F[4](x)); b = min(((np.linalg.norm(z_ := tier(w, i, m_[3] + x * TK, m_[:3]) - q), z_) for i in range([11, 1, 1, 2, 17, 1, 1, 9][w])), key=lambda e: e[0]); l = f.T @ b[1]; zeile += f' Tier {b[0]:4.0f} m bei {np.degrees(np.arctan2(l[0], -l[2])):4.0f}/{np.degrees(np.arctan2(l[1], np.hypot(l[0], l[2]))):3.0f}'
        else:
            for s_ in [(6.61, 2.74), (-2.74, 6.61), (-6.61, -2.74), (2.74, -6.61)]:
                if np.hypot(q[0] - s_[0], q[2] - s_[1]) < 1.7 and q[1] < 2.75: warn += ' STAFFELEI'
        if dg > 48: warn += ' DREHT'
        if v > 62 and q[1] < 150: warn += ' SCHNELL'
        if warn or '-v' in sys.argv and int(round(x * 10)) % 5 == 0: print(zeile + warn)
    T0 += a['dauer']; alt = a.get('tor') if ws else a['bild']
print(f'Dauer {T0 * TK:.0f} s')
