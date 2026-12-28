extends SceneTree
# Bilder ohne Spielen: godot --path . -s tests/bild.gd -- name:wahrheit,x,hoehe,z,blick,neigung[,alter[,vorher[,innen]]] ...
# alter: Sekunden seit der Welle (weglassen = Verwandlung fertig), vorher: Wahrheit davor
func _initialize() -> void: lauf()
func lauf() -> void:
	var t0 := Time.get_ticks_msec(); var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; if w.get("hud") == null: quit(1); return
	print("Laden ms ", Time.get_ticks_msec() - t0); w.hud.visible = "hud" in OS.get_cmdline_user_args(); w.set_process(false); w.spieler.set_process(false)
	for a in OS.get_cmdline_user_args():      # env=eigenschaft=wert setzt zum Vergleichen eine Umgebungseigenschaft
		if a.begins_with("env="): w.env.set(a.get_slice("=", 1), str_to_var(a.get_slice("=", 2)))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stil="): w.malstil = int(a.substr(5)); w.farbe_da = 1. if w.malstil >= 0 else 0.; w.stil_da = w.malstil      # gilt fuer alle folgenden Bilder
		if not ":" in a: continue
		var n := a.get_slice(":", 0); var v := a.get_slice(":", 1).split_floats(","); var s = w.spieler; var id := int(v[0]); var alt := v[6] if v.size() > 6 else -1.; var vor := int(v[7]) if v.size() > 7 else 8
		w.wellen = []; w.grundw = id if alt < 0. else vor; w.jetzt = id; w.innen = v.size() > 8 and v[8] > 0.; s.position = Vector3(v[1], 0, v[3]); var p := Vector2(v[1], v[3])
		if alt >= 0.: w.wellen = [{"p": p, "t": alt, "r": .5 + 30. * alt + 11. * alt * alt, "w": id}]
		s.position.y = maxf(w.hoehe(p), 0.) + v[2]; s.gier = -deg_to_rad(v[4]); s.neig = deg_to_rad(v[5]); s.kamera.rotation = Vector3(s.neig, s.gier, 0); s.kamera.fov = 78.; s.tempo = Vector3.ZERO
		var f := 1. if alt < 0. else 1. - exp(-alt * .9); w.stimm = w._eins(vor).lerp(w._eins(id), f); w.stimm2 = w._eins(vor - 4).lerp(w._eins(id - 4), f); w.h_alt2 = w._eins(vor - 4); w.h_neu2 = w._eins(id - 4); w.leer = 1. - w.stimm.dot(Vector4.ONE) - w.stimm2.dot(Vector4.ONE); w.h_alt = w._eins(vor); w.h_neu = w._eins(id); w.h_lauf = 1. if alt < 0. else minf(alt / 5.5, 1.)
		w.k_ist = w.krumm_ziel(); w.innen_wert = clampf(-w.k_ist * 300., 0., 1.); w.kosmos = w.innen_wert * .85 if w.innen else smoothstep(170., 520., s.position.y); w.tier_mitte = Vector3(v[1], clampf(s.position.y - 25., 0., 110.), v[3]); w.zeit = v[9] if v.size() > 9 else 4.
		for i in 8: w.tier_da[i] = 1. if i == id and alt < 0. else 0.
		for i in 24: w._global(); w._stimmung(0.); w._malen(0.); w._kacheln_pflegen(); w._tiere_pflegen(0.); await process_frame
		var t1 := Time.get_ticks_usec(); for i in 40: w._global(); w._stimmung(0.); w._malen(0.); w._kacheln_pflegen(); w._tiere_pflegen(0.); await process_frame
		await RenderingServer.frame_post_draw; var im := root.get_texture().get_image(); im.save_jpg("res://shots/%s.jpg" % n, .9); print(n, "  Bild ms %.1f  Dreiecke %.1f Mio  Aufrufe %d" % [(Time.get_ticks_usec() - t1) / 40000., RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	quit()
