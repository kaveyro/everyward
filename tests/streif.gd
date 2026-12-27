extends SceneTree
# Streifzug: geht in jeder Welt an zufaelligen Orten auf Augenhoehe umher und legt Bilder mit Anzeige ab. godot --path . -s tests/streif.gd -- saat=1 welten=0,1,2,3
func _initialize() -> void: lauf()
func lauf() -> void:
	var saat := 1; var welten := PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("saat="): saat = int(a.substr(5))
		elif a.begins_with("welten="): welten = PackedInt32Array(Array(a.substr(7).split(",")).map(func(x): return int(x)))
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; var s = w.spieler; var r := RandomNumberGenerator.new(); r.seed = saat
	for z in welten:
		for i in 3:
			w.wellen = []; w.grundw = z; w.jetzt = z; w.innen = false; var p := Vector2(r.randf_range(-900, 900), r.randf_range(-900, 900)); s.fliegt = false; s.gier = r.randf() * TAU; s.neig = r.randf_range(-.08, .12); s.tempo = Vector3.ZERO; s.position = Vector3(p.x, w.hoehe(p) + 3., p.y); w.h_neu = w._eins(z); w.h_neu2 = w._eins(z - 4); w.h_lauf = 1.
			s.auto = {"richtung": Vector2(0, -1), "hoch": 0., "boost": 0., "gier": s.gier, "neig": s.neig, "flug": false}; w.stimm = w._eins(z); w.stimm2 = w._eins(z - 4)
			w.gesehen_alle()
			for k in 90: s.ladung = Vector2.ZERO; await process_frame
			await RenderingServer.frame_post_draw; print(z, " ", i, " gier ", snappedf(s.gier, .01), " neig ", snappedf(s.neig, .01), " ", s.position.snapped(Vector3.ONE), " ueber Grund ", snappedf(s.position.y - w.hoehe(Vector2(s.position.x, s.position.z)), .1)); root.get_texture().get_image().save_jpg("res://shots/st_%d_%d.jpg" % [z, i], .9)
	quit()
