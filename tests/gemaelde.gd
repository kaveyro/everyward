extends SceneTree
# Malt die Bilder der Galerie. suche=b|t|w: Motive ausprobieren (shots/g_*.jpg, Angaben auf der Konsole).
# male [name ...]: aus data/galerie/ansichten.json nach data/galerie/*.webp. bash tests/gemaelde.sh
const DIST := [48., 78., 95., 120., 34., 46., 46., 40.]
var w; var s
func _initialize() -> void: lauf()
func auge(a: Dictionary) -> void:
	w.stell_dich(a); w.wellen = []; w.grundw = a.w; w.k_ist = w.krumm_ziel(); w.innen_wert = clampf(-w.k_ist * 300., 0., 1.); w.kosmos = w.innen_wert * .85 if w.innen else smoothstep(170., 520., s.position.y)
	s.kamera.rotation = Vector3(s.neig, s.gier, 0); s.kamera.fov = a.sicht; w.malstil = a.get("stil", 0); w.farbe_da = 1.; for i in 8: w.tier_da[i] = 1. if i == int(a.w) and (a.has("m") or a.get("tiere", false)) else 0.
	for i in (26 if "male" in OS.get_cmdline_user_args() else 9): w._global(); w._stimmung(0.); w._malen(0.); w._kacheln_pflegen(); w._tiere_pflegen(0.); await process_frame
	await RenderingServer.frame_post_draw
func blick(a: Dictionary, z: Vector3) -> void:      # Gier und Neigung auf ein Ziel, mit Kruemmung (Planet mit 2600 m)
	var d := Vector2(z.x - a.p[0], z.z - a.p[2]); var k := 1. / 2600.; var l := d.length(); a.gier = -atan2(d.x, -d.y); a.neig = atan2((z.y + 1. / k) * cos(l * k) - 1. / k - a.p[1], (z.y + 1. / k) * sin(l * k))
func lauf() -> void:
	var g := OS.get_cmdline_user_args(); w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; s = w.spieler; w.hud.visible = false; w.set_process(false); s.set_process(false)
	var A := {}
	for x in g:
		if x == "suche=b":
			for i in 8:
				var c: Vector2 = w.naechstes(i, 150.)
				for j in 4:
					var r: Vector2 = w.RICHT[i].rotated([0., .75, -.9, 2.6][j]); var q: Vector2 = c - r * [105., 80., 125., 95.][j]; var b: float = maxf(w.h4(q.x, q.y, i >= 4)[i % 4], 0.); var a := {"w": i, "p": [q.x, b + [3., 9., 20., 4.][j], q.y], "sicht": [66., 62., 52., 60.][j], "zeit": 30. + j * 17.}; blick(a, Vector3(c.x, maxf(w.h4(c.x, c.y, i >= 4)[i % 4], 0.) + 24., c.y)); A["b%d_%d" % [i, j]] = a
		elif x == "suche=t":
			for i in 8:
				var c: Vector2 = w.naechstes(i, 150.) - w.RICHT[i] * 190.
				for j in 4:
					var a := {"w": i, "p": [c.x, 60., c.y], "gier": 0., "neig": 0., "sicht": 60., "zeit": 40. + j * 23., "m": [c.x, 30., c.y]}; await auge(a); var t: Vector3 = w._drache() if i == 2 else w.tiere[i].n[mini(j, w.tiere[i].n.size() - 1) if i in [0, 7] else 0].position
					var r := Vector2(1, 0).rotated(j * 1.7 + i); var q: Vector2 = Vector2(t.x, t.z) + r * DIST[i] * [1., .75, 1.25, .9][j]; a.p = [q.x, maxf(t.y + [-14., 6., -26., -4.][j], w.hoehe(q) + 3.), q.y]; blick(a, t); A["t%d_%d" % [i, j]] = a
		elif x == "suche=w":
			for i in 8:
				var c: Vector2 = w.naechstes(i, 150.); var z := RandomNumberGenerator.new(); z.seed = 71 + i * 13
				for j in 5:
					var q := Vector2.ZERO; var h := 0.
					for v in 200: q = c + Vector2.from_angle(z.randf() * TAU) * z.randf_range(180., 620.); h = w.h4(q.x, q.y, i >= 4)[i % 4]; if h > 1.5: break
					A["w%d_%d" % [i, j]] = {"w": i, "p": [q.x, h + [2.5, 6., 14., 4., 30.][j], q.y], "gier": z.randf() * TAU if j % 2 else -atan2(w.SONNE[i].x, -w.SONNE[i].z) + z.randf_range(-.7, .7), "neig": [.04, .05, -.04, .1, -.12][j], "sicht": 70., "zeit": 30. + j * 11.}
	var fertig := "male" in g; if fertig: A = JSON.parse_string(FileAccess.get_file_as_string("res://data/galerie/ansichten.json")); w._malen(0.)
	if fertig: w.malstil = 0; w.farbe_da = 1.; w._malen(0.); w.m_malen.set_shader_parameter("koernung", 1.3)
	for n in A:
		if fertig and g.size() > 1 and not Array(g).any(func(q): return n.begins_with(q)): continue
		await auge(A[n]); var im := root.get_texture().get_image()
		if fertig: im.resize(960, 640, Image.INTERPOLATE_LANCZOS); im.save_webp("res://data/galerie/%s.webp" % n, true, .82)
		else: im.resize(480, 320, Image.INTERPOLATE_LANCZOS); im.save_jpg("res://shots/g_%s.jpg" % n, .88); print("\"%s\": %s," % [n, JSON.stringify(A[n])])
	quit()
