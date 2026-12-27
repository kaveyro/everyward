extends SceneTree
# Fliegt den Rundflug ohne Bild und meldet, wo die Kamera durch Baeume, Inseln oder Bauwerke fliegt.
# godot --headless --path . -s tests/kurs.gd      Zeile: Zeit, Abschnitt, Ort, Wahrheit, was
func _initialize() -> void: los()
func los() -> void:
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; w.set_process(false); w.film.set_process(false); var s = w.spieler; s.set_process(false); w.film.start()
	var form := {}; var letzte := ""; var t := 0.; var n := 0
	for i in range(8): form[i] = _huelle(w.netz("T%d_1" % i))
	while w.film.an and t < 400.:
		var ab: int = w.film.i; w.film._process(1. / 30.); w._process(1. / 30.); s._process(1. / 30.); t += 1. / 30.
		var p: Vector3 = s.position; var j: int = w.jetzt; if j == 8 or p.y > 200. or w.innen: continue
		var was := ""
		for k in w.kacheln:
			if absf(k.pos.x + 64. - p.x) > 90. or absf(k.pos.y + 64. - p.z) > 90.: continue
			for g in 8:
				var mm = k.pfl[g][0]; if mm == null or not k.da[g]: continue
				for q in mm.multimesh.instance_count:
					var x: Transform3D = mm.multimesh.get_instance_transform(q); var o := Vector2(k.pos.x + x.origin.x, k.pos.y + x.origin.z); var d := o.distance_to(Vector2(p.x, p.z)); if d > 30.: continue
					var m: float = x.basis.x.length(); var h: float = (p.y - w.hoehe(o)) / m; var z := int(floorf(h)); if z < 0 or z >= form[g].size() or w.gilt(o, g) < .5: continue
					if d / m < form[g][z] + .4: was = "T%d (Hoehe %.1f, Abstand %.1f)" % [g, h * m, d]
		if was.get_slice(" ", 0) != letzte.get_slice(" ", 0) and was != "": n += 1; print("%.1f s  Abschnitt %d  (%.0f, %.0f, %.0f)  %s  %s" % [t, ab, p.x, p.y, p.z, w.NAMEN[j], was])
		letzte = was
	print("Dauer %.0f s, %d Beruehrungen" % [t, n]); quit()
func _huelle(m: ArrayMesh) -> Array:                 # groesster Radius je Meter Hoehe
	var r := []; for v: Vector3 in m.surface_get_arrays(0)[0]:
		var z := int(floorf(v.y)); if z < 0: continue
		while r.size() <= z: r.append(0.)
		r[z] = maxf(r[z], Vector2(v.x, v.z).length())
	return r
