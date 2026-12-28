extends CanvasLayer
# Pausenmenue (Esc), Einstellungen, Atlas, Fotomodus, Vollbild. Laeuft weiter, waehrend die Welt steht.
const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
const Zeile := preload("res://scripts/zeile.gd")
const AtlasZeile := preload("res://scripts/atlaszeile.gd")
var welt: Node3D
var web := OS.has_feature("web")
var offen := false
var foto := false
var seite := ""
var flaeche: Control
var schleier: ColorRect
var links: VBoxContainer
var rechts: VBoxContainer
var kopf: Label
var unter: Label
var leiste: Label
var blende: ColorRect
var weich := 0.0
var breit := 0.0
var gefangen := false              # Browser: Esc gibt die Maus frei, ohne dass eine Taste ankommt
var fang := 0.0                    # so lange noch versuchen, die Maus zu fangen (Browser sperren sie kurz nach Esc)
var fang_t := 0.0
var auf_t := 0
var f_ort := Vector3.ZERO
var f_gier := 0.0
var f_neig := 0.0
var f_roll := 0.0
var fenster: Control               # Ausschnitt, durch den man die rechte Seite sieht: laengere Seiten rollen
var balken: ColorRect
var roll := 0.0
var roll_ziel := 0.0
var _finger_y := INF
var f_sicht := 74.0
var f_weg := false

func _ready() -> void:
	layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS
	flaeche = Control.new(); flaeche.set_anchors_preset(Control.PRESET_FULL_RECT); flaeche.visible = false; add_child(flaeche)
	schleier = ColorRect.new(); schleier.set_anchors_preset(Control.PRESET_FULL_RECT); var m := ShaderMaterial.new(); m.shader = load("res://shaders/schleier.gdshader"); schleier.material = m; flaeche.add_child(schleier)
	var name_ := _text(58); name_.position = Vector2(126, 116); name_.text = Texte.t("name"); flaeche.add_child(name_)
	links = VBoxContainer.new(); links.position = Vector2(126, 262); links.custom_minimum_size = Vector2(430, 0); links.add_theme_constant_override("separation", 4); flaeche.add_child(links)
	kopf = _text(46); kopf.position = Vector2(700, 124); flaeche.add_child(kopf); unter = _text(26); unter.position = Vector2(702, 190); unter.modulate.a = .8; flaeche.add_child(unter)
	rechts = VBoxContainer.new(); rechts.position = Vector2(676, 262); rechts.custom_minimum_size = Vector2(1120, 0); rechts.add_theme_constant_override("separation", 0)
	fenster = Control.new(); fenster.anchor_bottom = 1.; fenster.offset_left = 664.; fenster.offset_right = 664. + 1156.; fenster.offset_top = 250.; fenster.offset_bottom = -28.; fenster.clip_contents = true; fenster.mouse_filter = Control.MOUSE_FILTER_PASS; flaeche.add_child(fenster); rechts.position = Vector2(12, 12); fenster.add_child(rechts)
	balken = ColorRect.new(); balken.color = Color(1, 1, 1, .5); balken.mouse_filter = Control.MOUSE_FILTER_IGNORE; fenster.add_child(balken)
	leiste = _text(26); leiste.anchor_right = 1.; leiste.anchor_top = 1.; leiste.anchor_bottom = 1.; leiste.offset_top = -72.; leiste.offset_bottom = -30.; leiste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; leiste.visible = false; add_child(leiste)
	var band := StyleBoxFlat.new(); band.bg_color = Color(.045, .05, .085, .72); band.set_content_margin_all(12); leiste.add_theme_stylebox_override("normal", band); leiste.offset_top = -56.; leiste.offset_bottom = 0.
	blende = ColorRect.new(); blende.set_anchors_preset(Control.PRESET_FULL_RECT); blende.color = Color(1, 1, 1, 0); blende.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(blende)
	_laut(); if not Einst.w.vollbild and not web and Einst.merken: get_window().mode = Window.MODE_WINDOWED
	if not web and Einst.merken: Einst.maus_fangen(true)
func _text(g: int) -> Label:
	var l := Label.new(); l.label_settings = welt.hud._schrift(g); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _laut() -> void:
	var v: float = Einst.w.laut * (.4 if offen else 1.); AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v * v, .00001))); AudioServer.set_bus_mute(0, v < .005)

# ------------------------------------------------------------------ Maus und Vollbild
func fange() -> void: fang = 0. if welt.finger and welt.finger.an else 2.6; fang_t = 0.
func finger_menue() -> void:
	if welt.galerie.an: welt.galerie.schliesse()
	elif foto: _foto_ende()
	else: oeffne()
func vollbild() -> void:
	if web: JavaScriptBridge.eval("window.vollbild && window.vollbild()"); return
	Einst.w.vollbild = not ist_vollbild(); get_window().mode = Window.MODE_FULLSCREEN if Einst.w.vollbild else Window.MODE_WINDOWED; Einst.sichere()
func ist_vollbild() -> bool: return JavaScriptBridge.eval("document.fullscreenElement ? 1 : 0") == 1 if web else get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]

# ------------------------------------------------------------------ Auf und zu
func oeffne(s := "") -> void:
	if offen: _seite(s); return
	if welt.film.an: welt.film.abbruch()
	if welt.galerie.an: welt.galerie.schliesse()
	if foto: _foto_ende()
	offen = true; auf_t = Time.get_ticks_msec(); fang = 0.; get_tree().paused = true; Einst.maus_fangen(false); welt.hud.visible = false; flaeche.visible = true; _laut(); _liste(); _seite(s)
func schliesse(maus := true) -> void:
	offen = false; seite = ""; get_tree().paused = false; Einst.sichere(); welt.hud.visible = true; _laut(); if maus: fange()
	var f := get_viewport().gui_get_focus_owner(); if f: f.release_focus()
func zurueck() -> void:
	if seite == "": schliesse(); return
	var s := seite; _seite(""); links.get_node(s).grab_focus()
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT and Einst.merken and not web and not offen and not foto and not welt.film.an and not welt.galerie.an: oeffne()

func _zeile(wo: Container, text: String, h: float, g: int) -> Control:
	var z := Zeile.new(); z.text = text; z.g = g; z.schrift = welt.hud._schrift(g).font; z.custom_minimum_size = Vector2(wo.custom_minimum_size.x, h); z.farbe = welt.FARBE[welt.jetzt] if welt.jetzt < 8 else Color(.62, .78, 1.); wo.add_child(z); return z
func _leere(c: Container) -> void: for k in c.get_children(): c.remove_child(k); k.queue_free()

func _liste() -> void:
	_leere(links)
	var l := [["weiter", schliesse], ["rund", func(): schliesse(); welt.film.start()], ["atlas", _seite.bind("atlas")], ["gal", func(): welt.galerie.oeffne()], ["foto", _foto_an], ["einst", _seite.bind("einst")], ["steu", _seite.bind("steu")], ["neu", func(): schliesse(); _blende(welt.beginne_neu)]]
	if not web: l.append(["ende", func(): Einst.sichere(); get_tree().quit()])
	for x in l: var z := _zeile(links, Texte.t("m_" + x[0]), 74., 38); z.name = x[0]; z.gewaehlt.connect(x[1])
	links.get_child(0).grab_focus()

func _seite(s: String) -> void:
	seite = s; for z in links.get_children(): z.aktiv = z.name == s
	roll = 0.; roll_ziel = 0.; rechts.size = Vector2.ZERO; _leere(rechts); kopf.visible = s != ""; unter.visible = s == "atlas"; if s == "": return
	kopf.text = Texte.t("m_" + s)
	if s == "einst": _einstellungen()
	elif s == "atlas": _atlas()
	else: _steuerung()
	for z in rechts.get_children(): if z.focus_mode == Control.FOCUS_ALL: z.grab_focus(); break

# ------------------------------------------------------------------ Rollen: Mausrad, Finger, und die Auswahl zieht den Ausschnitt mit
func _rollweite() -> float: return maxf(rechts.get_combined_minimum_size().y + 24. - fenster.size.y, 0.)
func _rolle(dt: float) -> void:
	var w := _rollweite(); roll_ziel = clampf(roll_ziel, 0., w); roll = lerpf(roll, roll_ziel, 1. - exp(-dt * 16.)); if absf(roll - roll_ziel) < .4: roll = roll_ziel
	rechts.position.y = 12. - roll; balken.visible = w > 0.
	if w > 0.: var h := fenster.size.y; var l := h * h / (h + w); balken.size = Vector2(4., l); balken.position = Vector2(fenster.size.x - 8., (h - l) * roll / w)
func _zeig(z: Control) -> void:         # Zeile ganz ins Bild holen
	if z == null or z.get_parent() != rechts: return
	if z.position.y < roll_ziel + 8.: roll_ziel = z.position.y - 8.
	elif z.position.y + z.size.y + 24. > roll_ziel + fenster.size.y: roll_ziel = z.position.y + z.size.y + 24. - fenster.size.y
func _input(e: InputEvent) -> void:
	if not offen: return
	if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if e.pressed and _rollweite() > 0.: roll_ziel = clampf(roll_ziel + (-1. if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.) * 130. * (e.factor if e.factor > 0. else 1.), 0., _rollweite())
		get_viewport().set_input_as_handled()
	elif e is InputEventPanGesture: roll_ziel = clampf(roll_ziel + e.delta.y * 40., 0., _rollweite())
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _finger_y = e.position.y + roll if e.pressed and seite == "atlas" else INF
	elif e is InputEventMouseMotion and _finger_y != INF: roll_ziel = clampf(_finger_y - e.position.y, 0., _rollweite()); roll = roll_ziel      # die Liste klebt am Finger
	elif (e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion) and e.is_pressed(): (func(): if offen: _zeig(get_viewport().gui_get_focus_owner())).call_deferred()

# ------------------------------------------------------------------ Einstellungen
func _wahl(k: String, wert: Callable, tun: Callable) -> void:
	var z := _zeile(rechts, Texte.t("e_" + k), 59., 32); z.wert = wert; z.schritt.connect(func(r: int): tun.call(r); _laut(); Einst.sichere())
func _schalter(k: String, n: String) -> void: _wahl(k, func(): return Texte.t("an" if Einst.w[n] else "aus"), func(_r): Einst.w[n] = not Einst.w[n])
func _regler(k: String, n: String, von: float, bis: float, st: float, wie: Callable) -> void:
	var z := _zeile(rechts, Texte.t("e_" + k), 59., 32); z.wert = wie; z.regler = func(): return (Einst.w[n] - von) / (bis - von)
	var setz := func(v: float): Einst.w[n] = clampf(snappedf(v, st), von, bis); _laut(); if n == "sicht": welt.spieler.kamera.fov = Einst.w[n]
	z.schritt.connect(func(r: int): setz.call(Einst.w[n] + r * st); Einst.sichere()); z.gesetzt.connect(func(f: float): setz.call(von + f * (bis - von)); Einst.sichere())
func _einstellungen() -> void:
	_wahl("stufe", func(): return Texte.t("stufen")[welt.stufe], func(r): setze_stufe(posmod(welt.stufe + r, 3)))
	_wahl("malen", func(): return welt.malstil_name(), func(r): welt.setze_malstil(welt.malstil + (r if r != 0 else 1)))
	_wahl("voll", func(): return Texte.t("an" if ist_vollbild() else "aus"), func(_r): vollbild())
	_regler("sicht", "sicht", 60., 100., 2., func(): return "%d°" % Einst.w.sicht)
	_schalter("bew", "bewegung"); _schalter("mom", "momente"); _schalter("komp", "kompass"); _schalter("bilder", "bilder")
	_regler("maus", "maus", .2, 3., .1, func(): return "%.1f" % Einst.w.maus)
	_schalter("umkehr", "umkehr")
	_regler("laut", "laut", 0., 1., .05, func(): return "%d %%" % roundi(Einst.w.laut * 100.))
	_wahl("sprache", func(): return "English" if Texte.sprache == "en" else "Deutsch", func(_r): wechsle_sprache())
	var z := _zeile(rechts, Texte.t("e_reset"), 59., 32); z.gewaehlt.connect(_vorgabe)
func _vorgabe() -> void:
	for k in Einst.VORGABE: if k not in ["vollbild", "sprache"]: Einst.w[k] = Einst.VORGABE[k]
	welt.setze_stufe(1 if web else 2); welt.setze_malstil(Einst.VORGABE.malen); welt.selbst = web; welt.spieler.kamera.fov = Einst.w.sicht; _laut(); Einst.sichere()
func setze_stufe(n: int) -> void: welt.setze_stufe(n); welt.selbst = false; Einst.w.stufe = n; Einst.sichere()
func wechsle_sprache() -> void:
	Texte.sprache = "de" if Texte.sprache == "en" else "en"; Einst.w.sprache = Texte.sprache; Einst.sichere()
	if web: JavaScriptBridge.eval("window.spracheMerken && window.spracheMerken('%s')" % Texte.sprache)
	if offen: _neu_sprache.call_deferred()
func _neu_sprache() -> void:
	var i := 0
	for z in rechts.get_children(): if z.has_focus(): i = z.get_index()
	_liste(); _seite(seite); if i < rechts.get_child_count() and rechts.get_child(i).focus_mode == Control.FOCUS_ALL: rechts.get_child(i).grab_focus()

# ------------------------------------------------------------------ Atlas
func _atlas() -> void:
	unter.text = Texte.t("atlas_kopf") % [Einst.funde.size(), Einst.ALLE]
	for w in 10:
		var z := AtlasZeile.new(); var ks: Array = ["w%d" % w, "b%d" % w, "t%d" % w] if w < 8 else [["oben", "innen"][w - 8]]; z.name = "z%d" % w; z.schrift = welt.hud._schrift(30).font; z.an = Einst.funde.has(ks[0]); z.reisen = Texte.t("reisen")
		z.text = (Texte.t("titel")[w] if z.an else Texte.t("unbekannt")) if w < 8 else Texte.t("planet" if w == 8 else "herz") if z.an else Texte.t("unbekannt"); z.unten = Texte.t("namen")[w].capitalize() if w < 8 else Texte.t("obenkurz" if w == 8 else "innenkurz"); z.punkt = welt.FARBE[w] if w < 8 else Color(.8, .85, 1.) if w == 8 else Color(1., .8, .5)
		for i in ks.size(): var j: bool = Einst.funde.has(ks[i]); z.bilder.append({"k": ks[i], "da": j, "tex": welt.galerie.vorschau(ks[i]), "name": "·  ·  ·" if not j else Texte.t("stile")[w + 1] if i == 0 else Texte.t("bau" if i == 1 else "tier")[w]})
		rechts.add_child(z); z.gewaehlt.connect(_reise.bind(w)); z.bild_gewaehlt.connect(_reise_bild)
func _reise_bild(k: String) -> void: schliesse(); _blende(_stell_hin.bind(k))
func _stell_hin(k: String) -> void:
	welt.film.stopp(); if welt.galerie.durch.tor != null: welt.galerie.durch.tor_weg()
	welt.stell_dich(welt.galerie.ansichten[k])
func _reise(w: int) -> void: schliesse(); _blende(welt.versetze.bind(w))
func _blende(tun: Callable) -> void:
	var t := create_tween(); t.tween_property(blende, "color:a", 1., .28); t.tween_callback(tun); t.tween_interval(.12); t.tween_property(blende, "color:a", 0., .9)

# ------------------------------------------------------------------ Steuerung
func _steuerung() -> void:
	for x in Texte.t("steu_f" if welt.finger.an else "steu"):
		if web and x[1] == "F12": continue
		var c := Control.new(); c.custom_minimum_size = Vector2(1120, 56); rechts.add_child(c)
		for i in 3: var l := _text(28); l.text = x[i] % (Texte.tief() + (" / C" if not web else "")) if "%s" in x[i] else x[i]; l.position = Vector2([26., 690., 900.][i], 8.); l.modulate.a = [1., 1., .7][i]; c.add_child(l)

# ------------------------------------------------------------------ Fotomodus: die Welt steht, die Kamera ist frei
func _foto_an() -> void:
	if welt.film.an and welt.galerie.an: return
	if offen: schliesse(false)
	if welt.film.an: welt.film.stopp()
	var k: Camera3D = welt.spieler.kamera; foto = true; f_weg = false; get_tree().paused = true; welt.hud.visible = false; f_ort = k.global_position; f_gier = k.global_rotation.y; f_neig = k.global_rotation.x; f_roll = 0.; f_sicht = k.fov; leiste.text = Texte.t("foto_f" if welt.finger.an else "foto"); leiste.visible = true; auf_t = Time.get_ticks_msec(); fange()
func _foto_ende() -> void: foto = false; leiste.visible = false; get_tree().paused = false; welt.hud.visible = true; welt.spieler.kamera.position = Vector3.ZERO
func _foto_lauf(dt: float) -> void:
	var k: Camera3D = welt.spieler.kamera; var ein := Input.get_vector("li", "re", "vor", "zur"); var bl := Input.get_vector("bli", "bre", "bho", "bti"); f_gier -= bl.x * dt * 1.6; f_neig = clampf(f_neig - bl.y * dt * 1.2, -1.55, 1.55)
	var h := Input.get_action_strength("hoch") - (1. if Input.is_physical_key_pressed(KEY_C) or Input.is_physical_key_pressed(KEY_CTRL) or Input.is_action_pressed("tief") and not Input.is_physical_key_pressed(KEY_Q) else 0.)
	f_roll = clampf(f_roll + (float(Input.is_physical_key_pressed(KEY_Q)) - float(Input.is_physical_key_pressed(KEY_E))) * dt * .7, -PI / 2., PI / 2.)
	var b := Basis.from_euler(Vector3(f_neig, f_gier, 0)); f_ort += (b * Vector3(ein.x, 0, ein.y) + Vector3.UP * h) * dt * (22. if Input.is_action_pressed("schnell") else 7.)
	var o: Vector3 = welt.spieler.position; f_ort = o + (f_ort - o).limit_length(60.); f_ort.y = maxf(f_ort.y, maxf(welt.hoehe(Vector2(f_ort.x, f_ort.z)), 0.) + .3)
	k.global_position = f_ort; k.rotation = Vector3(f_neig, f_gier, f_roll); k.fov = lerpf(k.fov, f_sicht, 1. - exp(-dt * 9.)); welt._kacheln_pflegen(); leiste.modulate.a = 1.
func bild() -> void:
	if f_weg: return
	f_weg = true; var hv: bool = welt.hud.visible; var lv := leiste.visible; welt.hud.visible = false; leiste.visible = false; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); var n := "everyward-%s.png" % Time.get_datetime_string_from_system().replace(":", "-").replace("T", "-")
	if foto or not welt.galerie.an: var k: Camera3D = welt.spieler.kamera; var kp := k.global_position; var kr := k.global_rotation; Einst.merke_foto(im, {"w": welt.jetzt, "p": [kp.x, kp.y, kp.z], "gier": kr.y, "neig": kr.x, "sicht": k.fov, "zeit": welt.zeit, "innen": welt.innen, "mal": welt.malstil, "m": [welt.tier_mitte.x, welt.tier_mitte.y, welt.tier_mitte.z]})
	if web: JavaScriptBridge.download_buffer(im.save_png_to_buffer(), n, "image/png")
	else:
		var wo := "res://bilder" if not OS.has_feature("template") else OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Everyward"); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(wo))      # fertiges Programm: in den Bilderordner
		if wo.begins_with("res") and not FileAccess.file_exists("res://bilder/.gdignore"): FileAccess.open("res://bilder/.gdignore", FileAccess.WRITE).close()      # sonst landeten Fotos in der Browserfassung
		Einst.nebenher(im.save_png.bind(wo.path_join(n))); n = "bilder/" + n if wo.begins_with("res") else wo.path_join(n)
	welt.hud.visible = hv; leiste.visible = lv; f_weg = false; blende.color.a = .7; create_tween().tween_property(blende, "color:a", 0., .5)
	if foto: leiste.text = Texte.t("bild") % n; get_tree().create_timer(2.5).timeout.connect(func(): leiste.text = Texte.t("foto_f" if welt.finger.an else "foto"))
	else: welt.hud.melde(Texte.t("bild") % n)

const SEITE := "https://kaveyro.github.io/everyward/"
func karte() -> void:                              # Link zu genau dieser Ansicht in die Zwischenablage
	var k: String = welt.karte(); if web: JavaScriptBridge.eval("window.KARTE && window.KARTE('%s')" % k)
	else: DisplayServer.clipboard_set(SEITE + "#v=" + k)
	_sag(Texte.t("karte"))

# ------------------------------------------------------------------ Eingaben
func _unhandled_input(e: InputEvent) -> void:
	if web and welt.hud.wartet or blende.color.a > .5: return
	var frisch := Time.get_ticks_msec() - auf_t < 250; var weg := true
	if e.is_action_pressed("pause") or offen and e.is_action_pressed("ui_cancel"):
		if frisch: pass
		elif offen and e is InputEventJoypadButton and e.button_index == JOY_BUTTON_START: schliesse()
		elif offen: zurueck()
		elif foto: _foto_ende(); fange()
		else: oeffne()
	elif e.is_action_pressed("voll"): vollbild()
	elif e.is_action_pressed("bild"): bild()
	elif e.is_action_pressed("karte") and not offen and not welt.galerie.an and not welt.film.an: karte()
	elif e.is_action_pressed("galerie") and not offen: welt.galerie.oeffne()
	elif e.is_action_pressed("malen") and not (offen and e is InputEventJoypadButton): welt.schalte_malen(); _sag(Texte.t("gemalt") % welt.malstil_name())
	elif e.is_action_pressed("atlas"): _kurz("atlas")
	elif e.is_action_pressed("hilfe"): _kurz("steu")
	elif offen: weg = false
	elif e.is_action_pressed("foto") and foto: _foto_ende(); fange()
	elif e.is_action_pressed("foto"): _foto_an()
	elif e.is_action_pressed("stufe"): setze_stufe((welt.stufe + 1) % 3); welt.hud.melde(Texte.t("stufe")[welt.stufe])
	elif e.is_action_pressed("sprache"): wechsle_sprache(); welt.hud.melde("Deutsch" if Texte.sprache == "de" else "English")
	elif foto:
		if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: pass      # Finger: scripts/finger.gd
		elif e is InputEventMouseMotion and (Einst.maus_da() or e.button_mask & MOUSE_BUTTON_MASK_LEFT): var f: float = .0021 * Einst.w.maus * f_sicht / 74.; f_gier -= e.relative.x * f; f_neig = clampf(f_neig - e.relative.y * f * (-1. if Einst.w.umkehr else 1.), -1.55, 1.55)
		elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: f_sicht = clampf(f_sicht * (.93 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.075), 12., 110.)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not frisch:
			if Einst.maus_da(): bild()
			else: fange()
		elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER] or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y: bild()
	else: weg = false
	if weg: get_viewport().set_input_as_handled()

func _sag(m: String) -> void:
	if foto: leiste.text = m; _sag_t = 1.8
	elif not offen: welt.hud.melde(m)
var _sag_t := 0.0
func _kurz(s: String) -> void:                     # dieselbe Taste oeffnet und schliesst
	if offen and seite == s: schliesse()
	else: oeffne(s)

func _process(dt: float) -> void:
	weich = move_toward(weich, 1. if offen else 0., dt * 6.); breit = lerpf(breit, 1. if seite != "" else 0., 1. - exp(-dt * 12.)); flaeche.modulate.a = weich; flaeche.visible = weich > 0.; schleier.material.set_shader_parameter("breit", breit)
	if offen: _rolle(dt)
	if foto: _foto_lauf(minf(dt, .1))
	if get_tree().paused and not welt.galerie.an: welt._malen(dt)      # die Welt steht, die Farbe trocknet weiter
	if _sag_t > 0.: _sag_t -= dt; if _sag_t <= 0. and foto: leiste.text = Texte.t("foto_f" if welt.finger.an else "foto")
	var jetzt := Einst.maus_da()
	if fang > 0.:
		fang -= dt; fang_t -= dt
		if jetzt or offen: fang = 0.
		elif fang_t <= 0.: fang_t = .45; Einst.maus_fangen(true)
		if fang <= 0. and web and not jetzt and not offen and not foto: welt.hud.melde(Texte.t("klick"), 4.)
	if web:
		if gefangen and not jetzt and not offen:
			if foto: _foto_ende()
			if welt.galerie.an and not welt.film.an: welt.galerie.schliesse()
			else: oeffne()
		gefangen = jetzt
		if welt.meldet: _lage()
func _lage() -> void:                              # fuer tests/bedienung.mjs
	var s = welt.spieler; var z = get_viewport().gui_get_focus_owner(); var p = s.kamera.global_position
	JavaScriptBridge.eval("window.LAGE=%s" % JSON.stringify({x = s.position.x, y = s.position.y, z = s.position.z, gier = s.gier, neig = s.neig, fliegt = s.fliegt, jetzt = welt.jetzt, kosmos = welt.kosmos, innen = welt.innen, stufe = welt.stufe, sprache = Texte.sprache, film = welt.film.an, teil = welt.film.i, teil_t = welt.film.t, maus = Einst.maus_da(), menue = offen, seite = seite, roll = roll, foto = foto, malstil = welt.malstil, farbe = welt.farbe_da, galerie = welt.galerie.an, vor = welt.galerie.blick.k if welt.galerie.an and welt.galerie.blick != null else "", gx = welt.galerie.ort.x, gz = welt.galerie.ort.z, fotos = Einst.fotos.size(), lebt = welt.galerie.durch.da, tor = welt.galerie.durch.tor != null, finger = welt.finger.an, zeile = z.text if z is Zeile else "", funde = Einst.funde.keys(), kx = p.x, kz = p.z, kfov = s.kamera.fov, zeit = welt.zeit, moment = welt.momente.w, moment_t = welt.momente.t, einst = Einst.w}))
