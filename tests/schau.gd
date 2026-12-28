extends SceneTree
# Bildpaare fuer die Vorstellungsseite: jede Ansicht aus data/galerie/ansichten.json einmal ohne Farbe und einmal gemalt, gleiche Kamera, gleiche Zeit.
# pwsh -NoProfile -File tests/abseits.ps1 100 C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --resolution 1920x1080 -s tests/schau.gd -- b0,b1,oben   -> shots/schau_<name>_{roh,gemalt}.png
const Einst := preload("res://scripts/einstellungen.gd")
func _initialize() -> void: lauf()
func lauf() -> void:
	var w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; w.spieler.set_process(false); w.hud.visible = false; w.film.set_process(false); Einst.w.momente = false; w.spieler.fliegt = true
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/galerie/ansichten.json")); var namen: Array = Array(OS.get_cmdline_user_args()[0].split(","))
	for n in namen:
		for gemalt in [false, true]:
			w.stell_dich(alle[n]); w.malstil = 0 if gemalt else -1; w.stil_da = 0; w.farbe_da = 1. if gemalt else 0.
			w.spieler.kamera.position = Vector3.ZERO; w.spieler.kamera.basis = Basis.from_euler(Vector3(alle[n].neig, alle[n].gier, 0.)); w.spieler.kamera.fov = alle[n].sicht      # der Spieler steht still, also hier drehen
			for i in 24: await process_frame
			w.zeit = alle[n].zeit; await process_frame; await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://shots/schau_%s_%s.png" % [n, "gemalt" if gemalt else "roh"])
	print("FERTIG ", namen.size()); quit()
