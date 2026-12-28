# Baukasten: Netze mit Drehpunkt + Geburtszeit je Teil, Lichtbacken in Cycles, Ausgabe fuer Godot.
import bpy, numpy as np, os, math, random
from mathutils import noise, Vector
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.environ.get("NETZE") or os.path.join(ROOT, "data", "netze"); os.makedirs(DATA, exist_ok=True)
V = lambda *a: np.array(a, float)
UP = V(0, 0, 1)
def norm(v): return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)
def lerp(a, b, t): return a + (b - a) * t
def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def rot(axis, a):
    x, y, z = norm(np.asarray(axis, float)); c, s = math.cos(a), math.sin(a); C = 1 - c
    return np.array([[c+x*x*C, x*y*C-z*s, x*z*C+y*s], [y*x*C+z*s, c+y*y*C, y*z*C-x*s], [z*x*C-y*s, z*y*C+x*s, c+z*z*C]])
def frame(d):
    d = norm(np.asarray(d, float)); a = V(1, 0, 0) if abs(d[2]) > .9 else UP
    u = norm(np.cross(a, d)); return u, np.cross(d, u), d
def rnd3(p, s=1.): return noise.noise(Vector(p) * s)

class Netz:
    """Sonderwerte in 'art': 0..1 Wiegen im Wind, 2 Fall (Wasser/Lava), 3 Blattkarte, 4 Puls (Qualle), 5 Scheibe."""
    def __init__(s): s.v, s.c, s.p, s.uv, s.e, s.n, s.f, s.sm, s.k = [], [], [], [], [], [], [], [], 0; s.g = (0, 0)      # g: Marke (Gruppe, Lage in der Gruppe 0..1), daran erkennt shaders/moment.gdshaderinc die Teile eines Bauwerks
    def add(s, v, f, col, piv, birth, e=0., art=0., smooth=True, uv=None, n=None):
        v = np.asarray(v, float); m = len(v)
        full = lambda a, w: np.broadcast_to(np.asarray(a, float).reshape(-1, w) if np.ndim(a) else np.full((1, w), a, float), (m, w)).copy()
        s.v.append(v); s.c.append(full(col, 3)); s.p.append(np.hstack([full(piv, 3), full(birth, 1)]))
        s.e.append(np.hstack([full(e, 1), full(art, 1)])); s.uv.append(np.tile(np.asarray(s.g, float), (m, 1)) if uv is None else uv)
        s.n.append(np.zeros((m, 3)) if n is None else n)
        s.f += [tuple(int(i) + s.k for i in q) for q in f]; s.sm += [smooth] * len(f); s.k += m
    def merge(s, o, M=np.eye(3), t=V(0, 0, 0), b0=0., b1=1., scale=1.):
        for i in range(len(o.v)):
            p = o.p[i].copy(); p[:, :3] = p[:, :3] * scale @ M.T + t; p[:, 3] = b0 + p[:, 3] * (b1 - b0)
            s.v.append(o.v[i] * scale @ M.T + t); s.c.append(o.c[i]); s.p.append(p); s.uv.append(o.uv[i]); s.e.append(o.e[i]); s.n.append(o.n[i] @ M.T)
        s.f += [tuple(i + s.k for i in q) for q in o.f]; s.sm += o.sm; s.k += o.k
    # --- Formen
    def tube(s, path, r, sides, col, piv, birth, cap=True, squash=None, **kw):
        path = np.asarray(path, float); n = len(path); r = np.broadcast_to(r, (n,)); d = norm(np.gradient(path, axis=0))
        u = frame(d[0])[0]; vs = []
        a = np.arange(sides) / sides * 2 * np.pi
        for i in range(n):
            u = norm(u - d[i] * np.dot(u, d[i])); w = np.cross(d[i], u)
            vs.append(path[i] + r[i] * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w))
        v = np.vstack(vs); f = [(i*sides+j, i*sides+(j+1) % sides, (i+1)*sides+(j+1) % sides, (i+1)*sides+j) for i in range(n-1) for j in range(sides)]
        ex = lambda x: np.repeat(np.asarray(x, float), sides, axis=0) if np.ndim(x) and len(x) == n else x
        if cap:
            v = np.vstack([v, path[-1] + d[-1] * r[-1] * .5]); k = len(v) - 1; b = (n-1)*sides
            f += [(b+j, b+(j+1) % sides, k) for j in range(sides)]
            pad = lambda x: np.concatenate([ex(x), np.asarray(x, float)[-1:]]) if np.ndim(x) and len(x) == n else x
        else: pad = ex
        if np.ndim(col) == 2: col = pad(col)
        kw = {k_: (pad(x) if k_ in ("e", "art") else x) for k_, x in kw.items()}
        s.add(v, f, col, piv, birth, **kw)
    def crystal(s, base, d, L, r, sides, col, birth, tip=.28, e=(.0, .0), piv=None, both=False, twist=0., **kw):
        u, w, d = frame(d); rings = [(0, r * .82), (L * (1 - tip), r), ]
        if both: rings = [(-L * .5, 0.001), (-L * .22, r), (L * .22, r * .92)]
        vs = []; a = np.arange(sides) / sides * 2 * np.pi + twist
        jr = 1 + .16 * np.sin(a * 3 + L * 7)
        for z, q in rings: vs.append(base + d * z + q * jr[:, None] * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w))
        top = base + d * (L * .5 if both else L) + (u * .2 + w * .1) * r
        v = np.vstack(vs + [top[None]]); k = len(v) - 1; m = len(rings)
        f = [(i*sides+j, i*sides+(j+1) % sides, (i+1)*sides+(j+1) % sides, (i+1)*sides+j) for i in range(m-1) for j in range(sides)]
        f += [((m-1)*sides+j, (m-1)*sides+(j+1) % sides, k) for j in range(sides)]
        em = np.concatenate([np.repeat(np.linspace(e[0], e[1], m), sides), [e[1]]])
        s.add(v, f, col, base if piv is None else piv, birth, e=em, smooth=False, **kw)
    def box(s, c, size, R, col, piv, birth, bev=.06, **kw):
        h = np.asarray(size, float) / 2; b = min(bev, h.min() * .6); vs, idx = [], {}
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    sg = V(sx, sy, sz)
                    for ax in range(3):
                        q = sg * (h - b); q[ax] = sg[ax] * h[ax]; idx[(sx, sy, sz, ax)] = len(vs); vs.append(q)
        f = []
        def quad(keys, nrm):
            pts = np.array([vs[idx[k]] for k in keys]); cc = pts.mean(0); u, w, _ = frame(nrm)
            f.append(tuple(idx[k] for k in sorted(keys, key=lambda k: math.atan2(np.dot(vs[idx[k]] - cc, w), np.dot(vs[idx[k]] - cc, u)))))
        S = (-1, 1)
        for ax in range(3):
            o = [i for i in range(3) if i != ax]
            for q in S:
                ks = []
                for a in S:
                    for b_ in S:
                        k = [0, 0, 0]; k[ax] = q; k[o[0]] = a; k[o[1]] = b_; ks.append((*k, ax))
                n = V(0, 0, 0); n[ax] = q; quad(ks, n)
            for a in S:
                for b_ in S:
                    ks = []
                    for q in S:
                        k = [0, 0, 0]; k[ax] = q; k[o[0]] = a; k[o[1]] = b_; ks += [(*k, o[0]), (*k, o[1])]
                    n = V(0, 0, 0); n[o[0]] = a; n[o[1]] = b_; quad(ks, n)
        for sx in S:
            for sy in S:
                for sz in S: quad([(sx, sy, sz, a) for a in range(3)], V(sx, sy, sz))
        s.add(np.array(vs) @ np.asarray(R).T + c, f, col, piv, birth, smooth=False, **kw)
    def lathe(s, prof, sides, col, piv, birth, c=V(0, 0, 0), R=np.eye(3), wob=None, closed=False, **kw):
        prof = np.asarray(prof, float); n = len(prof); a = np.arange(sides) / sides * 2 * np.pi; vs = []
        for i, (r, z) in enumerate(prof):
            k = 1 if wob is None else wob(a, i / (n - 1))
            dz = 0 if not isinstance(k, tuple) else k[1]; k = k[0] if isinstance(k, tuple) else k
            vs.append(np.stack([r * k * np.cos(a), r * k * np.sin(a), np.full(sides, z) + dz], -1))
        f = [(i*sides+j, i*sides+(j+1) % sides, (i+1)*sides+(j+1) % sides, (i+1)*sides+j) for i in range(n-1) for j in range(sides)]
        ex = lambda x: np.repeat(np.asarray(x, float), sides, axis=0) if np.ndim(x) and len(x) == n else x
        kw = {k: ex(x) for k, x in kw.items()}
        s.add(np.vstack(vs) @ R.T + c, f, ex(col) if np.ndim(col) == 2 else col, piv, birth, **kw)
    def blob(s, c, r, sub, col, piv, birth, amp=.3, freq=.9, seed=0, squash=(1, 1, 1), flat=False, fn=None, **kw):
        import bmesh
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
        v = np.array([x.co[:] for x in bm.verts]); f = [[x.index for x in q.verts] for q in bm.faces]; bm.free()
        k = np.array([1 + amp * (noise.noise(Vector(x * freq + seed * 3.7)) + .5 * noise.noise(Vector(x * freq * 2.3 + seed * 1.3))) for x in v])
        v = v * k[:, None] * r * np.array(squash)
        if fn: v = fn(v)
        s.add(v + c, f, col, piv, birth, smooth=not flat, **kw)
    def cards(s, c, n, size, col, piv, birth, up=None, e=0., art=3.):
        """Blattkarten: c Mitten, n weiche Normalen."""
        c, n = np.asarray(c, float), norm(np.asarray(n, float)); m = len(c)
        d = norm(n + np.random.normal(0, .75, (m, 3))); a = norm(np.random.normal(0, 1, (m, 3)) if up is None else up + np.random.normal(0, .15, (m, 3)))
        u = norm(np.cross(a, d)); w = np.cross(d, u); size = np.broadcast_to(size, (m,))[:, None] / 2
        q = np.stack([c - u*size - w*size, c + u*size - w*size, c + u*size + w*size, c - u*size + w*size], 1).reshape(-1, 3)
        ex = lambda x, w_: np.repeat(np.broadcast_to(np.asarray(x, float).reshape(-1, w_), (m, w_)), 4, 0)
        s.add(q, np.arange(m * 4).reshape(-1, 4), ex(col, 3), ex(piv, 3), ex(birth, 1), e=ex(e, 1), art=art, uv=np.tile([[0, 0], [1, 0], [1, 1], [0, 1.]], (m, 1)), n=np.repeat(n, 4, 0))
    def tris(s): return sum(len(f) - 2 for f in s.f)

def bau(name, nz, x=0., ao=True, dist=4., boden=True):
    """Netz nach Blender, Umgebungslicht in Cycles backen, fuer Godot schreiben. Mit MARKEN=1 in der Umgebung bleibt alles, wie es ist, nur die Marken werden neu geschrieben."""
    marken = "MARKEN" in os.environ; ao = ao and not marken
    me = bpy.data.meshes.new(name); v = np.vstack(nz.v)
    me.from_pydata(v.tolist(), [], nz.f); me.polygons.foreach_set("use_smooth", nz.sm)
    P, C, E, UVs, NN = np.vstack(nz.p), np.vstack(nz.c), np.vstack(nz.e), np.vstack(nz.uv), np.vstack(nz.n)
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    A = np.ones(len(v))
    at = me.color_attributes.new("AO", "FLOAT_COLOR", "POINT"); me.color_attributes.active_color = at
    if ao:
        sc = bpy.context.scene; sc.world.light_settings.distance = dist
        pl = None
        if boden:
            bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, -.05)); pl = bpy.context.object
        for o in bpy.context.scene.objects: o.hide_render = o not in (ob, pl)
        bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        mat = bpy.data.materials.get("b") or bpy.data.materials.new("b"); me.materials.append(mat)
        bpy.ops.object.bake(type="AO", target="VERTEX_COLORS")
        b = np.zeros(len(v) * 4, np.float32); me.color_attributes["AO"].data.foreach_get("color", b); A = b.reshape(-1, 4)[:, 0].copy()
        me.flip_normals(); bpy.ops.object.bake(type="AO", target="VERTEX_COLORS"); me.color_attributes["AO"].data.foreach_get("color", b); me.flip_normals()
        A = np.maximum(A, b.reshape(-1, 4)[:, 0])          # die offenere Seite zaehlt
        if pl: bpy.data.objects.remove(pl)
        A = np.where(E[:, 1] == 3, 1, A)
    me.calc_loop_triangles(); T = len(me.loop_triangles)
    li = np.zeros(T * 3, np.int32); me.loop_triangles.foreach_get("loops", li)
    lv = np.zeros(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", lv)
    ln = np.zeros(len(me.loops) * 3, np.float32); me.corner_normals.foreach_get("vector", ln); ln = ln.reshape(-1, 3)
    ln = np.where(np.linalg.norm(NN[lv], axis=1, keepdims=True) > .1, NN[lv], ln)
    key = np.hstack([lv[:, None], np.round(ln * 50).astype(np.int32)]); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    inv = inv.ravel(); vi = lv[first]; idx = inv[li].reshape(-1, 3)[:, ::-1]
    sw = lambda a: np.stack([a[:, 0], a[:, 2], -a[:, 1]], -1)
    col = np.hstack([np.sqrt(np.clip(C[vi], 0, 1)), np.clip(A[vi], 0, 1)[:, None]])
    if marken:
        pf = os.path.join(DATA, name + ".netz"); alt = open(pf, "rb").read(); nv, ni = np.frombuffer(alt, np.int32, 2); av = np.frombuffer(alt, np.float32, nv * 3, 8).reshape(-1, 3)
        if nv != len(vi) or ni != idx.size or np.abs(av - sw(v[vi])).max() > 1e-3: raise SystemExit(f"NETZ {name}: Form weicht ab, error {nv} {len(vi)}")
        o = 8 + nv * 40; open(pf, "wb").write(alt[:o] + UVs[vi].astype(np.float32).tobytes() + alt[o + nv * 8:]); print(f"NETZ {name}: Marken {sorted(set(np.round(UVs[vi][:, 0][E[vi][:, 1] < 1.5]).astype(int)))}", flush=True); return ob
    with open(os.path.join(DATA, name + ".netz"), "wb") as fh:
        np.array([len(vi), idx.size], np.int32).tofile(fh)
        for a in (sw(v[vi]), sw(ln[first]), col, UVs[vi], E[vi], np.hstack([sw(P[vi, :3]), P[vi, 3:]])): a.astype(np.float32).tofile(fh)
        idx.astype(np.int32).tofile(fh)
    b = np.ones((len(v), 4), np.float32); b[:, :3] = C * A[:, None]; at = me.color_attributes["AO"]; at.data.foreach_set("color", b.ravel())
    ob.location.x = x; me.materials.clear(); me.materials.append(schau(name))
    print(f"NETZ {name}: {T} Dreiecke, {len(vi)} Punkte", flush=True)
    return ob

def schau(name):
    m = bpy.data.materials.get("schau")
    if m: return m
    m = bpy.data.materials.new("schau"); m.use_nodes = True; nt = m.node_tree
    a = nt.nodes.new("ShaderNodeVertexColor"); a.layer_name = "AO"; nt.links.new(a.outputs[0], nt.nodes["Principled BSDF"].inputs[0]); return m

def start():
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.world = bpy.data.worlds.new("w")
    p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
    for d in p.devices: d.use = d.type == "OPTIX"
    sc.render.engine = "CYCLES"; sc.cycles.device = "GPU"; sc.cycles.samples = 48
    random.seed(7); np.random.seed(7)
