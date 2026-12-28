# Der Saal der Galerie: ein Achteck, jede Wand eine Himmelsrichtung. Licht in Cycles gebacken, Ausgabe data/galerie/saal.bin und saal.json.
# blender -b --python blender/galerie.py
import bpy, numpy as np, json, math, os, time
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); AUS = os.path.join(ROOT, "data", "galerie")
A, HW = 12.5, 6.2                       # halbe Weite, Wandhoehe
BREIT = 2 * A * math.tan(math.pi / 8); ECKE = A / math.cos(math.pi / 8)
WAND, HOLZTAFEL, GOLD, BODEN, DECKE, STUCK, HOLZ, LEDER = range(8)
ALBEDO = [None, (.055, .035, .026), (.75, .52, .22), (.20, .115, .06), (.80, .77, .70), (.78, .74, .66), (.12, .065, .035), (.09, .02, .025)]
WF = [(.115, .175, .235), (.36, .19, .20), (.24, .045, .035), (.035, .155, .165), (.20, .27, .22), (.40, .235, .075), (.085, .05, .075), (.055, .075, .21)]      # Wandfarben N O S W NO SO SW NW
RICHT = [(0, -1), (1, 0), (0, 1), (-1, 0)] + [(a * .70710678, b * .70710678) for a, b in ((1, -1), (1, 1), (-1, 1), (-1, -1))]
T = []                                  # Flaechen: Ort, Normale, uv, Dreiecke, Stoff, Welt
def netz(P, N, uv, stoff, welt=8, um=False):      # P: (m, n, 3)
    m, n = P.shape[:2]; i = np.arange(m * n).reshape(m, n); a, b, c, d = i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel(), i[:-1, 1:].ravel()
    F = np.concatenate([np.stack([a, b, c], 1), np.stack([a, c, d], 1)]); P = P.reshape(-1, 3).astype(float); N = np.broadcast_to(N, (m, n, 3)).reshape(-1, 3).astype(float); N = N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9)
    g = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); dreh = (g * N[F].mean(1)).sum(1) < 0; F[dreh] = F[dreh][:, ::-1]; T.append((P, N, np.asarray(uv, float).reshape(-1, 2), F, stoff, welt, (m, n)))
def V(x, z, y): return np.stack(np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float), np.asarray(z, float)), -1)      # Godot: x Ost, y hoch, z Sued
class Wand:
    def __init__(s, i): s.r = np.array(RICHT[i]); s.u = np.array([-s.r[1], s.r[0]]); s.i = i
    def ort(s, u, y, h): u, y, h = np.broadcast_arrays(*[np.asarray(q, float) for q in (u, y, h)]); return V(s.r[0] * (A - h) + s.u[0] * u, s.r[1] * (A - h) + s.u[1] * u, y)
    def ri(s, u, y, h): u, y, h = np.broadcast_arrays(*[np.asarray(q, float) for q in (u, y, h)]); return V(-s.r[0] * h + s.u[0] * u, -s.r[1] * h + s.u[1] * u, y)
def leiste(w, prof, stoff, seg=.2):     # Profil [(Hoehe, Tiefe)] die Wand entlang
    p = np.array(prof, float); d = np.gradient(p, axis=0); n = np.stack([-d[:, 1], d[:, 0]], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9; n[n[:, 1] < -.2] *= -1
    x = np.linspace(-.5, .5, int(BREIT / seg)); P = np.stack([w.ort(x * 2 * (A - h) * math.tan(math.pi / 8), y, h) for y, h in p]); N = np.stack([w.ri(np.zeros_like(x), a, b) for a, b in n]); l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    netz(P, N, np.stack(np.meshgrid(l, x * BREIT, indexing='ij')[::-1], -1), stoff, w.i)
def rahmen(ort, ri, cx, cy, b, h, dick):      # Vergolderrahmen, ort(u, y, tief), ri(u, y, tief)
    prof = np.array([(0, .010), (0, .040), (.05, .055), (.09, .050), (.13, .028), (.22, .020), (.34, .030), (.46, .075), (.60, .108), (.74, .112), (.84, .095), (.90, .070), (.94, .072), (1., .050), (1., .0)]); prof[:, 0] *= dick
    d = np.gradient(prof, axis=0); n2 = np.stack([-d[:, 1], d[:, 0]], 1); n2 /= np.linalg.norm(n2, axis=1, keepdims=True) + 1e-9; l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(prof, axis=0), axis=1))]; l /= l[-1]
    for (ax, ay), L, Q in (((1, 0), b, h), ((0, 1), h, b), ((-1, 0), b, h), ((0, -1), h, b)):
        ox, oy = ay, -ax; k = max(int(L / .13), 6); t = np.linspace(-.5, .5, k); P, N, U = [], [], []
        for (o, z), (no, nz), ll in zip(prof, n2, l): s = t * (L + 2 * o); e = Q / 2 + o; P.append(ort(cx + ax * s + ox * e, cy + ay * s + oy * e, z)); N.append(ri(np.full(k, ox * no), np.full(k, oy * no), np.full(k, nz))); U.append(np.stack([s, np.full(k, ll)], -1))
        netz(np.array(P), np.array(N), np.array(U), GOLD)
def kasten(M, a, b, stoff, seg=.3):     # Quader von a bis b, M: 3x4 (Godot)
    a, b = np.array(a, float), np.array(b, float); R, t = M[:, :3], M[:, 3]
    for ax in range(3):
        u, v = (ax + 1) % 3, (ax + 2) % 3
        for s in (0, 1):
            x, y = np.linspace(a[u], b[u], max(2, int((b[u] - a[u]) / seg) + 1)), np.linspace(a[v], b[v], max(2, int((b[v] - a[v]) / seg) + 1)); X, Y = np.meshgrid(x, y, indexing='ij'); P = np.zeros(X.shape + (3,)); P[..., u] = X; P[..., v] = Y; P[..., ax] = (a, b)[s][ax]; n = np.zeros(3); n[ax] = 2 * s - 1
            lang = X if b[u] - a[u] > b[v] - a[v] else Y; quer = Y if lang is X else X; netz(P @ R.T + t, R @ n, np.stack([lang, quer], -1), stoff)
def dreh(w): c, s = math.cos(w), math.sin(w); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], float)

BILDER = []                             # fuer das Spiel: Platz, Groesse, Blickrichtung
HANG = [("w", 0., 2.62, 3.36, 2.24), ("b", -3.42, 2.55, 2.10, 1.40), ("t", 3.42, 2.55, 2.10, 1.40)]
for i in range(8):
    w = Wand(i); x = np.linspace(-BREIT / 2, BREIT / 2, 66); y = np.linspace(.98, HW, 36); X, Y = np.meshgrid(x, y, indexing='ij'); netz(w.ort(X, Y, 0.), w.ri(0., 0., 1.), np.stack([X, Y], -1), WAND, i)
    y = np.linspace(.2, .9, 6); X, Y = np.meshgrid(x, y, indexing='ij'); netz(w.ort(X, Y, .03), w.ri(0., 0., 1.), np.stack([X, Y], -1), HOLZTAFEL, i)
    leiste(w, [(0, .09), (.15, .09), (.18, .075), (.20, .03)], HOLZTAFEL); leiste(w, [(.88, .03), (.90, .065), (.935, .085), (.965, .085), (.985, .05), (1.0, .0)], HOLZTAFEL)
    leiste(w, [(4.86, 0), (4.87, .022), (4.90, .03), (4.93, .022), (4.94, 0)], GOLD)
    leiste(w, [(5.55, 0), (5.56, .05), (5.62, .07), (5.66, .06), (5.70, .12), (5.80, .20), (5.92, .26), (5.96, .33), (6.06, .36), (6.10, .42), (6.20, .44), (6.22, .30)], STUCK); leiste(w, [(5.60, .068), (5.62, .082), (5.64, .068)], GOLD)
    for k, u, yy, b, h in HANG:
        rahmen(w.ort, w.ri, u, yy, b, h, .30 if k == "w" else .22); p = w.ort(u, yy, .018); BILDER.append({"k": f"{k}{i}", "p": p.tolist(), "n": w.ri(0., 0., 1.).tolist(), "b": b, "h": h})
        kasten(np.column_stack([np.column_stack([V(w.u[0], w.u[1], 0.), V(0, 0, 1.), V(-w.r[0], -w.r[1], 0.)]), w.ort(u, yy - h / 2 - (.30 if k == "w" else .22) - .16, 0.)]), (-.17, -.045, 0), (.17, .045, .012), GOLD, .1)      # Messingschild
    # Saeule in der Ecke rechts der Wand
    wi = math.atan2(w.r[1], w.r[0]) + math.pi / 8; c = np.array([math.cos(wi), math.sin(wi)]) * (ECKE - .12); f = np.linspace(-1.95, 1.95, 60) + wi + math.pi
    pr = [(0, .52), (.14, .52), (.18, .49), (.24, .51), (.30, .47), (.34, .40), (.42, .38)] + [(q, .38 - .035 * ((q - .42) / 4.5) ** 1.6) for q in np.linspace(.6, 4.9, 24)] + [(4.95, .37), (4.99, .40), (5.03, .37), (5.10, .37), (5.26, .42), (5.40, .53), (5.44, .56), (5.55, .56), (5.56, .50)]
    pr = np.array(pr); rill = np.array([1. if .5 < q < 4.92 else 0. for q, _ in pr]); C = 1 - .055 * np.outer(rill, np.abs(np.sin(f * 10)) ** .7); R_ = pr[:, 1:2] * C; P = V(c[0] + np.cos(f) * R_, c[1] + np.sin(f) * R_, pr[:, :1]); dr = np.gradient(pr[:, 1]) / np.gradient(pr[:, 0])
    dn = np.outer(rill, np.sign(np.sin(f * 10)) * np.cos(f * 10)) * .75; N = V(np.cos(f) + np.sin(f) * -dn, np.sin(f) + np.cos(f) * dn, -np.clip(dr, -3, 3)[:, None]); netz(P, N, np.stack(np.broadcast_arrays(f * .4, pr[:, :1]), -1), STUCK)
    for q, r0 in ((4.99, .402), (.30, .474)): t = np.linspace(0, math.tau, 9); P = V(c[0] + np.outer(r0 + .016 * np.cos(t), np.cos(f)), c[1] + np.outer(r0 + .016 * np.cos(t), np.sin(f)), (q + .02 * np.sin(t))[:, None]); netz(P, V(np.outer(np.cos(t), np.cos(f)), np.outer(np.cos(t), np.sin(f)), np.sin(t)[:, None]), np.zeros(P.shape[:2] + (2,)), GOLD)

def acht(f): return A / np.cos((f + math.pi / 8) % (math.pi / 4) - math.pi / 8)
f = np.linspace(0, math.tau, 193); RM = 2.45      # Boden um das Glasfenster
s = np.linspace(0, 1, 56)[:, None]; R_ = RM + (acht(f) - RM) * s; P = V(np.cos(f) * R_, np.sin(f) * R_, 0.); netz(P, (0, 1, 0), P[..., [0, 2]], BODEN)
def ring(r, y, prof, stoff, auf=1.):    # Profil [(dr, dy)]
    p = np.array(prof, float); d = np.gradient(p, axis=0); P = V(np.outer(r + p[:, 0], np.cos(f)), np.outer(r + p[:, 0], np.sin(f)), (y + p[:, 1])[:, None]); n = np.stack([-d[:, 1], d[:, 0]], 1) * auf; netz(P, V(np.outer(n[:, 0], np.cos(f)), np.outer(n[:, 0], np.sin(f)), n[:, 1][:, None]), np.stack(np.broadcast_arrays((f * r)[None, :], np.linspace(0, 1, len(p))[:, None]), -1), stoff)
ring(RM, 0., [(-.10, .004), (-.07, .016), (0, .020), (.07, .016), (.10, .003)], GOLD)
s = np.linspace(0, 1, 44); r1, r0 = 5.0, 1.      # Kuppel bis zum Deckenbild
R_ = np.array([(acht(f) - .36) * (1 - q) + r1 * q for q in np.sin(s * math.pi / 2) ** 1.15]); yy = 6.20 + 2.5 * (1 - np.cos(s * math.pi / 2)) ** .55 * 1.; P = V(np.cos(f) * R_, np.sin(f) * R_, yy[:, None]); dy, dr_ = np.gradient(yy)[:, None], np.gradient(R_, axis=0); netz(P, V(-np.cos(f) * dy, -np.sin(f) * dy, dr_), np.stack(np.broadcast_arrays((f / math.tau * 8)[None, :], s[:, None]), -1), DECKE)
ring(r1, float(yy[-1]), [(.30, .02), (.26, -.10), (.16, -.16), (.06, -.14), (.02, -.09), (-.04, -.10), (-.10, -.04), (-.12, .0)], GOLD, -1.)
DECKENBILD = {"k": "oben", "y": float(yy[-1]) - .01, "r": r1 - .08}; BODENBILD = {"k": "innen", "y": .004, "r": RM - .08}
STAFF = []
for j in range(4):                      # Staffeleien fuer eigene Bilder, dazwischen Baenke
    wi = math.pi / 8 + j * math.pi / 2; o = np.array([math.cos(wi) * 7.4, 0, math.sin(wi) * 7.4]); R = dreh(-wi - math.pi / 2); kipp = -.14; K = np.array([[1, 0, 0], [0, math.cos(kipp), math.sin(kipp)], [0, -math.sin(kipp), math.cos(kipp)]]).T      # Bild lehnt nach hinten
    M = np.column_stack([R @ K, o + R @ np.array([0, 0, 0])])
    for x0, x1 in ((-.62, -.05), (.62, .05)):
        Z = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1.]]); a = math.atan2(x1 - x0, 2.35); B = np.array([[math.cos(a), math.sin(a), 0], [-math.sin(a), math.cos(a), 0], [0, 0, 1]]); kasten(np.column_stack([R @ K @ B, o + R @ K @ np.array([x0, 0, 0])]), (-.03, 0, -.025), (.03, 2.42, .02), HOLZ)
    b = np.array([[1, 0, 0], [0, math.cos(.34), math.sin(.34)], [0, -math.sin(.34), math.cos(.34)]]).T; kasten(np.column_stack([R @ b, o + R @ np.array([0, 0, -1.08])]), (-.03, 0, -.02), (.03, 2.20, .02), HOLZ)      # Stuetze: Fuss hinten, Spitze am Kopf der Vorderbeine
    kasten(M, (-.115, 2.06, -.075), (.115, 2.17, .035), HOLZ); kasten(M, (-.135, 2.105, -.03), (.135, 2.125, -.01), GOLD, .1)      # Kopfstueck mit Bolzen
    kasten(np.column_stack([R, o]), (-.012, .47, -.90), (.012, .49, -.05), GOLD, .1)      # Kette gegen das Wegrutschen
    kasten(M, (-.70, .80, -.03), (.70, .86, .11), HOLZ); kasten(M, (-.42, .42, -.02), (.42, .47, .02), HOLZ); kasten(M, (-.10, 1.90, -.01), (.10, 2.0, .09), HOLZ)
    kasten(M, (-.765, .862, .022), (.765, 1.882, .050), LEDER + 1); p = M[:, :3] @ np.array([0, 1.372, .0515]) + M[:, 3]; STAFF.append({"k": f"e{j}", "p": p.tolist(), "n": (M[:, :3] @ np.array([0, 0, 1.])).tolist(), "b": 1.5, "h": 1.0})
    wi += math.pi / 4; o = np.array([math.cos(wi) * 6.6, 0, math.sin(wi) * 6.6]); M = np.column_stack([dreh(-wi - math.pi / 2), o])
    kasten(M, (-1.0, .36, -.29), (1.0, .41, .29), HOLZ, .2); X, Zz = np.meshgrid(np.linspace(-1, 1, 25), np.linspace(-1, 1, 13), indexing='ij'); q = np.clip(1 - np.abs(X) ** 14, 0, 1) ** .5 * np.clip(1 - np.abs(Zz) ** 6, 0, 1) ** .5; P = np.stack([X * .99, .41 + .10 * q, Zz * .28], -1); gx, gz = np.gradient(P[..., 1], axis=0) / np.gradient(P[..., 0], axis=0), np.gradient(P[..., 1], axis=1) / np.gradient(P[..., 2], axis=1); netz(P @ M[:, :3].T + o, np.stack([-gx, np.ones_like(gx), -gz], -1) @ M[:, :3].T, P[..., [0, 2]], LEDER)
    for x0 in (-.85, .79):
        for z0 in (-.24, .18): kasten(M, (x0, 0, z0), (x0 + .06, .36, z0 + .06), HOLZ)

# ------------------------------------------------------------------ Backen
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = int(os.environ.get("PROBEN", 768)); sc.cycles.max_bounces = 6; sc.cycles.diffuse_bounces = 5; sc.cycles.device = "CPU"
b2 = lambda p: np.stack([p[:, 0], -p[:, 2], p[:, 1]], 1)
P = np.concatenate([t[0] for t in T]); N = np.concatenate([t[1] for t in T]); U = np.concatenate([t[2] for t in T]); o = np.cumsum([0] + [len(t[0]) for t in T]); F = np.concatenate([t[3] + k for t, k in zip(T, o)]); S = np.concatenate([np.full(len(t[0]), t[4]) for t in T]); WE = np.concatenate([np.full(len(t[0]), t[5]) for t in T]); FM = np.concatenate([np.full(len(t[3]), t[4] * 10 + (t[5] if t[4] == WAND else 0)) for t in T])
me = bpy.data.meshes.new("saal"); Q = b2(P + N * .0015); me.from_pydata(Q.tolist(), [], F.tolist()); me.validate(); ob = bpy.data.objects.new("saal", me); sc.collection.objects.link(ob); schl = np.unique(FM); mi = {k: j for j, k in enumerate(schl)}
for k in schl:
    m = bpy.data.materials.new(str(k)); m.use_nodes = True; n = m.node_tree.nodes; n.clear(); d = n.new("ShaderNodeBsdfDiffuse"); s_ = int(k) // 10; d.inputs[0].default_value = (*(WF[int(k) % 10] if s_ == WAND else (.7, .66, .58) if s_ == 8 else ALBEDO[s_]), 1); a = n.new("ShaderNodeOutputMaterial"); m.node_tree.links.new(d.outputs[0], a.inputs[0]); me.materials.append(m)
me.polygons.foreach_set("material_index", np.array([mi[k] for k in FM], np.int32)); me.polygons.foreach_set("use_smooth", np.ones(len(F), bool)); me.normals_split_custom_set_from_vertices(b2(N).tolist())
def bild(e, u, v, c, em=0.):            # Bildflaechen, damit sie Licht schlucken oder abgeben
    m = bpy.data.materials.new("b"); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); d = nt.nodes.new("ShaderNodeEmission" if em else "ShaderNodeBsdfDiffuse"); d.inputs[0].default_value = (*c, 1); a = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(d.outputs[0], a.inputs[0])
    if em: d.inputs[1].default_value = em
    q = bpy.data.meshes.new("b"); q.from_pydata(b2(np.array([e - u - v, e + u - v, e + u + v, e - u + v])).tolist(), [], [(0, 1, 2, 3)]); q.materials.append(m); x = bpy.data.objects.new("b", q); sc.collection.objects.link(x)
def lampe(art, von, nach, kraft, farbe, **kw):
    l = bpy.data.lights.new("l", art); l.energy = kraft; l.color = farbe
    for k, v in kw.items(): setattr(l, k, v)
    x = bpy.data.objects.new("l", l); sc.collection.objects.link(x); from mathutils import Vector; a, z = Vector(b2(np.array([von]))[0]), Vector(b2(np.array([nach]))[0]); x.location = a; x.rotation_euler = (z - a).to_track_quat('-Z', 'Y').to_euler()
WARM = (1., .80, .58)
for q in BILDER:
    p, n = np.array(q["p"]), np.array(q["n"]); u = np.cross([0, 1, 0], n); bild(p - n * .008, u * q["b"] / 2, np.array([0, q["h"] / 2, 0]), (.25, .22, .20)); g = q["b"] > 3
    lampe("SPOT", p + n * 3.3 + [0, 3.1, 0], p - [0, .12, 0], 620 if g else 330, WARM, spot_size=math.radians(62 if g else 46), spot_blend=.75, shadow_soft_size=.09)
for q in STAFF: p, n = np.array(q["p"]), np.array(q["n"]); lampe("SPOT", p + n * 2.6 + [0, 4.4, 0], p, 380, WARM, spot_size=math.radians(34), spot_blend=.8, shadow_soft_size=.08)
bild(np.array([0, DECKENBILD["y"] + .02, 0]), np.array([r1 + .1, 0, 0]), np.array([0, 0, r1 + .1]), (1., .86, .66), .55); bild(np.array([0, -.02, 0]), np.array([RM, 0, 0]), np.array([0, 0, RM]), (.25, .72, .85), .9)
for k in range(24): w_ = k / 24 * math.tau; lampe("SPOT", [math.cos(w_) * 11.9, 6.25, math.sin(w_) * 11.9], [math.cos(w_) * 6.5, 9.2, math.sin(w_) * 6.5], 95, (1., .84, .64), spot_size=math.radians(120), spot_blend=1., shadow_soft_size=.3)      # Licht aus dem Gesims in die Kuppel
at = me.color_attributes.new("L", "FLOAT_COLOR", "POINT"); me.color_attributes.active_color = at; bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bk = sc.render.bake; bk.use_pass_direct = True; bk.use_pass_indirect = True; bk.use_pass_color = False; bk.target = "VERTEX_COLORS"; t0 = time.time(); bpy.ops.object.bake(type="DIFFUSE", target="VERTEX_COLORS")
L = np.zeros(len(P) * 4, np.float32); me.color_attributes["L"].data.foreach_get("color", L); L = L.reshape(-1, 4)[:, :3].copy()
for t, k in zip(T, o):                   # letztes Korn glaetten, nur innerhalb einer Flaeche
    g = L[k:k + len(t[0])].reshape(*t[6], 3)
    for ax in (0, 1):
        if g.shape[ax] > 8: q = np.concatenate([g.take([0], ax), g, g.take([-1], ax)], ax); g = (q.take(range(0, g.shape[ax]), ax) + 2 * q.take(range(1, g.shape[ax] + 1), ax) + q.take(range(2, g.shape[ax] + 2), ax)) / 4
    L[k:k + len(t[0])] = g.reshape(-1, 3)
print("SAAL Ecken", len(P), "Dreiecke", len(F), "Backen s %.0f" % (time.time() - t0), "Licht", L.mean(0).round(3), "max", L.max().round(2))
for st in range(8): print("  Stoff", st, "Ecken", int((S == st).sum()), "Licht %.3f" % L[S == st].mean())
# Ausgabe: Zahl Ecken, Zahl Indizes, Ort f32x3, Normale i8x3 + Stoff u8, Licht u8x3 (Wurzel aus L/4) + Welt u8, uv f16x2, Indizes u32
with open(os.path.join(AUS, "saal.bin"), "wb") as d:
    np.array([len(P), F.size], np.int32).tofile(d); P.astype(np.float32).tofile(d); np.column_stack([np.round(N * 127).astype(np.int8).view(np.uint8), S.astype(np.uint8)]).tofile(d); np.column_stack([np.clip(np.sqrt(L / 4) * 255 + .5, 0, 255).astype(np.uint8), WE.astype(np.uint8)]).tofile(d); U.astype(np.float16).tofile(d); F[:, ::-1].astype(np.uint32).tofile(d)
r = lambda x: [round(float(v), 4) for v in x] if isinstance(x, list) else x
json.dump({"weite": A, "bilder": [{k: r(v) for k, v in q.items()} for q in BILDER], "staffelei": [{k: r(v) for k, v in q.items()} for q in STAFF], "decke": DECKENBILD, "boden": BODENBILD}, open(os.path.join(AUS, "saal.json"), "w"), indent=0)
