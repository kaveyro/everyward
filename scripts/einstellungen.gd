extends RefCounted
# Einstellungen und Entdeckungen, gespeichert in user://everyward.cfg (im Browser dessen eigener Speicher).
# Tests und Filmaufnahmen lesen und schreiben nichts.
const DATEI := "user://everyward.cfg"
const VORGABE := {"stufe": -1, "vollbild": true, "sicht": 74.0, "bewegung": true, "kompass": true, "momente": true, "bilder": false, "maus": 1.0, "umkehr": false, "laut": 1.0, "sprache": "", "malen": 0, "malwahl": 0}
static var w := VORGABE.duplicate()
static var funde := {}             # w0..w7 Welten, b0..b7 Bauwerke, t0..t7 Tiere, oben, innen
static var gemalt := {}            # Bilder der Galerie, die sich schon fertig gemalt haben
static var fotos := []             # eigene Fotos auf den Staffeleien: Ansicht und Dateiname, hoechstens 4
static var foto_tex := {}
static var merken := false
const ALLE := 26

static func lade() -> void:
	merken = Engine.get_main_loop().get_script() == null and not OS.has_feature("movie") and DisplayServer.get_name() != "headless"
	if not merken: _beiseite(); return
	var c := ConfigFile.new(); if c.load(DATEI) != OK: return
	for k in VORGABE: var x = c.get_value("einstellungen", k, VORGABE[k]); if typeof(x) == typeof(VORGABE[k]): w[k] = x
	if int(c.get_value("einstellungen", "stand", 1)) < 2 and w.malen == -1: w.malen = 0      # seit Stand 2 ist die Welt von Anfang an gemalt
	for k in c.get_value("atlas", "funde", []): funde[k] = true
	for k in c.get_value("galerie", "gemalt", []): gemalt[k] = true
	fotos = c.get_value("galerie", "fotos", [])
static func sichere() -> void:
	if not merken: return
	var c := ConfigFile.new(); for k in w: c.set_value("einstellungen", k, w[k])
	c.set_value("einstellungen", "stand", 2)
	c.set_value("atlas", "funde", funde.keys()); c.set_value("galerie", "gemalt", gemalt.keys()); c.set_value("galerie", "fotos", fotos); c.save(DATEI)

static var arbeit := []             # laufende Nebenarbeiten
static func nebenher(c: Callable) -> void:      # Speichern haelt das Spiel nicht an. Der Browser hat keine Threads
	if OS.has_feature("web"): c.call(); return
	arbeit.append(WorkerThreadPool.add_task(c))
static func warte_arbeit() -> void:
	for x in arbeit: WorkerThreadPool.wait_for_task_completion(x)
	arbeit = []

static func merke_foto(im: Image, a: Dictionary) -> void:      # auf 3:2 geschnitten auf die Staffelei
	var g := im.get_size(); var b := mini(g.x, int(g.y * 1.5)); var h := mini(g.y, int(g.x / 1.5)); var k := im.get_region(Rect2i((g.x - b) / 2, (g.y - h) / 2, b, h)); k.resize(960, 640, Image.INTERPOLATE_LANCZOS); a.sicht = rad_to_deg(2. * atan(tan(deg_to_rad(a.sicht) * .5) * h / g.y))
	a.datei = "user://galerie/%d.webp" % Time.get_ticks_usec() if not merken else "user://galerie/%s.webp" % Time.get_datetime_string_from_system().replace(":", "-")
	if merken: DirAccess.make_dir_recursive_absolute("user://galerie"); nebenher(k.duplicate().save_webp.bind(a.datei, true, .85))
	k.convert(Image.FORMAT_RGB8); k.generate_mipmaps(); foto_tex[a.datei] = ImageTexture.create_from_image(k); fotos.append(a)
	while fotos.size() > 4: var x: Dictionary = fotos.pop_front(); foto_tex.erase(x.datei); if merken: DirAccess.remove_absolute(x.datei)
	sichere()
static func foto_bild(a: Dictionary) -> Texture2D:
	if not foto_tex.has(a.datei): var im := Image.new(); if im.load_webp_from_buffer(FileAccess.get_file_as_bytes(a.datei)) == OK: im.generate_mipmaps(); foto_tex[a.datei] = ImageTexture.create_from_image(im)
	return foto_tex.get(a.datei)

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
