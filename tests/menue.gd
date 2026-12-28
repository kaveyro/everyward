extends SceneTree
# Bedient Menue, Atlas, Fotomodus und Rundflug mit echten Tastenereignissen, Bilder in shots/. Teile: menue, reisen, malen, durch. bash tests/menue.sh
var w; var s; var m; var fehler := 0
func pruef(n: String, ok: bool, zus := "") -> void: print("ok     " if ok else "FEHLER ", n, "  ", zus, "" if ok else "  [%d Bilder in %.1f s, laengstes %.0f ms, Weltzeit %.2f]" % [bilder, dauer, langs, weltzeit]); if not ok: fehler += 1
var bilder := 0; var dauer := 0.; var weltzeit := 0.
var langs := 0.                    # laengstes Bild waehrend des letzten Wartens, in ms
func warte(t: float) -> void:
	var a := Time.get_ticks_usec(); var v := a; langs = 0.; bilder = 0; var z: float = w.zeit if w else 0.
	while Time.get_ticks_usec() - a < t * 1e6:
		await process_frame; var n := Time.get_ticks_usec(); langs = maxf(langs, (n - v) / 1000.); bilder += 1
		v = n
	dauer = (v - a) / 1e6; weltzeit = (w.zeit if w else 0.) - z
func bis(c: Callable, t := 6.) -> void:      # wartet auf ein Ereignis statt auf die Uhr, sonst faellt der Test auf einem ausgelasteten Rechner durch
	var a := Time.get_ticks_msec(); while not c.call() and Time.get_ticks_msec() - a < t * 1000.: await warte(.05)
func taste(k: int, d := .05) -> void:
	for an in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = an; Input.parse_input_event(e); await warte(d if an else .12)
func rad(k: int) -> void:
	for an in [true, false]: var e := InputEventMouseButton.new(); e.button_index = k; e.factor = 1.; e.position = Vector2(1000, 600); e.global_position = e.position; e.pressed = an; Input.parse_input_event(e)
func klick(p: Vector2) -> void:
	p = root.get_final_transform() * p; var b := InputEventMouseMotion.new(); b.position = p; b.global_position = p; Input.parse_input_event(b); await process_frame
	for an in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = p; e.global_position = p; e.pressed = an; Input.parse_input_event(e); await warte(.05)
	await warte(.1)
func foto(n: String) -> void: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("res://shots/%s.jpg" % n, .9)
func _initialize() -> void: lauf()
func lauf() -> void:
	w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; s = w.spieler; m = w.menue; await warte(.5)
	if "reisen" in OS.get_cmdline_user_args(): await reisen()
	elif "durch" in OS.get_cmdline_user_args(): await durch()
	elif "malen" in OS.get_cmdline_user_args(): await malen()
	else: await menue()
	print("FEHLER: %d" % fehler if fehler else "Alles in Ordnung"); quit(fehler)
func menue() -> void:
	await taste(KEY_T); await warte(1.); pruef("T startet den Rundflug", w.film.an); await taste(KEY_T); pruef("T beendet ihn", not w.film.an and s.auto == null)
	for k in [KEY_W, KEY_SPACE, KEY_A]: w.film.ab(4); await warte(.8); var g: float = s.gier; await taste(k); pruef("Rundflug: %s uebernimmt" % OS.get_keycode_string(k), not w.film.an and s.auto == null and absf(s.gier - g) < .3)
	w.film.ab(4); await warte(.5); await klick(Vector2(900, 500)); pruef("Rundflug: Klick uebernimmt", not w.film.an)
	w.versetze(1); await warte(1.); var vor: Vector3 = s.position; var fu: int = m.Einst.funde.size(); w.film.ab(4); await warte(1.5); await foto("m_rund"); var n: int = w.film.i; await taste(KEY_RIGHT); await warte(2.5); pruef("Rundflug: Pfeil rechts springt weiter", w.film.an and w.film.i > n, "%d nach %d" % [n, w.film.i]); n = w.film.i; await taste(KEY_LEFT); await warte(2.5); pruef("Rundflug: Pfeil links springt zurueck", w.film.an and w.film.i <= n, "%d" % w.film.i)
	await taste(KEY_ESCAPE); pruef("Rundflug: Esc beendet und oeffnet das Menue", not w.film.an and m.offen and paused); pruef("  und bringt an den alten Ort", w.jetzt == 1 and s.position.distance_to(vor) < 3., "%.1f m" % s.position.distance_to(vor)); pruef("  und entdeckt nichts", m.Einst.funde.size() == fu, "%d" % m.Einst.funde.size())
	var z: float = w.zeit; var p: Vector3 = s.position; await warte(.5); pruef("Welt steht im Menue", w.zeit == z and s.position == p); await foto("m_haupt")
	await taste(KEY_DOWN); await taste(KEY_DOWN); await taste(KEY_ENTER); pruef("Tastatur: Atlas", m.seite == "atlas"); await foto("m_atlas_leer"); await taste(KEY_ESCAPE); pruef("Esc geht eine Ebene zurueck", m.offen and m.seite == "" and root.gui_get_focus_owner().name == "atlas"); await warte(.3); await taste(KEY_ESCAPE); pruef("Esc schliesst", not m.offen and not paused)
	await warte(.3); await taste(KEY_ESCAPE); await warte(.3); await klick(Vector2(250, 262 + 78 * 5 + 37)); pruef("Maus: Einstellungen", m.seite == "einst"); await warte(.3); await foto("m_einst")
	var E = m.Einst; var st: int = w.stufe; await taste(KEY_RIGHT); pruef("Grafikstufe weiter", w.stufe == (st + 1) % 3); await taste(KEY_LEFT); pruef("Grafikstufe zurueck", w.stufe == st)
	for i in 3: await taste(KEY_DOWN)
	await warte(.05); await taste(KEY_RIGHT); pruef("Sichtfeld", E.w.sicht == 76. and absf(s.kamera.fov - 76.) < .1); await klick(Vector2(676 + 1120 - 110 - 130, 262 + 59 * 10 + 31)); pruef("Lautstaerke mit der Maus", absf(E.w.laut - .5) < .06, "%.2f" % E.w.laut); var y := 262 + 59 * 11 + 31; await klick(Vector2(1500, y)); await warte(.2); pruef("Sprache", m.Texte.sprache == "de" and m.kopf.text == "Einstellungen"); await foto("m_einst_de"); await klick(Vector2(1500, y)); await warte(.2)
	await klick(Vector2(800, 262 + 59 * 12 + 31)); pruef("Zuruecksetzen", E.w.sicht == 74. and E.w.laut == 1.)
	for k in ["w0", "b0", "t0", "w1", "w5", "b5", "w7", "t7", "oben", "innen"]: E.funde[k] = true
	await taste(KEY_M); await warte(.3); await foto("m_atlas")
	for k in 6: rad(MOUSE_BUTTON_WHEEL_DOWN)
	await warte(.6); pruef("Mausrad rollt den Atlas", m.roll > 300., "%.0f von %.0f" % [m.roll, m._rollweite()]); await foto("m_atlas_unten")
	for k in 40: rad(MOUSE_BUTTON_WHEEL_UP)
	await warte(.6); pruef("  und zurueck", m.roll == 0.); for k in 12: await taste(KEY_DOWN, .02)
	var fo = root.gui_get_focus_owner(); pruef("  Tastatur zieht die Liste mit", fo != null and fo.get_parent() == m.rechts and m.roll_ziel > 0. and fo.position.y >= m.roll_ziel - 1. and fo.position.y + fo.size.y <= m.roll_ziel + m.fenster.size.y, "%s, rollt auf %.0f" % [fo.name if fo else "nichts", m.roll_ziel])
	m._reise_bild("t1"); await warte(1.6); pruef("  Gemaelde fuehrt an seinen Ort", not m.offen and w.jetzt == 1 and s.position.distance_to(Vector3(w.galerie.ansichten.t1.p[0], w.galerie.ansichten.t1.p[1], w.galerie.ansichten.t1.p[2])) < 8.); await foto("m_atlas_ort"); await taste(KEY_M); await warte(.3); await taste(KEY_H); await warte(.3); await foto("m_steu"); await taste(KEY_H); pruef("H schliesst die Steuerung", not m.offen)
	await taste(KEY_P); await warte(.3); pruef("Fotomodus", m.foto and paused); var o: Vector3 = s.kamera.global_position; await taste(KEY_W, .6); await taste(KEY_SPACE, .4); await taste(KEY_Q, .3); pruef("Kamera fliegt frei", s.kamera.global_position.distance_to(o) > 3. and absf(s.kamera.rotation.z) > .1); await foto("m_foto"); var n0 := _bilder(); await taste(KEY_ENTER); await warte(.6); await bis(func(): return _bilder().size() > n0.size()); m.Einst.warte_arbeit(); var neu := _bilder().filter(func(x): return x not in n0); pruef("Bild gespeichert", neu.size() == 1); for x in neu: DirAccess.remove_absolute("res://bilder/" + x); await taste(KEY_ESCAPE); await warte(.2); pruef("Fotomodus beendet", not m.foto and not paused and s.kamera.position.length() < .2 and absf(s.kamera.rotation.z) < .1)
	await taste(KEY_ESCAPE); await warte(.3); await klick(Vector2(250, 262 + 78 * 7 + 37)); await warte(1.); pruef("Neu beginnen", w.jetzt == w.LEER and w.wellen.is_empty() and s.position.x == -20., "Welt %d, Wellen %d, Ort %s, Menue %s, Foto %s" % [w.jetzt, w.wellen.size(), s.position, m.offen, m.foto])
	var x: InputEventJoypadButton = InputEventJoypadButton.new(); x.button_index = JOY_BUTTON_START; x.pressed = true; Input.parse_input_event(x); await warte(.4); pruef("Controller: Start oeffnet", m.offen)
func _bilder() -> Array: var d := DirAccess.open("res://bilder"); return Array(d.get_files()).filter(func(x): return x.ends_with(".png")) if d else []
func reisen() -> void:
	Engine.time_scale = 2.; m.Einst.funde = {}
	for z in 10:
		w.versetze(z); await warte(4.2 if z < 8 else 2.5); await foto("r_%d" % z)
		if z < 8:
			var c: Vector2 = w.naechstes(z); var d := c.distance_to(Vector2(s.position.x, s.position.z)); pruef("Reise %s" % w.NAMEN[z], w.jetzt == z and d < 160. and absf(s.position.y - w.grund(s.position) - 1.7) < 1., "%.0f m vor dem Bauwerk, Hoehe %.1f" % [d, s.position.y]); pruef("  Wegmarke zeigt hin", w.ziel != Vector2.INF and w.ziel.distance_to(c) < 1.)
			var r: Vector2 = w.RICHT[z]; s.position = Vector3(c.x - r.x * 70., 30. + w.hoehe(c), c.y - r.y * 70.); s.fliegt = true; await bis(func(): return m.Einst.funde.has("b%d" % z) and m.Einst.funde.has("w%d" % z)); pruef("  Bauwerk entdeckt", m.Einst.funde.has("b%d" % z), "laengstes Bild %.0f ms" % langs); pruef("  Welt entdeckt", m.Einst.funde.has("w%d" % z))
			await warte(1.); var t: Vector3 = w._drache() if z == 2 else w.tiere[z].n[0].position; s.gier = 0.; s.neig = 0.; s.position = t + Vector3(0, 5, 40); await bis(func(): return m.Einst.funde.has("t%d" % z), 2.); pruef("  Tier entdeckt", m.Einst.funde.has("t%d" % z)); if z == 2: await foto("r_drache")
		else: pruef("Reise " + ["OBEN", "INNEN"][z - 8], m.Einst.funde.has(["oben", "innen"][z - 8]))
	pruef("Alles entdeckt", m.Einst.funde.size() == m.Einst.ALLE, "%d" % m.Einst.funde.size())
func malen() -> void:                              # gemalte Welt und Galerie
	var E = m.Einst; var g = w.galerie; w.versetze(1); await warte(1.5); pruef("Die Welt ist von Anfang an gemalt", w.malstil == 0 and w.farbe_da == 1. and w.leinwand.visible)
	await taste(KEY_B); await warte(1.); pruef("B schaltet aus", w.malstil == -1 and E.w.malen == -1 and not w.leinwand.visible and w.env.adjustment_enabled); await taste(KEY_B); await warte(1.); pruef("B schaltet wieder an", w.malstil == 0 and w.farbe_da == 1. and w.leinwand.visible)
	w.setze_malstil(4); await taste(KEY_B); pruef("B merkt sich den Stil: aus", w.malstil == -1); await taste(KEY_B); pruef("  und derselbe wieder an", w.malstil == 4, w.malstil_name()); w.setze_malstil(0); await taste(KEY_B); await warte(1.)
	await taste(KEY_P); await warte(.4); await taste(KEY_B); await warte(1.); pruef("B im Fotomodus", m.foto and w.malstil == 0 and w.farbe_da == 1.); var vorher := _bilder(); await taste(KEY_ENTER); await warte(.6); pruef("Foto auf der Staffelei", E.fotos.size() == 1 and E.foto_bild(E.fotos[0]) != null)
	m.Einst.warte_arbeit()
	for f in _bilder(): if f not in vorher: DirAccess.remove_absolute("res://bilder/" + f)
	var fp: Array = E.fotos[0].p; await taste(KEY_ESCAPE); await warte(.4); pruef("Fotomodus zu", not m.foto and not paused); w.setze_malstil(-1); E.funde = {"w5": true, "b1": true, "innen": true, "oben": true}; E.gemalt = {"b1": true}
	await taste(KEY_ESCAPE); await warte(.3); for i in 3: await taste(KEY_DOWN)
	await taste(KEY_ENTER); await warte(1.); pruef("Galerie ueber das Menue", g.an and paused and not m.offen and root.disable_3d); await taste(KEY_ESCAPE); await warte(.2); pruef("Esc zurueck in die Welt", not g.an and not paused and not m.offen and not root.disable_3d and w.hud.visible)
	await warte(.3); await taste(KEY_V); await warte(.8); pruef("V oeffnet die Galerie", g.an)
	var o: Vector3 = g.ort; await taste(KEY_W, .5); pruef("Gehen im Saal", g.ort.distance_to(o) > .8, "%.1f m" % g.ort.distance_to(o))
	for i in 24: var a := i * TAU / 24.; g.ort = Vector3(0, 1.7, 0); g.gier = -a; g.tempo = Vector2(sin(a), -cos(a)) * 200.; await process_frame; await process_frame; if g.hinein != null: g.hinein = null
	pruef("Waende halten", Vector2(g.ort.x, g.ort.z).length() < 13.)
	g.tempo = Vector2.ZERO; g.ort = Vector3(7.4, 1.7, 7.4); g.ort = Vector3(6., 1.7, 6.); g.gier = -atan2(1, -1); g.neig = .07; await warte(1.2); pruef("Neues Bild malt sich", g.blick != null and g.blick.k == "w5" and g.blick.gemalt > .1 and g.blick.gemalt < 1., "%s" % (g.blick.gemalt if g.blick else "nichts")); await foto("ma_malt"); await bis(func(): return g.blick.gemalt == 1.); pruef("  und ist fertig", g.blick.gemalt == 1. and E.gemalt.has("w5"))
	g.ort = Vector3(0, 1.7, 9.); g.gier = PI; g.neig = .07; await warte(.4); pruef("Unentdecktes bleibt Vorzeichnung", g.blick != null and g.blick.k == "w2" and not g.blick.da); await foto("ma_leer"); await taste(KEY_ENTER); await warte(.2); pruef("  und laesst niemanden hinein", g.hinein == null and g.an)
	g.ort = Vector3(6., 1.7, 6.); g.gier = -atan2(1, -1); await warte(.3); var D = g.durch; await warte(1.2); pruef("Bild lebt", D.bild == g.blick and D.da == 1. and w.jetzt == 5 and paused, "%s" % D.da); var zt: float = w.zeit; await bis(func(): return w.zeit > zt + .1, 2.); pruef("  und bewegt sich", w.zeit > zt + .1, "%.2f s, laengstes Bild %.0f ms" % [w.zeit - zt, langs]); await taste(KEY_ENTER); await warte(.7); await foto("ma_gang"); for i in 40: if g.an: await warte(.05)
	await warte(.1); await foto("ma_da1"); var A = g.ansichten.w5; pruef("Hinein ins Bild", not g.an and w.jetzt == 5 and s.position.distance_to(Vector3(A.p[0], A.p[1], A.p[2])) < 4. and absf(wrapf(s.gier - A.gier, -PI, PI)) < .01, "%s" % s.position); pruef("  Welt ist noch gemalt", w.farbe_da == 1. and w.leinwand.visible); await warte(1.6); await foto("ma_da2"); await bis(func(): return w.farbe_da == 0. and not w.leinwand.visible, 9.); pruef("  Farbe verfliegt", w.farbe_da == 0. and not w.leinwand.visible); await foto("ma_da3")
	for z in [["innen", 0., -1.2], ["oben", 0., 1.4]]:
		await taste(KEY_V); await warte(.5); g.ort = Vector3(0, 1.7, 1.2 if z[0] == "innen" else 0.); g.gier = 0.; g.neig = z[2]; await warte(.3); pruef("Blick auf " + z[0], g.blick != null and g.blick.k == z[0]); await taste(KEY_ENTER)
		for i in 80: if g.an: await warte(.05)
		await warte(.2); await foto("ma_" + z[0]); pruef("  hinein", not g.an and (w.innen if z[0] == "innen" else w.kosmos > .8)); await warte(.5)
	await taste(KEY_V); await warte(.5); var st: Dictionary = g.bilder.filter(func(b): return b.k == "e0")[0]; g.ort = st.p + st.n * 2.2; g.ort.y = 1.7; g.gier = atan2(st.n.x, st.n.z); g.neig = -.12; await warte(.4); pruef("Eigenes Foto haengt", g.blick != null and g.blick.k == "e0" and g.blick.da); await foto("ma_foto"); await klick(Vector2(900, 500))
	for i in 80: if g.an: await warte(.05)
	await warte(.2); pruef("  hinein ins eigene Foto", not g.an and s.position.distance_to(Vector3(fp[0], fp[1], fp[2])) < 6., "%.1f m" % s.position.distance_to(Vector3(fp[0], fp[1], fp[2])))
	for k in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT]: var x := InputEventJoypadButton.new(); x.button_index = k; x.pressed = true; Input.parse_input_event(x); await warte(.3); x = x.duplicate(); x.pressed = false; Input.parse_input_event(x); await warte(.1); pruef("Controller " + ("malt" if k == JOY_BUTTON_DPAD_RIGHT else "oeffnet die Galerie"), w.malstil == 0 if k == JOY_BUTTON_DPAD_RIGHT else g.an)
func durch() -> void:                              # lebende Gemaelde: hinein, der Rahmen in der Landschaft, zu Fuss zurueck
	var E = m.Einst; var g = w.galerie; var D = g.durch; E.funde = {"w5": true}; E.gemalt = {"w5": true}; w.versetze(1); await warte(.6); await taste(KEY_V); await warte(.6); g.ort = Vector3(6., 1.7, 6.); g.gier = -atan2(1, -1); g.neig = 0.; await warte(1.); await taste(KEY_ENTER)
	for i in 80: if g.an: await warte(.05)
	await warte(.3)
	pruef("Rahmen steht in der Landschaft", D.tor != null and D.kasten.visible == (D.g.sv.render_target_update_mode == SubViewport.UPDATE_ALWAYS)); var F: Transform3D = D.tor.fenster; var hin: Vector3 = -F.basis.z; s.position = F * Vector3(0, 0, -2.5); s.position.y = maxf(s.position.y - 1., w.hoehe(Vector2(s.position.x, s.position.z)) + 1.7); s.fliegt = false; s.tempo = Vector3.ZERO; s.gier = atan2(hin.x, hin.z); s.neig = 0.; await warte(.4); await foto("ma_tor"); await taste(KEY_W, 1.6); await warte(.2)
	pruef("Zu Fuss zurueck in den Saal", g.an and paused and D.tor == null and g.ort.distance_to(D.g.bilder.filter(func(b): return b.k == "w5")[0].p) < 6., "%s" % g.ort); await foto("ma_zurueck"); await taste(KEY_ESCAPE); await warte(.4); pruef("  Esc bleibt in dieser Welt", not g.an and not paused and w.jetzt == 5 and s.position.distance_to(F.origin) < 5., "%.1f m" % s.position.distance_to(F.origin))
	w.versetze(1); await warte(1.); var alt := [s.position, w.jetzt]; await taste(KEY_V); await warte(.5); var B: Dictionary = g.bilder.filter(func(b): return b.k == "w5")[0]; g.ort = B.p + B.n * 1.2; g.ort.y = 1.7; g.gier = atan2(B.n.x, B.n.z); g.neig = 0.; g.tempo = Vector2.ZERO; await warte(1.6); pruef("Anderes Bild lebt, die Welt wartet", D.bereit(B) and w.jetzt == 5); await taste(KEY_ESCAPE); await warte(.5); pruef("  Esc bringt an den alten Ort", w.jetzt == alt[1] and s.position.distance_to(alt[0]) < 3. and D.tor == null, "%.1f m" % s.position.distance_to(alt[0])); await foto("ma_heim")
	await taste(KEY_V); await warte(.5); g.ort = B.p + B.n * 1.2; g.ort.y = 1.7; g.gier = atan2(B.n.x, B.n.z); g.neig = 0.; await warte(1.6); await taste(KEY_W, 1.); await warte(.2); pruef("Zu Fuss durch den Rahmen", not g.an and not paused and D.tor != null and w.jetzt == 5); w.versetze(2); await warte(.3); pruef("  Reise nimmt den Rahmen mit", D.tor == null)
