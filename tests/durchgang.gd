extends SceneTree
# Lebende Gemaelde im Bild: godot --path . -s tests/durchgang.gd -- w1 b5 ...   Fotos dg_<bild>_<n>.jpg: weit weg, naeher, davor, kurz vor und kurz nach dem Rahmen, Blick zurueck
var w; var g; var D
func _initialize() -> void: create_timer(100.).timeout.connect(quit.bind(1)); lauf()
func knips(n: String) -> Image: await RenderingServer.frame_post_draw; var im := root.get_texture().get_image(); im.save_jpg("res://shots/%s.jpg" % n, .9); return im
func still() -> Image: await RenderingServer.frame_post_draw; return root.get_texture().get_image()
func stell(b: Dictionary, z: float, x := 0., dreh := 0.) -> void: var o: Vector3 = b.lage * Vector3(x, 0, z); g.ort = o; g.tempo = Vector2.ZERO; g.neig = 0.; g.gier = atan2(b.n.x, b.n.z) + dreh
func warte(n: int) -> void: for i in n: await process_frame
func lauf() -> void:
	w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; g = w.galerie; D = g.durch; var E = w.Einst
	for k in g.ansichten: E.funde[k] = true; E.gemalt[k] = true
	for x in [["b4", -1], ["b7", 3]]: var im := Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://data/galerie/%s.webp" % x[0])); var a: Dictionary = g.ansichten[x[0]].duplicate(); a.mal = x[1]; E.merke_foto(im, a)      # e1 ungemalt, e0 gemalt
	for k in OS.get_cmdline_user_args():
		if k[0] != "e" and not g.ansichten.has(k): continue
		w.beginne_neu(); w.hud.ansage_t = 99.; g.oeffne(); g.t_auf = 8.; var b: Dictionary = g.bilder.filter(func(x): return x.k == k)[0]
		if b.form > 0:                             # Decke und Boden: Klick, dann ein Bild alle paar Zehntel
			g.ort = Vector3(0, 1.7, 1.2 if k == "innen" else 0.); g.gier = 0.; g.neig = -1.1 if k == "innen" else 1.4; await create_timer(1.5).timeout; await knips("dg_%s_0" % k); print(k, " lebt ", D.da); g.tritt_ein(b)
			for i in 5: await create_timer(.4).timeout; await knips("dg_%s_%d" % [k, i + 1]); print("  im Saal ", g.an, " tief ", D.auge(b).z)
			var q = w.spieler; q.tempo = Vector3.ZERO; var e2: Vector3 = (D.tor.fenster.basis * Basis.looking_at(Vector3(0, .3, 1))).get_euler(); q.kipp = Quaternion.IDENTITY; q.position = D.tor.fenster * Vector3(0, -3., -12.); q.gier = e2.y; q.neig = clampf(e2.x, -1.5, 1.5); await warte(3); await knips("dg_%s_6" % k); continue
		stell(b, 5.4); await warte(40); await knips("dg_%s_0" % k)
		stell(b, 3.); await warte(90); await knips("dg_%s_1" % k); stell(b, 1.9, .7, .15); await warte(40); await knips("dg_%s_2" % k)
		stell(b, 1.2, -.3, -.1); await warte(40); await knips("dg_%s_3" % k)
		var t0 := Time.get_ticks_usec(); await warte(30); var ms := (Time.get_ticks_usec() - t0) / 30000.
		stell(b, .06 if k[0] != "e" else 1.3, 0., .5); await warte(12); g.tempo = Vector2.ZERO; var v := await knips("dg_%s_4" % k); var drin: bool = g.an
		var n: Vector3 = b.n; for x in [g.gross, g.klein, g.hinweis, g.get_node("Grund"), g.punkt]: x.visible = false
		w.hud.get_children().map(func(x): if x is CanvasItem: x.visible = false)
		var reihe := []; var alt: Image = null; var naht := -1.; stell(b, .12 if k[0] != "e" else 2.2, 0., .35); await warte(6 if k[0] != "e" else 60)      # Naht: Unterschied von Bild zu Bild, waehrend man hindurchgeht
		for i in 16:
			var war: bool = g.an; if war and k[0] != "e": g.tempo = -Vector2(n.x, n.z) * 3.
			elif war:
				if g.hinein == null: g.tritt_ein(b)
				while g.hinein != null and g.hinein.t < .93: await process_frame
			if not g.an: w.spieler.tempo = D.tor.fenster.basis * Vector3(0, 0, -3.)
			await process_frame; var im := await knips("dg_naht_%d" % i); im.resize(320, 180, Image.INTERPOLATE_TRILINEAR); if alt != null:
				var u := 0.; for y in 180: for x in 320: var c := im.get_pixel(x, y) - alt.get_pixel(x, y); u += absf(c.r) + absf(c.g) + absf(c.b)
				u /= 172800.; reihe.append("%.3f%s" % [u, "*" if war and not g.an else ""])
			alt = im
		await knips("dg_%s_5" % k); print(k, "  davor im Saal ", drin, "  danach in der Welt ", not g.an, "  Bild ms %.1f  Naht %s" % [ms, " ".join(reihe)])
		if D.tor == null: print("FEHLER kein Durchgang"); quit(1); return
		var s = w.spieler; s.fliegt = true; var f: Transform3D = D.tor.fenster
		for z in [[2.6, 0., "6"], [7., 3., "7"]]:
			for i in 30: s.tempo = Vector3.ZERO; s.position = f * Vector3(z[1], 0, -z[0]); var e := (f.basis * Basis.looking_at(Vector3(-z[1], 0, z[0]))).get_euler(); s.gier = e.y; s.neig = e.x; await process_frame
			await knips("dg_%s_%s" % [k, z[2]])
		for i in 30: s.tempo = Vector3.ZERO; s.position = f * Vector3(1.5, 0, 6.); var e := (f.basis * Basis.looking_at(Vector3(-1.5, 0, -6.))).get_euler(); s.gier = e.y; s.neig = e.x; await process_frame
		await knips("dg_%s_8" % k); D.tor.z = -1.; s.position = f * Vector3(.2, .1, -.5); var e3: Vector3 = (f.basis * Basis.looking_at(Vector3(.3, 0, 1))).get_euler(); s.gier = e3.y; s.neig = e3.x; s.kipp = Quaternion.IDENTITY; s.tempo = Vector3.ZERO; await warte(6)
		var r2 := []; alt = null
		for i in 22:                               # und zurueck in den Saal
			var war: bool = g.an; if not war: s.tempo = f.basis * Vector3(0, 0, 2.5)
			await process_frame; var im := await knips("dg_%s_z%d" % [k, i]) if i in [0, 3] or not war and g.an else await still(); im.resize(320, 180, Image.INTERPOLATE_TRILINEAR); if alt != null:
				var u := 0.; for y in 180: for x in 320: var c := im.get_pixel(x, y) - alt.get_pixel(x, y); u += absf(c.r) + absf(c.g) + absf(c.b)
				r2.append("%.3f%s" % [u / 172800., "*" if not war and g.an else ""])
			alt = im
		await knips("dg_%s_9" % k); var wo: Vector3 = s.position; g.schliesse(); await warte(20); await knips("dg_%s_10" % k)
		print("   zurueck im Saal, Naht ", " ".join(r2), "   Esc: ", not g.an and not paused and D.tor == null, "  Rueckkehr auf %.1f m, Stil %s" % [s.position.distance_to(f.origin), w.farbe_da])
	quit()
