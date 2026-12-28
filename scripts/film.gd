extends CanvasLayer
# Rundflug: eine einzige Kamerafahrt ohne Schnitt. Aus dem leeren Papier in die Welten, durch Rahmen in den Saal der Galerie und durch Gemaelde wieder hinaus.
# Das Drehbuch steht in data/rundflug.json, tests/flug.py prueft es ohne Spiel. Hier wird daraus eine Bahn (kubische Splines, in Ort und Blick zweimal stetig),
# dazu Regie: Wellen rufen, Tiere auf ihren Platz stellen, Rahmen in die Landschaft setzen, Bilder malen. scripts/durchgang.gd macht den nahtlosen Wechsel.
# Bewegen uebernimmt an Ort und Stelle, Maus sieht sich um, Pfeile springen, Esc bringt zurueck, wo man war.
const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
const Durch := preload("res://scripts/durchgang.gd")
const SICHT := 68.0
const PAPIER := Color(.955, .945, .92)
var welt: Node3D
var an := false
var buch := []                     # Abschnitte, abwechselnd Welt und Saal
var TK := 3.0                      # Sekunden je Takt
var V := 3.5                       # m/s auf jeder Schwelle
var i := 0
var t := 0.0                       # Sekunden im Abschnitt
var bis := 99                      # fuer Aufnahmen: vor diesem Abschnitt aufhoeren
var bahn := {}
var ziel = null                    # Bild, durch das es hinausgeht
var gerufen := 0
var rahmen := false                # steht der Rahmen fuer den Rueckweg schon?
var start_lage = null
var hub := 0.0                     # Abstand zum Boden retten
var schau := Vector2.ZERO          # Umsehen mit der Maus
var schau_z := Vector2.ZERO
var schau_t := 9.0
var danach := -1                   # Sprung hinter dem Papier
var papier := 0.0
var musik: AudioStreamPlayer       # Windows. Im Browser spielt die Seite selbst (web/quelle/start.js): seite
var seite = null
var lautheit := -60.0              # dB
var musik_t := 0.0
# Anzeige
var balken := 0.0
var oben: ColorRect
var unten: ColorRect
var decke: ColorRect
var strich: Control
var k_ort: Label
var k_titel: Label
var k_stil: Label
var k_fleck: TextureRect
var titel: Label
var motto: Label
var tipp: Label
var karte_t := 99.0
var titel_t := 99.0
var titel_d := 7.4
var tipp_t := 0.0
var vorschau := false              # hinter der Startseite im Browser: nur der erste Abschnitt, ohne Schrift und Ton, immer wieder

func _ready() -> void:
	layer = 4; process_mode = Node.PROCESS_MODE_ALWAYS; var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/rundflug.json")); buch = d.buch; TK = d.takt; V = d.schwelle; var u := 0.
	for a in buch: a.ab = u; u += a.dauer * TK
	oben = _flaeche(Color.BLACK); unten = _flaeche(Color.BLACK); unten.anchor_top = 1.; unten.anchor_bottom = 1.
	k_fleck = TextureRect.new(); k_fleck.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; k_fleck.mouse_filter = Control.MOUSE_FILTER_IGNORE; k_fleck.anchor_top = 1.; k_fleck.anchor_bottom = 1.; add_child(k_fleck)
	decke = _flaeche(PAPIER); decke.set_anchors_preset(Control.PRESET_FULL_RECT); strich = Control.new(); strich.set_anchors_preset(Control.PRESET_FULL_RECT); strich.mouse_filter = Control.MOUSE_FILTER_IGNORE; strich.draw.connect(_zeichne); add_child(strich); visible = false
func _flaeche(c: Color) -> ColorRect: var r := ColorRect.new(); r.color = c; r.anchor_right = 1.; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(r); return r
func _baue() -> void:              # Schriften erst, wenn die Anzeige steht
	k_fleck.texture = welt.hud.grund
	k_ort = _text(25, 0); k_titel = _text(66, 0); k_stil = _text(29, 0); titel = _text(104, 1); motto = _text(32, 1); tipp = _text(21, 1); move_child(decke, -1)
	if OS.has_feature("web"): seite = JavaScriptBridge.get_interface("MUSIK")
	else:
		var p := "res://data/klang/rundflug.ogg"; var o: AudioStream = load(p) if ResourceLoader.exists(p) else AudioStreamOggVorbis.load_from_file(p) if FileAccess.file_exists(p) else null
		if o != null: musik = AudioStreamPlayer.new(); musik.stream = o; add_child(musik)
func _spiele(ab_s: float) -> void:
	if seite: seite.ab(ab_s)
	elif musik: musik.play(ab_s)
func _musik_ort() -> float: return float(seite.ort()) if seite else musik.get_playback_position() if musik and musik.playing else -1.      # -1: es klingt nichts
func leiser() -> float: return .4 if an and (musik or seite) else 1.      # die Klaenge der Welt treten zurueck
func _text(g: int, mitte: int) -> Label:
	var l := Label.new(); l.label_settings = welt.hud._schrift(g); l.label_settings.shadow_color = Color(0, 0, 0, .5); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.anchor_right = 1.; l.anchor_top = 1.; l.anchor_bottom = 1.; l.modulate.a = 0.
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if mitte else HORIZONTAL_ALIGNMENT_LEFT; add_child(l); return l

# ------------------------------------------------------------------ Anfang, Ende, Uebernehmen
func start(n := 0) -> void:
	if an: return
	if k_ort == null: _baue()
	var g = welt.galerie; if g.an: g.schliesse()
	start_lage = welt.lage(); an = true; danach = n; papier = 0. if n == 0 and welt.jetzt < 8 else .99; schau = Vector2.ZERO; schau_z = Vector2.ZERO; schau_t = 9.; tipp_t = 9. if not OS.has_feature("movie") else 0.; karte_t = 99.; titel_t = 99.; visible = true; welt.toene.welle.volume_db = -8.; welt.hud.aus = true; welt.hud.ansage_t = 99.; welt.hud.tipp_t = 0.
func zeige_vor() -> void: start(); vorschau = true; papier = 1.; tipp_t = 0.
func ab(n: int) -> void: an = false; start(n); danach = n; papier = 1.      # mitten hinein, fuer Pruefungen und Aufnahmen
func stopp() -> void:              # uebernehmen, wo die Kamera gerade ist
	if not an: return
	an = false; danach = -1; welt.toene.welle.volume_db = -3.; welt.hud.aus = false; karte_t = maxf(karte_t, 5.); titel_t = maxf(titel_t, 8.); var g = welt.galerie; var s = welt.spieler; ziel = null
	if g.an: _in_den_saal()
	else:
		var e: Vector3 = s.kamera.basis.get_euler(); s.gier = e.y; s.neig = clampf(e.x, -1.5, 1.5); s.roll = clampf(e.z, -.3, .3); s.tempo = s.tempo.limit_length(40.); s.kipp = Quaternion.IDENTITY; s.ladung = Vector2.ZERO; s.wahl = -1; s.wahl_t = 0.; s.am_boden = false; s.fliegt = true
		if welt.jetzt < 8 and welt.tier_fest.has(welt.jetzt): welt.tier_mitte = welt.tier_fest[welt.jetzt]
		g.ordne()
	welt.tier_fest = {}
func _in_den_saal() -> void:       # ab hier geht man selbst, und was noch nicht entdeckt ist, wird wieder Vorzeichnung
	var g = welt.galerie; var e: Vector3 = g.kamera.basis.get_euler(); g.ort = g.kamera.position; g.gier = e.y; g.neig = clampf(e.x, -1.5, 1.5); g.tempo = Vector2.ZERO; g.sanft = true; g.hinein = null; g.t_auf = 1.; g.auf_t = Time.get_ticks_msec(); g.durch.heim = start_lage; g.verblasse()
func abbruch() -> void:            # zurueck, wo man war
	if not an: return
	vorschau = false
	var g = welt.galerie; an = false; danach = -1; ziel = null; welt.toene.welle.volume_db = -3.; if g.an: g.verlasse()
	g.durch.raeume(); welt.tier_fest = {}; if start_lage != null: welt.stelle_lage(start_lage)
	g.ordne(); welt.hud.aus = false; papier = 0.; karte_t = 99.; titel_t = 99.; tipp_t = 0.
func dauer() -> float: return buch[i].dauer * TK

# ------------------------------------------------------------------ Kapitel
func kapitel() -> Array: return range(buch.size()).filter(func(n): return buch[n].raum == "welt" or n == buch.size() - 1)
func springe(r: int) -> void:
	if danach >= 0: return
	var k := kapitel(); var j := 0; for x in k.size(): if k[x] <= i: j = x
	if r < 0 and (i != k[j] or t > 5.): j += 1      # erst an den Anfang dieses Kapitels
	danach = k[clampi(j + r, 0, k.size() - 1)]; papier = maxf(papier, .01)

func stelle(n: int) -> void:       # hart hierher, das Papier deckt es zu
	if vorschau: i = 0; t = 0.; hub = 0.; welt.leere(); welt.k_ist = welt.krumm_ziel(); _beginne(); return
	var g = welt.galerie; var d = g.durch; if g.sv == null: g._baue()
	d.raeume(); i = n; t = 0.; hub = 0.; ziel = null; var a = buch[n]; for b in g.bilder: _zeig_bild(b, 1. if n > 0 and b.k == str(buch[n - 1].get("bild", "")) else 0. if not (b.da and Einst.gemalt.has(b.k)) else 1.)
	if a.raum == "welt":
		if g.an: g.verlasse()
		if n == 0: welt.leere(); welt.k_ist = welt.krumm_ziel()
		else: var b = bild(buch[n - 1].bild); welt.stell_dich(b.a); d.stelle_tor(b, Durch.ansicht(b)[0], 0, 0.)
	_beginne(); welt.farbe_da = 1. if welt.malstil >= 0 and welt.malt_schon() else 0.
	if a.raum != "welt":
		if not g.an: var x := _ort(0.); g.betrete(Transform3D(Basis.from_euler(Vector3(x[2].y, x[2].x, 0)), x[0]), Vector3.ZERO, SICHT)
	_spiele(a.ab)
	if n == 0: titel_t = -.6; titel_d = 6.6; titel.text = Texte.t("name"); motto.text = Texte.t("motto")

func _beginne() -> void:           # Regieanweisungen fuer Abschnitt i
	var a = buch[i]; bahn = _baue_bahn(i); gerufen = 0; rahmen = false; ziel = null
	if a.raum == "welt":
		if i > 0: karte(int(a.welt)) if a.welt != 1 or i < 3 else _karte(Texte.t("oben")[0], Texte.t("oben")[1], Texte.t("stile")[9])
	elif a.bild != "": ziel = bild(a.bild)
	else: titel_d = 7.4; titel_t = -(a.dauer - 3.2) * TK; titel.text = Texte.t("name"); motto.text = Texte.t("ende") % (Einst.ALLE - Einst.funde.size()) if Einst.funde.size() < Einst.ALLE else Texte.t("fertig")
func bild(k: String) -> Dictionary: return welt.galerie.bilder.filter(func(b): return b.k == k)[0]
func karte(w: int) -> void:
	if i < 8: _karte(Texte.t("namen")[w], Texte.t("titel")[w], Texte.t("stile")[w + 1 if welt.malstil <= 0 else welt.malstil] if welt.malstil >= 0 else "")
func _karte(a: String, b: String, c: String) -> void:
	if vorschau: return
	k_ort.text = a; k_titel.text = b; k_stil.text = c; karte_t = 0.

# ------------------------------------------------------------------ Bahn
static func _steig(x: Array, y: Array, v0: Vector3, v1: Vector3) -> Array:      # Steigungen des zweimal stetigen Splines mit festen Enden
	var n := x.size(); var c := []; var d := []; c.resize(n); d.resize(n); c[0] = 0.; d[0] = v0
	for j in range(1, n - 1):
		var h0: float = x[j] - x[j - 1]; var h1: float = x[j + 1] - x[j]; var r: Vector3 = 3. * ((y[j] - y[j - 1]) / h0 * h1 + (y[j + 1] - y[j]) / h1 * h0); var m: float = 2. * (h0 + h1) - h1 * c[j - 1]; c[j] = h0 / m; d[j] = (r - h1 * d[j - 1]) / m
	d[n - 1] = v1; for j in range(n - 2, 0, -1): d[j] -= c[j] * d[j + 1]
	return d
static func _blick(o: Vector3, z: Vector3) -> Vector3: var d := z - o; return Vector3(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()), SICHT)
static func _nach(n: Vector3) -> Vector3: return _blick(Vector3.ZERO, n) if absf(n.y) < .5 else Vector3(PI, PI / 2. * signf(n.y), SICHT)      # Blick entlang einer Achse, im Saal
func _baue_bahn(n: int) -> Dictionary:
	var a = buch[n]; var ws: bool = a.raum == "welt"; var x := []; var o := []; var g := []; var v0 := Vector3.ZERO; var v1 := Vector3.ZERO
	if n > 0:
		if ws: var b := bild(buch[n - 1].bild); var f: Transform3D = Durch.ansicht(b)[0]; x.append(0.); o.append(f.origin); g.append(Vector3(b.a.gier, b.a.neig, SICHT)); v0 = -f.basis.z * V
		else: var b := bild(buch[n - 1].tor); x.append(0.); o.append(b.p); g.append(_nach(b.n)); v0 = b.n * V
	for k in a.weg: x.append(k[0] * TK); o.append(Vector3(k[1], k[2], k[3])); g.append(_blick(o[-1], Vector3(k[4], k[5], k[6]))); if k.size() > 7: g[-1].z = k[7]
	if ws and a.has("tor"):
		if a.tor == "innen": g[-1] = Vector3(g[-2].x, -PI / 2., SICHT)
		else: g[-1].y = 0.
		v1 = -Basis.from_euler(Vector3(g[-1].y, g[-1].x, 0)).z * V
	elif not ws and a.bild != "": var b := bild(a.bild); x.append(a.dauer * TK); o.append(b.p); g.append(_nach(-b.n)); v1 = -b.n * V
	for j in range(1, g.size()): g[j].x = g[j - 1].x + wrapf(g[j].x - g[j - 1].x, -PI, PI)
	return {"x": x, "o": o, "ov": _steig(x, o, v0, v1), "g": g, "gv": _steig(x, g, Vector3.ZERO, Vector3.ZERO), "v1": v1}
func _ort(s: float) -> Array:      # [Ort, Tempo, (Gier, Neigung, Sichtfeld), deren Aenderung]
	var x: Array = bahn.x; var j := 0; while j < x.size() - 2 and s > x[j + 1]: j += 1
	var h: float = x[j + 1] - x[j]; var u := clampf((s - x[j]) / h, 0., 1.); var r := []
	for q in [[bahn.o, bahn.ov], [bahn.g, bahn.gv]]:
		var a: Vector3 = q[0][j]; var b: Vector3 = q[0][j + 1]; var m: Vector3 = q[1][j] * h; var n: Vector3 = q[1][j + 1] * h; var w := 1. - u
		r.append(a * (1. + 2. * u) * w * w + m * u * w * w + b * u * u * (3. - 2. * u) + n * u * u * (u - 1.)); r.append(((b - a) * 6. * u * w + m * w * (1. - 3. * u) + n * u * (3. * u - 2.)) / h)
	if s > x[-1]: r[0] += bahn.v1 * (s - x[-1])
	return r

# ------------------------------------------------------------------ Bild fuer Bild
func _process(dt: float) -> void:
	_anzeige(dt); if not an: return
	dt = minf(dt, .1); var g = welt.galerie
	if danach >= 0:
		papier += dt * 2.8; if papier < 1.: return
		papier = 1.; var n := danach; danach = -1; stelle(n)
	else: papier = maxf(papier - dt * .8, 0.)
	var a = buch[i]; var da := dauer(); if vorschau and t > da - 6.: danach = 0; return
	if t >= da:
		if (a.raum == "welt") == g.an: t -= da; i += 1; a = buch[i]; hub = 0.; _beginne(); da = dauer()
		elif t > da + .4: danach = mini(i + 1, buch.size() - 1); papier = .6; return      # sollte nie sein: hinter Papier weiter
	if i >= bis: _schluss(); return
	var takt := 1.; var m := _musik_ort() if not OS.has_feature("movie") else -1.
	if m >= 0.:                                    # das Bild folgt der Musik. Nach einem langen Haenger folgt sie dem Bild
		var ab_m: float = m - a.ab - t
		if absf(ab_m) < 1.5: takt = clampf(1. + ab_m * .3, .8, 1.2)
		elif m != musik_t: _spiele(a.ab + t)
		musik_t = m
	var neu := t + dt * takt
	if ziel != null and neu > da - .14 and not g.durch.bereit(ziel): neu = maxf(t, minf(neu, da - .14))      # die Welt hinter dem Bild ist noch nicht so weit
	t = neu; if a.raum == "saal" and a.bild == "" and t >= da: _schluss(); return
	_regie(a, dt); _stell_kamera(a, dt)

func _schluss() -> void:
	if OS.has_feature("movie"): get_tree().quit()
	stopp()

func _regie(a: Dictionary, dt: float) -> void:
	var g = welt.galerie; var tk := t / TK
	if a.raum == "welt":
		while gerufen < a.rufe.size() and tk >= a.rufe[gerufen][0]: var r = a.rufe[gerufen]; gerufen += 1; welt.rufe(int(r[1]), Vector2(r[2], r[3]))
		if a.has("innen") and tk >= a.innen and not welt.innen: welt.innen = true; welt.toene.welle.pitch_scale = .5; welt.toene.welle.play(); _karte(Texte.t("innen")[0], Texte.t("innen")[1], Texte.t("stile")[10])
		if a.has("tor") and not vorschau and not rahmen and tk >= a.tor_ab:
			rahmen = true; var b := bild(a.tor); var e: Vector3 = bahn.g[-1]; g.durch.stelle_tor(b, Transform3D(Basis.from_euler(Vector3(e.y, e.x, 0)) * Basis(Vector3.UP, PI), bahn.o[-1]), 0, 420.)
		_tiere(a, t)
	elif ziel != null and i + 1 < buch.size(): _tiere(buch[i + 1], t - dauer())
	if a.raum == "saal" or rahmen:                 # die Bilder malen sich, das naechste zuerst
		for b in g.bilder:
			if b.k.begins_with("e") or b.gemalt >= 1.: continue
			var d: Vector3 = b.p - g.kamera.position; var v: float = 1. / 1.5 if b == ziel else 1. / 3. if (-g.kamera.basis.z).dot(d.normalized()) > .75 or a.raum == "saal" and a.bild == "" and tk > 5. else 0.
			if v > 0.: _zeig_bild(b, minf(b.gemalt + dt * v, 1.))
func _zeig_bild(b: Dictionary, f: float) -> void:
	if b.k.begins_with("e"): return
	b.da = true; b.gemalt = f; b.m.set_shader_parameter("gemalt", f)
func _tiere(a: Dictionary, s: float) -> void:      # Tiere stehen dort, wo die Kamera sie braucht
	for w in a.get("tiere", {}): var m = a.tiere[w]; welt.tier_fest[int(w)] = Vector3(m[0], m[1], m[2]); welt.tier_ab[int(w)] = m[3] + s - welt.zeit

func _stell_kamera(a: Dictionary, dt: float) -> void:
	var x := _ort(t); var p: Vector3 = x[0]; var v: Vector3 = x[1]; var g = welt.galerie; var s = welt.spieler; var bew := 1. if Einst.w.bewegung else 0.
	schau_t += dt; if schau_t > 1.2: schau_z = schau_z.lerp(Vector2.ZERO, 1. - exp(-dt * 1.3))
	var bl := Input.get_vector("bli", "bre", "bho", "bti"); if bl.length() > .15: sieh(bl * dt * 1.4)
	schau = schau.lerp(schau_z, 1. - exp(-dt * 7.))
	var roll: float = clampf(x[3].x * minf(v.length(), 32.) * .024, -.26, .26) * cos(x[2].y) * bew; var ue: float = a.ab + t; var atem := Vector3(sin(ue * .83) + .6 * sin(ue * 1.37 + 1.), sin(ue * .61 + 2.) + .6 * sin(ue * 1.13), 0) * .0032 * bew
	var b := Basis.from_euler(Vector3(x[2].y, x[2].x, roll)) * Basis.from_euler(Vector3(atem.x - schau.y, atem.y - schau.x, 0))
	if g.an: g.kamera.transform = Transform3D(b, p); g.kamera.fov = x[2].z; return
	var bo: float = maxf(welt.hoehe(Vector2(p.x, p.z)), 0.) if not welt.innen and p.y < 160. else -1e3; var soll := maxf(bo + 1.75 - p.y, 0.); hub = lerpf(hub, soll, 1. - exp(-dt * (7. if soll > hub else 1.6))); hub = maxf(hub, soll - 1.1); if t > dauer() - 1.: hub *= clampf((dauer() - t), 0., 1.)
	p.y += hub; s.position = p; s.tempo = v; s.fliegt = true; s.am_boden = false; s.gier = wrapf(x[2].x, -PI, PI); s.neig = clampf(x[2].y, -1.5, 1.5); s.gleissen = 0.; s.ausbruch = 0.; s.ruck = 0.; s.heben = 0.; s.kipp = Quaternion.IDENTITY; s.kamera.position = Vector3.ZERO; s.kamera.basis = b; s.kamera.fov = x[2].z

# ------------------------------------------------------------------ Eingaben
func sieh(r: Vector2) -> void: schau_z = Vector2(clampf(schau_z.x + r.x, -1.1, 1.1), clampf(schau_z.y + r.y, -.7, .7)); schau_t = 0.; tipp_t = maxf(tipp_t, 2.5)
func _unhandled_input(e: InputEvent) -> void:
	if not an or vorschau or OS.has_feature("movie"): return
	if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_LEFT, KEY_RIGHT]:
		if not e.echo: springe(1 if e.physical_keycode == KEY_RIGHT else -1); tipp_t = maxf(tipp_t, 3.)
		get_viewport().set_input_as_handled(); return
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]: springe(1 if e.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1); get_viewport().set_input_as_handled(); return
	for n in ["vor", "zur", "li", "re", "hoch", "tief", "flug", "film"]: if e.is_action_pressed(n) and (not e is InputEventJoypadMotion or absf(e.axis_value) > .5): _frei(); return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _frei(); welt.menue.fange()
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and (Einst.maus_da() or e.button_mask & MOUSE_BUTTON_MASK_LEFT): sieh(e.relative * .0016 * Einst.w.maus * Vector2(1., -1. if Einst.w.umkehr else 1.))
func _frei() -> void: stopp(); welt.hud.melde(Texte.t("frei")); get_viewport().set_input_as_handled()

# ------------------------------------------------------------------ Balken, Karten, Kapitelstriche
func _anzeige(dt: float) -> void:
	if not visible: return
	balken = move_toward(balken, 1. if an else 0., dt * .9); if not an: papier = maxf(papier - dt * 1.4, 0.)
	karte_t += dt; titel_t += dt; tipp_t -= dt; var sc := get_viewport().get_visible_rect().size; var hoch := clampf((sc.y - sc.x / 2.39) * .5, 0., sc.y * .12) * smoothstep(0., 1., balken)
	oben.offset_bottom = hoch; unten.offset_top = -hoch; unten.offset_bottom = 0.; decke.color.a = smoothstep(0., 1., papier)
	var ma: float = 1.5 if welt.hud.mass > 1. else 1.; var y := -hoch - 186. * ma; var al := smoothstep(.3, 1.6, karte_t) * smoothstep(6.4, 5., karte_t); var rein := (1. - smoothstep(.2, 2.2, karte_t)) * 26.; var j := 0
	for l in [k_ort, k_titel, k_stil]: l.offset_left = 84. - rein * (j + 1); l.offset_top = y + [0., 29., 110.][j] * ma; l.modulate = Color(1, 1, 1, al * [.8, 1., .85][j] * smoothstep(j * .25, .9 + j * .25, karte_t)); j += 1
	k_fleck.offset_left = -420.; k_fleck.offset_right = 1100.; k_fleck.offset_top = y - 90.; k_fleck.offset_bottom = -hoch + 90.; k_fleck.modulate.a = al * 1.3
	var dunkel: float = welt.leer * (1. - welt.kosmos) if not welt.galerie.an else 0.; var c := Color.WHITE.lerp(Color(.2, .22, .28), dunkel); titel.label_settings.shadow_color.a = .5 * (1. - dunkel); motto.label_settings.shadow_color.a = .5 * (1. - dunkel); var ti := smoothstep(0., 1.6, titel_t) * smoothstep(titel_d, titel_d - 1.8, titel_t); titel.modulate = Color(c, ti); motto.modulate = Color(c, ti * .9 * smoothstep(.9, 2.4, titel_t))
	titel.offset_top = -sc.y * .70; motto.offset_top = -sc.y * .70 + 138.; tipp.text = Texte.t("rundtipp_f" if welt.finger.an else "rundtipp"); tipp.offset_top = -hoch * .5 - 34. if hoch > 60. else -92.; tipp.modulate = Color(1, 1, 1, clampf(tipp_t, 0., 1.) * .8 * (1. if an else 0.))
	strich.queue_redraw()
	lautheit = lerpf(lautheit, -5. if an and danach < 0 else -60., 1. - exp(-dt * (5. if an and danach < 0 else 2.2 if danach < 0 else 7.))); var stumm := not an and lautheit < -50.
	if musik: musik.volume_db = lautheit; if stumm: musik.stop()
	if seite: seite.laut(0. if AudioServer.is_bus_mute(0) else db_to_linear(lautheit + AudioServer.get_bus_volume_db(0))); if stumm: seite.aus()
	if not an and balken <= 0. and karte_t > 7. and titel_t > 8. and papier <= 0. and stumm: visible = false
func _zeichne() -> void:           # im unteren Balken: ein feiner Strich je Kapitel
	if not an or vorschau or OS.has_feature("movie"): return
	var s := strich.size; var k := kapitel(); var b := minf(s.x * .34, 620.); var x := (s.x - b) * .5; var y := s.y + unten.offset_top * .30; if unten.offset_top > -60.: y = s.y - 26.
	var al := .35 + .5 * clampf(tipp_t, 0., 1.); var e: float = buch[-1].ab + buch[-1].dauer * TK; var jetzt: float = buch[i].ab + t
	for j in k.size():
		var von: float = buch[k[j]].ab; var zu: float = buch[k[j + 1]].ab if j + 1 < k.size() else e; var x0 := x + b * von / e + 3.; var x1 := x + b * zu / e - 3.; strich.draw_line(Vector2(x0, y), Vector2(x1, y), Color(1, 1, 1, .22 * al), 2.); var f := clampf((jetzt - von) / (zu - von), 0., 1.); if f > 0.: strich.draw_line(Vector2(x0, y), Vector2(lerpf(x0, x1, f), y), Color(1, .93, .8, al), 2.)
