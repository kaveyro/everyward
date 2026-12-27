extends SceneTree
# Bedient Menue, Atlas, Fotomodus und Rundflug mit echten Tastenereignissen, Bilder in shots/. Teile: menue, reisen. bash tests/menue.sh
var w; var s; var m; var fehler := 0
func pruef(n: String, ok: bool, zus := "") -> void: print("ok     " if ok else "FEHLER ", n, "  ", zus); if not ok: fehler += 1
func warte(t: float) -> void: await create_timer(t, true, false, true).timeout
func taste(k: int, d := .05) -> void:
	for an in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = an; Input.parse_input_event(e); await warte(d if an else .12)
func klick(p: Vector2) -> void:
	p = root.get_final_transform() * p; var b := InputEventMouseMotion.new(); b.position = p; b.global_position = p; Input.parse_input_event(b); await process_frame
	for an in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = p; e.global_position = p; e.pressed = an; Input.parse_input_event(e); await warte(.05)
	await warte(.1)
func foto(n: String) -> void: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("res://shots/%s.jpg" % n, .9)
func _initialize() -> void: lauf()
func lauf() -> void:
	w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; s = w.spieler; m = w.menue; await warte(.5)
	if "reisen" in OS.get_cmdline_user_args(): await reisen()
	else: await menue()
	print("FEHLER: %d" % fehler if fehler else "Alles in Ordnung"); quit(fehler)
func menue() -> void:
	await taste(KEY_T); await warte(1.); pruef("T startet den Rundflug", w.film.an); await taste(KEY_T); pruef("T beendet ihn", not w.film.an and s.auto == null)
	for k in [KEY_W, KEY_SPACE, KEY_LEFT]: w.film.ab(5); await warte(.8); var g: float = s.gier; await taste(k); pruef("Rundflug: %s uebernimmt" % OS.get_keycode_string(k), not w.film.an and s.auto == null and absf(s.gier - g) < .3)
	w.film.ab(5); await warte(.5); await klick(Vector2(900, 500)); pruef("Rundflug: Klick uebernimmt", not w.film.an); w.film.ab(8); await warte(1.5); await foto("m_rund"); await taste(KEY_ESCAPE); pruef("Rundflug: Esc beendet und oeffnet das Menue", not w.film.an and m.offen and paused)
	var z: float = w.zeit; var p: Vector3 = s.position; await warte(.5); pruef("Welt steht im Menue", w.zeit == z and s.position == p); await foto("m_haupt")
	await taste(KEY_DOWN); await taste(KEY_DOWN); await taste(KEY_ENTER); pruef("Tastatur: Atlas", m.seite == "atlas"); await foto("m_atlas_leer"); await taste(KEY_ESCAPE); pruef("Esc geht eine Ebene zurueck", m.offen and m.seite == "" and root.gui_get_focus_owner().name == "atlas"); await warte(.3); await taste(KEY_ESCAPE); pruef("Esc schliesst", not m.offen and not paused)
	await warte(.3); await taste(KEY_ESCAPE); await warte(.3); await klick(Vector2(250, 262 + 78 * 4 + 37)); pruef("Maus: Einstellungen", m.seite == "einst"); await warte(.3); await foto("m_einst")
	var E = m.Einst; var st: int = w.stufe; await taste(KEY_RIGHT); pruef("Grafikstufe weiter", w.stufe == (st + 1) % 3); await taste(KEY_LEFT); pruef("Grafikstufe zurueck", w.stufe == st)
	await taste(KEY_DOWN); await taste(KEY_DOWN); await taste(KEY_RIGHT); pruef("Sichtfeld", E.w.sicht == 76. and absf(s.kamera.fov - 76.) < .1); await klick(Vector2(676 + 1120 - 110 - 130, 262 + 62 * 8 + 31)); pruef("Lautstaerke mit der Maus", absf(E.w.laut - .5) < .06, "%.2f" % E.w.laut); var y := 262 + 62 * 9 + 31; await klick(Vector2(1500, y)); await warte(.2); pruef("Sprache", m.Texte.sprache == "de" and m.kopf.text == "Einstellungen"); await foto("m_einst_de"); await klick(Vector2(1500, y)); await warte(.2)
	await klick(Vector2(800, 262 + 62 * 10 + 31)); pruef("Zuruecksetzen", E.w.sicht == 74. and E.w.laut == 1.)
	for k in ["w0", "b0", "t0", "w1", "w5", "b5", "w7", "t7", "oben", "innen"]: E.funde[k] = true
	await taste(KEY_M); await warte(.3); await foto("m_atlas"); await taste(KEY_H); await warte(.3); await foto("m_steu"); await taste(KEY_H); pruef("H schliesst die Steuerung", not m.offen)
	await taste(KEY_P); await warte(.3); pruef("Fotomodus", m.foto and paused); var o: Vector3 = s.kamera.global_position; await taste(KEY_W, .6); await taste(KEY_SPACE, .4); await taste(KEY_Q, .3); pruef("Kamera fliegt frei", s.kamera.global_position.distance_to(o) > 3. and absf(s.kamera.rotation.z) > .1); await foto("m_foto"); var n0 := _bilder(); await taste(KEY_ENTER); await warte(.6); var neu := _bilder().filter(func(x): return x not in n0); pruef("Bild gespeichert", neu.size() == 1); for x in neu: DirAccess.remove_absolute("res://bilder/" + x); await taste(KEY_ESCAPE); await warte(.2); pruef("Fotomodus beendet", not m.foto and not paused and s.kamera.position.length() < .2 and absf(s.kamera.rotation.z) < .1)
	await taste(KEY_ESCAPE); await warte(.3); await klick(Vector2(250, 262 + 78 * 6 + 37)); await warte(1.); pruef("Neu beginnen", w.jetzt == w.LEER and w.wellen.is_empty() and s.position.x == 0.)
	var x: InputEventJoypadButton = InputEventJoypadButton.new(); x.button_index = JOY_BUTTON_START; x.pressed = true; Input.parse_input_event(x); await warte(.4); pruef("Controller: Start oeffnet", m.offen)
func _bilder() -> Array: var d := DirAccess.open("res://bilder"); return Array(d.get_files()).filter(func(x): return x.ends_with(".png")) if d else []
func reisen() -> void:
	Engine.time_scale = 2.; m.Einst.funde = {}
	for z in 10:
		w.versetze(z); await warte(4.2 if z < 8 else 2.5); await foto("r_%d" % z)
		if z < 8:
			var c: Vector2 = w.naechstes(z); var d := c.distance_to(Vector2(s.position.x, s.position.z)); pruef("Reise %s" % w.NAMEN[z], w.jetzt == z and d < 160. and absf(s.position.y - w.grund(s.position) - 1.7) < 1., "%.0f m vor dem Bauwerk, Hoehe %.1f" % [d, s.position.y]); pruef("  Wegmarke zeigt hin", w.ziel != Vector2.INF and w.ziel.distance_to(c) < 1.)
			var r: Vector2 = w.RICHT[z]; s.position = Vector3(c.x - r.x * 70., 30. + w.hoehe(c), c.y - r.y * 70.); s.fliegt = true; await warte(.4); pruef("  Bauwerk entdeckt", m.Einst.funde.has("b%d" % z)); pruef("  Welt entdeckt", m.Einst.funde.has("w%d" % z))
			await warte(1.); var t: Vector3 = w._drache() if z == 2 else w.tiere[z].n[0].position; s.gier = 0.; s.neig = 0.; s.position = t + Vector3(0, 5, 40); await warte(.35); pruef("  Tier entdeckt", m.Einst.funde.has("t%d" % z)); if z == 2: await foto("r_drache")
		else: pruef("Reise " + ["OBEN", "INNEN"][z - 8], m.Einst.funde.has(["oben", "innen"][z - 8]))
	pruef("Alles entdeckt", m.Einst.funde.size() == m.Einst.ALLE, "%d" % m.Einst.funde.size())
