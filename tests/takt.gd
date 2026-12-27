extends SceneTree
# Bildzeiten im laufenden Rundflug: godot --path . --resolution 2560x1440 -s tests/takt.gd -- ab=3 [sek=30]
func _initialize() -> void: lauf()
func lauf() -> void:
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); var sek := 25.
	for a in OS.get_cmdline_user_args(): if a.begins_with("sek="): sek = float(a.substr(4))
	for i in 40: await process_frame
	var vp := root.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); var z := []; var g := []; var c := []; var t0 := Time.get_ticks_usec(); var l := t0
	while l - t0 < sek * 1e6: await process_frame; var n := Time.get_ticks_usec(); z.append((n - l) / 1000.); l = n; g.append(RenderingServer.viewport_get_measured_render_time_gpu(vp)); c.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.)
	for q in [["Bild", z], ["GPU", g], ["Skripte", c]]: q[1].sort(); var m = q[1]; print("%-8s Mitte %.1f ms   95%% %.1f   99%% %.1f   laengstes %.1f" % [q[0], m[m.size() / 2], m[int(m.size() * .95)], m[int(m.size() * .99)], m[-1]])
	print("Aufloesung ", root.size); quit()
