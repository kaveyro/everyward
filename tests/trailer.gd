extends SceneTree
# Einstellungen fuer den Trailer, jede fuer sich: bash tests/trailer.sh name ...   Kamera auf kubischen Splines, Ereignisse nach der Uhr.
# weg: [Sekunde, Ort, Blickziel, Sichtfeld]. ev: [Sekunde, was, ...]. boden: so hoch ueber dem Land mindestens. eile: so viel schneller laufen Wellen und Himmel
const Einst := preload("res://scripts/einstellungen.gd")
const Film := preload("res://scripts/film.gd")
var w; var s; var a := {}; var x := []; var o := []; var g := []; var ov := []; var gv := []; var t := 0.; var n := 0; var los := false; var hub := 0.
func ziel(i: int) -> Vector3: var c: Vector2 = w.naechstes(i); return Vector3(c.x, maxf(w.h4(c.x, c.y, i >= 4)[i % 4], 0.), c.y)
func rund(i: int, dauer: float, w0: float, w1: float, r0: float, r1: float, h0: float, h1: float, z0: float, z1: float, f0 := 74., f1 := 74.) -> Array:      # Bogen um ein Bauwerk
	var c := ziel(i); var l := []
	for k in 5: var u := k / 4.; var b := deg_to_rad(lerpf(w0, w1, u)); l.append([dauer * u, c + Vector3(sin(b), 0, cos(b)) * lerpf(r0, r1, u) + Vector3(0, lerpf(h0, h1, u), 0), c + Vector3(0, lerpf(z0, z1, u), 0), lerpf(f0, f1, u)])
	return l
func kreis() -> Dictionary:        # Eine Runde, acht Richtungen: Die Kamera fliegt immer dorthin, wo die naechste Welt entsteht
	var l := [[-.5, Vector3(-62, 0, -78), Vector3(300, 24, -70), 74.], [0., Vector3(-54, 0, -78), Vector3(300, 24, -70), 74.]]; var ev := []; var R := 78.
	for k in 9:
		var zt := 1.6 + 2. * k; var b := k * PI / 4.; ev.append([zt - .5, "rufe", [1, 5, 2, 6, 3, 7, 0, 4][k]] if k < 8 else [zt, "nichts"])
		var p := Vector3(sin(b), 0, -cos(b)) * R; var d := Vector3(cos(b), 0, sin(b)); l.append([zt, p + Vector3(0, [9, 13, 15, 17, 16, 15, 17, 19, 26][k], 0), p + d * 300. + Vector3(0, 26, 0), 78.])
	return {"welt": 8, "sek": 17.6, "eile": 1.9, "boden": 7., "weg": l, "ev": ev}
func liste(q: String) -> Dictionary:
	match q:
		"kreis": return kreis()
		"pagode": return {"welt": 1, "sek": 5., "moment": 1, "vor": 3.6, "weg": rund(1, 5., 262, 284, 108, 92, 5, 9, 42, 50, 80, 78)}
		"sonne": return {"welt": 2, "sek": 5., "moment": 2, "vor": 3.1, "weg": rund(2, 5., 228, 246, 118, 108, 12, 16, 46, 62, 74, 78)}
		"garten": return {"welt": 4, "sek": 5., "moment": 4, "vor": 2.2, "weg": rund(4, 5., 308, 326, 118, 104, 4, 9, 42, 58, 74, 80)}
		"leviathan": return {"welt": 6, "sek": 5.5, "moment": 6, "vor": 4.6, "weg": rund(6, 5.5, 88, 102, 150, 118, 14, 20, 46, 62, 74, 78)}
		"schiff": return {"welt": 7, "sek": 3., "moment": 7, "vor": 32., "weg": rund(7, 3., 165, 175, 104, 92, 8, 13, 46, 50, 74, 70)}
		"baum": return {"welt": 5, "sek": 5., "moment": 5, "vor": 5.2, "weg": rund(5, 5., 218, 236, 122, 104, 4, 9, 46, 50, 74, 78)}
		"horn": return {"welt": 3, "sek": 3., "moment": 3, "vor": 5.6, "weg": rund(3, 3., 80, 90, 126, 116, 22, 27, 55, 60, 74, 76)}
		"stile": return {"welt": 1, "sek": 5.2, "weg": rund(1, 5.2, 280, 291, 112, 96, 9, 12, 30, 34, 76, 72), "ev": range(8).map(func(k): return [1. + .5 * k, "stil", [2, 6, 3, 1, 4, 7, 5, 8][k]])}
		"ende": return {"welt": 1, "sek": 9., "weg": [[0., Vector3(0, 690, 0), Vector3(60, 0, -190), 74.], [4.5, Vector3(40, 720, 20), Vector3(100, 0, -190), 72.], [9., Vector3(80, 760, 40), Vector3(140, 0, -190), 70.]], "ev": [[.4, "ort", 6, 60, -120], [2.4, "ort", 3, 90, -60], [4.4, "ort", 4, 120, -110], [6.4, "ort", 1, 130, -60]]}
		"galerie": return {"welt": 1, "sek": 16.4, "film": 0, "vor": 45., "gerufen": 2}      # laeuft im Trailer doppelt so schnell
		"planet": return {"welt": 1, "sek": 26., "film": 8, "vor": 0., "gerufen": 0}
	return {}
func _initialize() -> void: anfang()
func anfang() -> void:
	w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; s = w.spieler; s.set_process(false); w.hud.visible = false; w.film.set_process(false); Einst.w.momente = false; w.malstil = -1; w.farbe_da = 0.
	var q := ""; for k in OS.get_cmdline_user_args(): if k.begins_with("nimm="): q = k.substr(5)
	a = liste(q); s.fliegt = true; s.am_boden = false; w.leere(); s.fliegt = true
	for k in OS.get_cmdline_user_args(): if k.begins_with("stil="): w.malstil = int(k.substr(5)); w.stil_da = w.malstil; w.farbe_da = 1.
	if a.welt < 8: var c := ziel(a.welt); w.stell_dich({"w": a.welt, "p": [c.x, 20, c.z], "gier": 0., "neig": 0., "zeit": 30.})
	if a.has("film"):
		var f = w.film; f.set_process(true); w.malstil = 0; w.stil_da = 0; w.farbe_da = 1.; f.ab(a.film); while f.danach >= 0: await process_frame
		if a.vor > 0.: var ta: Dictionary = {"w": a.welt, "p": [0, 20, 0], "gier": 0., "neig": 0., "zeit": 60.}; w.stell_dich(ta); f.gerufen = a.gerufen; f.t = a.vor
		for k in 25: f.set_process(k % 5 == 0); await process_frame
		f.set_process(true); print("BILD0 ", Engine.get_frames_drawn()); los = true; return
	for k in a.weg: x.append(k[0]); o.append(k[1]); var b: Vector3 = Film._blick(k[1], k[2]); b.z = k[3]; g.append(b)
	for j in range(1, g.size()): g[j].x = g[j - 1].x + wrapf(g[j].x - g[j - 1].x, -PI, PI)
	ov = Film._steig(x, o, (o[1] - o[0]) / (x[1] - x[0]), (o[-1] - o[-2]) / (x[-1] - x[-2])); gv = Film._steig(x, g, (g[1] - g[0]) / (x[1] - x[0]), (g[-1] - g[-2]) / (x[-1] - x[-2])); kamera(0.)
	if a.has("moment"): w.momente.ab(a.moment, w.naechstes(a.moment)); while w.momente.t < a.vor: w.momente.pflege(1. / 30.); w.zeit += 1. / 30.
	for k in 20: await process_frame       # Kacheln, Tiere und Belichtung sollen stehen, bevor es zaehlt
	w.zeit = a.get("zeit", w.zeit); if a.has("moment"): w.momente.t = a.vor
	print("BILD0 ", Engine.get_frames_drawn()); los = true
func kommt(f: Vector3) -> float:      # Land der naechsten Welt: rechtzeitig steigen, bevor es aufgeht
	if n >= a.ev.size() or a.ev[n][1] != "rufe" or a.ev[n][0] - t > 1.1: return 0.
	var z: int = a.ev[n][2]; return w.h4(f.x, f.z, z >= 4)[z % 4]
func kamera(dt: float) -> void:
	var j := 0; while j < x.size() - 2 and t > x[j + 1]: j += 1
	var h: float = x[j + 1] - x[j]; var u := clampf((t - x[j]) / h, 0., 1.); var v := 1. - u; var r := []
	for q in [[o, ov], [g, gv]]: r.append(q[0][j] * (1. + 2. * u) * v * v + q[1][j] * h * u * v * v + q[0][j + 1] * u * u * (3. - 2. * u) + q[1][j + 1] * h * u * u * (u - 1.))
	var p: Vector3 = r[0]; var gt: float = lerpf(gv[j].x, gv[mini(j + 1, gv.size() - 1)].x, u); var tief := -1e9
	if a.has("boden"): for z in 5: var f := p + Vector3(-sin(r[1].x), 0, -cos(r[1].x)) * z * 9.; tief = maxf(tief, maxf(maxf(w.hoehe(Vector2(f.x, f.z)), 0.), kommt(f)) + a.boden - p.y)
	hub = maxf(tief, 0.) if dt == 0. else lerpf(hub, maxf(tief, 0.), 1. - exp(-dt * 2.6)); p.y = maxf(p.y + hub, maxf(w.hoehe(Vector2(p.x, p.z)), 0.) + 1.7)
	s.tempo = (p - s.position) / dt if dt > 0. else Vector3.ZERO; s.position = p; s.gier = r[1].x; s.neig = r[1].y; s.kamera.position = Vector3.ZERO; s.kamera.fov = r[1].z; s.kamera.basis = Basis.from_euler(Vector3(r[1].y, r[1].x, clampf(gt * .10, -.12, .12) if a.has("boden") else 0.))
func _process(dt: float) -> bool:
	if not los: return false
	if a.has("film"): for q in [w.film.oben, w.film.unten, w.film.k_ort, w.film.k_titel, w.film.k_stil, w.film.k_fleck, w.film.titel, w.film.motto, w.film.tipp]: q.visible = false
	t += dt; if t >= a.sek: print("ENDE ", Engine.get_frames_drawn()); quit(); return false
	if a.has("film"): return false
	var e: float = a.get("eile", 1.) - 1.
	if e > 0.: for q in w.wellen: q.t += dt * e
	if e > 0.: w.h_lauf = minf(w.h_lauf + dt * e / 5.5, 1.); w.stimm = w.stimm.lerp(w._eins(w.jetzt), 1. - exp(-dt * .9 * e)); w.stimm2 = w.stimm2.lerp(w._eins(w.jetzt - 4), 1. - exp(-dt * .9 * e))
	while a.has("ev") and n < a.ev.size() and t >= a.ev[n][0]:
		var v = a.ev[n]; n += 1
		if v[1] == "rufe": var d := Vector3(-sin(s.gier), 0, -cos(s.gier)); w.rufe(v[2], Vector2(s.position.x + d.x * 46., s.position.z + d.z * 46.)); s.ruck = 0.
		if v[1] == "ort": w.rufe(v[2], Vector2(v[3], v[4])); s.ruck = 0.
		if v[1] == "stil": w.malstil = v[2]; w.stil_da = v[2]; w.farbe_da = 1. if v[2] >= 0 else 0.
	kamera(dt); return false
