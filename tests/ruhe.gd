extends SceneTree
# Wie ruhig ist die Malerei beim Gehen? Zwei Bilder nacheinander (eine Sechzigstelsekunde Schritt), Unterschied gemalt gegen ungemalt.
# godot --path . -s tests/ruhe.gd -- [stil=0]
const ORT := [[1, 480, 3, -640, 0, 0], [2, 1235, 3, -310, 190, 2], [3, 740, 3, 440, 262, 3], [5, 1000, 3, -520, 100, 3], [7, 310, 3, 320, 312, 3], [0, 0, 3, -190, 0, 3]]
func _initialize() -> void: lauf()
func lauf() -> void:
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; w.hud.visible = false; w.set_process(false); w.spieler.set_process(false); var stil := 0
	for a in OS.get_cmdline_user_args(): if a.begins_with("stil="): stil = int(a.substr(5))
	for o in ORT:
		var werte := []
		for m in [-1, stil]:
			w.malstil = m; w.farbe_da = 1. if m >= 0 else 0.; w.wellen = []; w.grundw = o[0]; w.jetzt = o[0]; w.stimm = w._eins(o[0]); w.stimm2 = w._eins(o[0] - 4); w.h_neu = w._eins(o[0]); w.h_neu2 = w._eins(o[0] - 4); w.h_lauf = 1.; w.leer = 0.
			var s = w.spieler; s.gier = -deg_to_rad(o[4]); s.neig = deg_to_rad(o[5]); s.kamera.rotation = Vector3(s.neig, s.gier, 0); s.kamera.fov = 78.; var vor := Vector3(-sin(s.gier), 0, -cos(s.gier)); var p0 := Vector3(o[1], 0, o[3]); p0.y = maxf(w.hoehe(Vector2(p0.x, p0.z)), 0.) + o[2]; var alt: Image; var su := 0.; var ha := 0.
			for i in 30:
				s.position = p0 + vor * i * 8. / 60.; w.zeit = 4.; w._global(); w._stimmung(0.); w._malen(0.); w._kacheln_pflegen(); w._tiere_pflegen(0.); await process_frame; await RenderingServer.frame_post_draw
				if i < 24: continue
				var im := root.get_texture().get_image(); im.convert(Image.FORMAT_L8)
				if alt: var a := alt.get_data(); var b := im.get_data(); var n := 0; for k in range(0, a.size(), 7): var d := absi(a[k] - b[k]); su += d; ha += float(d > 40); n += 1
				if i == 29: werte.append([su / (5. * im.get_data().size() / 7.), 100. * ha / (5. * im.get_data().size() / 7.)])
				alt = im
		print("%-10s Unterschied je Bild: ungemalt %.2f  gemalt %.2f   harte Spruenge: %.2f %%  gemalt %.2f %%" % [w.NAMEN[o[0]], werte[0][0], werte[1][0], werte[0][1], werte[1][1]])
	quit()
