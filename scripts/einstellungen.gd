extends RefCounted
# Einstellungen und Entdeckungen, gespeichert in user://everyward.cfg (im Browser dessen eigener Speicher).
# Tests und Filmaufnahmen lesen und schreiben nichts.
const DATEI := "user://everyward.cfg"
const VORGABE := {"stufe": -1, "vollbild": true, "sicht": 74.0, "bewegung": true, "kompass": true, "bilder": false, "maus": 1.0, "umkehr": false, "laut": 1.0, "sprache": ""}
static var w := VORGABE.duplicate()
static var funde := {}             # w0..w7 Welten, b0..b7 Bauwerke, t0..t7 Tiere, oben, innen
static var merken := false
const ALLE := 26

static func lade() -> void:
	merken = Engine.get_main_loop().get_script() == null and not OS.has_feature("movie") and DisplayServer.get_name() != "headless"
	if not merken: _beiseite(); return
	var c := ConfigFile.new(); if c.load(DATEI) != OK: return
	for k in VORGABE: var x = c.get_value("einstellungen", k, VORGABE[k]); if typeof(x) == typeof(VORGABE[k]): w[k] = x
	for k in c.get_value("atlas", "funde", []): funde[k] = true
static func sichere() -> void:
	if not merken: return
	var c := ConfigFile.new(); for k in w: c.set_value("einstellungen", k, w[k])
	c.set_value("atlas", "funde", funde.keys()); c.save(DATEI)

# Maus fangen. Tests tun nur so: Die echte Maus gehoert dem Menschen, der nebenher am Rechner arbeitet.
static var gespielt := false
static func maus_fangen(an: bool) -> void:
	if merken or OS.has_feature("web"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if an else Input.MOUSE_MODE_VISIBLE
	else: gespielt = an
static func maus_da() -> bool: return gespielt or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
static func _beiseite() -> void:      # Testfenster: kein Vollbild, kein Fokus, ausserhalb des Bildschirms
	if OS.has_feature("web") or DisplayServer.get_name() == "headless" or "sichtbar" in OS.get_cmdline_user_args(): return
	var f: Window = Engine.get_main_loop().root; f.unfocusable = true; if f.mode != Window.MODE_WINDOWED: f.mode = Window.MODE_WINDOWED
	f.position = Vector2i(-6000, 0); if OS.get_name() == "Windows": f.mode = Window.MODE_MINIMIZED; f.mode = Window.MODE_WINDOWED; f.position = Vector2i(-6000, 0)      # Verkleinern gibt den Fokus an das vorige Fenster zurueck
