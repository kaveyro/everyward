extends SceneTree
# Bilder aus der Galerie: godot --path . -s tests/saal.gd -- name:x,z,blick,neigung ...  alles: alles entdeckt, foto: eigene Fotos auf die Staffeleien
func _initialize() -> void: lauf()
func lauf() -> void:
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; var g = w.galerie; var E = w.Einst; var a := OS.get_cmdline_user_args(); var t := Time.get_ticks_msec()
	for k in g.ansichten: if "alles" in a or k in ["w1", "b1", "w5", "t5", "innen", "w7"]: E.funde[k] = true; E.gemalt[k] = true
	if "foto" in a: for k in ["t1", "b7"]: var im := Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://data/galerie/%s.webp" % k)); E.merke_foto(im, g.ansichten[k].duplicate())
	g.oeffne(); print("Saal bauen ms ", Time.get_ticks_msec() - t); g.t_auf = 3.
	for x in a:
		if not ":" in x: continue
		var v := x.get_slice(":", 1).split_floats(","); g.ort = Vector3(v[0], 1.7, v[1]); g.gier = -deg_to_rad(v[2]); g.neig = deg_to_rad(v[3]); g.t_auf = 8.; for i in 30: await process_frame
		var t1 := Time.get_ticks_usec(); for i in 30: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("res://shots/%s.jpg" % x.get_slice(":", 0), .92); print(x, "  Bild ms %.1f  Blick %s" % [(Time.get_ticks_usec() - t1) / 30000., g.blick.k if g.blick else "-"])
	quit()
