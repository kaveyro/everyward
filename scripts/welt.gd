extends Node3D
# EVERYWARD: eine Kachel von 2048 m, die sich endlos wiederholt und acht Wahrheiten traegt.
# 0-3 Nord, Ost, Sued, West; 4-7 Nordost, Suedost, Suedwest, Nordwest; 8 noch ungeboren.
# Wellen (x, z, Radius, Wahrheit) entscheiden, welche davon wo gilt. shaders/welt.gdshaderinc rechnet dasselbe.

const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
const L := 2048.0
const N := 2048
const K := 16                      # Kacheln je Seite
const KG := L / K
const R_PLANET := 300.0
const LEER := 8
const NAMEN := ["NORD", "OST", "SÜD", "WEST", "NORDOST", "SÜDOST", "SÜDWEST", "NORDWEST"]
const TITEL := ["Das Schweigen", "Das Erwachen", "Die Glut", "Die Tiefe", "Das Tauen", "Das Verglühen", "Der Abgrund", "Der Traum"]
const FARBE := [Color(.45, .85, 1.), Color(1., .55, .62), Color(1., .42, .12), Color(.25, .92, .86), Color(.55, 1., .85), Color(1., .7, .25), Color(1., .2, .28), Color(.64, .52, 1.), Color(.4, .42, .5)]
const RICHT := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(.70711, -.70711), Vector2(.70711, .70711), Vector2(-.70711, .70711), Vector2(-.70711, -.70711)]
# Licht je Wahrheit (letzte Zeile: ungeborene Welt, dann Kosmos)
const SONNE := [Vector3(.62, .26, -.74), Vector3(.86, .33, -.38), Vector3(-.35, .42, .84), Vector3(-.78, .56, -.28), Vector3(.66, .40, -.64), Vector3(.72, .17, .67), Vector3(-.25, .94, .22), Vector3(-.58, .52, -.63), Vector3(.3, .8, .3), Vector3(.55, .55, .6)]
const SFARBE := [Color(1., .86, .74), Color(1., .80, .58), Color(1., .50, .27), Color(.52, .72, 1.), Color(1., .84, .70), Color(1., .64, .36), Color(.52, .58, .95), Color(.64, .66, 1.), Color(1., .98, .95), Color(1., .95, .88)]
const SKRAFT := [1.7, 2.3, 1.7, 1.2, 1.45, 2.1, 1.0, 1.0, .5, 2.5]
const UMGEB := [.8, .8, 1.0, 1.15, .52, .72, 1.5, .85, .5, .9]
const NEBEL := [.0010, .0005, .0016, .0019, .0006, .0007, .0017, .0006, .0030, .0]
const DUNST := [.0018, .0007, .0030, .0042, .0009, .0014, .0030, .0010, .0, .0]
const LEUCHT := [.40, .32, .42, .55, .24, .30, .46, .40, .15, .45]
# Bauwerke der Mischwelten schauen in ihre Richtung
const DREH := [0., 0., 0., 0., -PI / 4, 0., -PI / 4, PI / 4]

var H: PackedFloat32Array          # Hoehen der Himmelsrichtungen
var H2: PackedFloat32Array         # Hoehen der Mischwelten
var plaetze: Array
var kollision: Array
var wellen: Array = []             # {p, r, t, w}
var grundw := LEER
var jetzt := LEER                  # zuletzt gerufene Wahrheit
var k_ist := 1.0 / 2600.0
var innen := false
var innen_wert := 0.0
var stimm := Vector4.ZERO
var stimm2 := Vector4.ZERO         # Mischwelten
var leer := 1.0
var kosmos := 0.0
var drift := Vector3.ZERO
var netze := {}
var mat := []                      # [wahrheit][klasse 0..2]
var kacheln: Array = []
var schweber: Array = []
var bauten: Array = []
var tiere := []
var tier_da := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var tier_mitte := Vector3.ZERO
var tier_fest := {}                # im Rundflug: Mitte der Bahnen je Welt
var tier_ab := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]      # und wie weit ihre Uhr vorgeht
var boden_lod: Array = []
var reihe := 0
var spieler: Node3D
var hud: CanvasLayer
var film: Node
var momente: Node3D                 # die grossen Momente der Bauwerke
var menue: CanvasLayer
var ziel := Vector2.INF              # Wegmarke im Kompass
var sonne: DirectionalLight3D
var herz: MeshInstance3D
var herzlicht: OmniLight3D
var env: Environment
var himmel: ShaderMaterial
var m_kranz: ShaderMaterial
var kranz: MeshInstance3D
var m_wasser: ShaderMaterial
var m_funken: ShaderMaterial
var m_flocken: ShaderMaterial
var toene := {}
var h_alt := Vector4.ZERO
var h_neu := Vector4.ZERO
var h_alt2 := Vector4.ZERO
var h_neu2 := Vector4.ZERO
var h_lauf := 1.0
var blitz := 0.0
var zeit := 0.0
var schatten := true
var m_ausgabe: ShaderMaterial
var malstil := -1                   # -1 aus, 0 je Richtung, 1-10 fest (shaders/malen.gdshaderinc)
var farbe_da := 0.0                # wie weit die Farbe schon aufgetragen ist
var m_malen: ShaderMaterial
var nachhall := 0.0                # nach dem Schritt in ein Gemaelde bleibt die Welt noch so lange gemalt
var galerie: CanvasLayer
var gast := -1                     # Stil des Gemaeldes, aus dem man gerade kommt
var stil_da := -1                  # der Stil, der gerade zu sehen ist
var biege_ort := Vector3.ZERO      # Mitte der Kruemmung, wie die Shader sie kennen
var leinwand: MeshInstance3D
var ausgabe: MeshInstance3D
var daten := "/daten/" if OS.has_feature("web") else "res://data/"      # im Browser legt web/quelle/start.js die Dateien dort ab
var stufe := 2                     # Grafik: 0 niedrig, 1 mittel, 2 hoch
var finger: CanvasLayer
var meldet := "melden" in OS.get_cmdline_user_args()      # Browsertest: Lage nach window.LAGE schreiben
var selbst := false                # Stufe selbst senken, wenn es ruckelt
var gras: MultiMeshInstance3D
var luft_mm := []
var weite := 1.0                   # Faktor fuer Sichtweiten und Detailabstaende
var einfach := RenderingServer.get_current_rendering_method() == "gl_compatibility"      # Browserfassung

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); Einst.lade(); if Einst.w.sprache != "": Texte.sprache = Einst.w.sprache
	if OS.has_feature("web"): stufe = 0 if "finger" in a else 1
	if Einst.w.stufe >= 0: stufe = clampi(Einst.w.stufe, 0, 2)
	selbst = OS.has_feature("web") and Einst.w.stufe < 0      # selbst gewaehlt heisst gewollt
	for x in a:
		if x.begins_with("lang="): Texte.sprache = "de" if x == "lang=de" else "en"
		elif x.begins_with("daten="): daten = x.substr(6)       # zum Pruefen: Browserdaten am PC laden
		elif x.begins_with("stufe="): stufe = clampi(int(x.substr(6)), 0, 2)
	selbst = selbst and (stufe > 0 or Einst.w.malen >= 0)
	H = FileAccess.get_file_as_bytes(daten + "hoehe.bin").to_float32_array()
	H2 = FileAccess.get_file_as_bytes(daten + "hoehe2.bin").to_float32_array()
	plaetze = JSON.parse_string(FileAccess.get_file_as_string("res://data/plaetze.json"))
	kollision = JSON.parse_string(FileAccess.get_file_as_string("res://data/kollision.json")) + JSON.parse_string(FileAccess.get_file_as_string("res://data/kollision2.json"))
	var RS := RenderingServer
	var hi := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, H.to_byte_array()); var hi2 := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, H2.to_byte_array())
	if "halb" in a: hi.convert(Image.FORMAT_RGBAH); hi2.convert(Image.FORMAT_RGBAH)      # Browser ohne lineare Filterung von 32-Bit-Texturen
	var th := ImageTexture.create_from_image(hi); var th2 := ImageTexture.create_from_image(hi2)
	var mi := Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(daten + "maske.bin")); var mi2 := Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(daten + "maske2.bin"))
	var ra: Image = load("res://data/rauschen.png").get_image(); ra.generate_mipmaps()
	var bo: Array[Image] = []
	for i in 6:
		var b := Image.new(); var we := daten + "boden%d.webp" % i
		if FileAccess.file_exists(we): b.load_webp_from_buffer(FileAccess.get_file_as_bytes(we))
		else: b = load("res://data/boden%d.png" % i).get_image()
		b.convert(Image.FORMAT_RGBA8); b.generate_mipmaps(); bo.append(b)
	var ta := Texture2DArray.new(); ta.create_from_images(bo)
	set_meta("halten", [th, ta])
	var tm := ImageTexture.create_from_image(mi); var tr := ImageTexture.create_from_image(ra); var tm2 := ImageTexture.create_from_image(mi2); set_meta("halten2", [tm, tr, tm2, th2])
	RS.global_shader_parameter_set("hoehe2_tex", th2); RS.global_shader_parameter_set("maske2_tex", tm2)
	RS.global_shader_parameter_set("hoehe_tex", th); RS.global_shader_parameter_set("maske_tex", tm)
	RS.global_shader_parameter_set("rausch_tex", tr); RS.global_shader_parameter_set("boden_tex", ta)
	_licht(); _netze(); _boden(); _pflanzen(); _luft(); _bauten(); _tiere(); _klang()
	spieler = preload("res://scripts/spieler.gd").new(); spieler.welt = self; add_child(spieler)
	hud = preload("res://scripts/anzeige.gd").new(); hud.welt = self; add_child(hud)
	film = preload("res://scripts/film.gd").new(); film.welt = self; add_child(film)
	menue = preload("res://scripts/menue.gd").new(); menue.welt = self; add_child(menue)
	finger = preload("res://scripts/finger.gd").new(); finger.welt = self; add_child(finger)
	galerie = preload("res://scripts/galerie.gd").new(); galerie.welt = self; add_child(galerie); malstil = clampi(Einst.w.malen, -1, 10)
	momente = preload("res://scripts/momente.gd").new(); momente.welt = self; add_child(momente)
	setze_stufe(stufe)
	for x in a:
		if x.begins_with("stil="): malstil = clampi(int(x.substr(5)), -1, 10)
		if x == "galerie": galerie.oeffne.call_deferred()
		if x.begins_with("karte="): zeige_karte(x.substr(6))
		if x == "gang": galerie.probe.call_deferred()
		if x.begins_with("tempo="): Engine.time_scale = float(x.substr(6))      # fuer web/shader.mjs
		if x == "film": film.start()
		elif x.begins_with("ab="): film.ab(int(x.substr(3)))
		elif x.begins_with("bis="): film.bis = int(x.substr(4))
	_global()

# ------------------------------------------------------------------ Regeln der Welt
static func zappel(p: Vector2) -> float:
	return 9. * sin(p.x * .031 + 1.7 * sin(p.y * .017)) + 7. * sin(p.y * .043 + p.x * .011)

func wahrheit(p: Vector2) -> Array:       # [Gewichte 0-3, Hebung, Gewichte 4-7]
	var w := _eins(grundw); var v := _eins(grundw - 4); var heb := 0.0; var z := zappel(p)
	for q in wellen:
		var e := p.distance_to(q.p); var d: float = q.r - e - z * minf(e / 60., 1.)
		if d <= 0.: continue
		var t := clampf(d / (34. + .1 * e), 0., 1.)
		var g := smoothstep(0., 1., t); w = w.lerp(_eins(q.w), g); v = v.lerp(_eins(q.w - 4), g); heb = heb * (1. - t) + 4. * t * (1. - t) * 6. * minf(e / 50., 1.)
	return [w, heb, v]

func gilt(p: Vector2, i: int) -> float:   # wie sehr eine Wahrheit hier schon gilt
	var w := wahrheit(p); return w[0][i] if i < 4 else w[2][i - 4]

func _eins(i: int) -> Vector4:
	return Vector4(float(i == 0), float(i == 1), float(i == 2), float(i == 3))

func h4(x: float, y: float, zwei := false) -> Vector4:
	var fx := floorf(x); var fy := floorf(y); var u := x - fx; var v := y - fy
	var x0 := posmod(int(fx), N); var y0 := posmod(int(fy), N); var x1 := (x0 + 1) % N; var y1 := (y0 + 1) % N
	var a := (y0 * N + x0) * 4; var b := (y0 * N + x1) * 4; var c := (y1 * N + x0) * 4; var d := (y1 * N + x1) * 4
	if zwei: return Vector4(H2[a], H2[a+1], H2[a+2], H2[a+3]).lerp(Vector4(H2[b], H2[b+1], H2[b+2], H2[b+3]), u).lerp(Vector4(H2[c], H2[c+1], H2[c+2], H2[c+3]).lerp(Vector4(H2[d], H2[d+1], H2[d+2], H2[d+3]), u), v)
	var A := Vector4(H[a], H[a+1], H[a+2], H[a+3]); var B := Vector4(H[b], H[b+1], H[b+2], H[b+3])
	return A.lerp(B, u).lerp(Vector4(H[c], H[c+1], H[c+2], H[c+3]).lerp(Vector4(H[d], H[d+1], H[d+2], H[d+3]), u), v)

func hoehe(p: Vector2) -> float:
	var w := wahrheit(p); var g: Vector4 = w[0]; var g2: Vector4 = w[2]; var h := h4(p.x, p.y); var s := g2.dot(Vector4.ONE)
	return h.dot(g) + (h4(p.x, p.y, true).dot(g2) if s > 0. else 0.) + (1. - g.dot(Vector4.ONE) - s) * (h.dot(Vector4.ONE * .25) * .32 + 3.) + w[1]

func rufe(w: int, p: Vector2) -> void:
	if w == jetzt: return
	if wellen.size() >= 6: grundw = wellen[0].w; wellen.pop_front()
	wellen.append({"p": p, "r": 0.5, "t": 0., "w": w}); jetzt = w
	h_alt = h_alt.lerp(h_neu, smoothstep(.1, .95, h_lauf)); h_neu = _eins(w); h_alt2 = h_alt2.lerp(h_neu2, smoothstep(.1, .95, h_lauf)); h_neu2 = _eins(w - 4); h_lauf = 0.
	himmel.set_shader_parameter("wohin", Vector3(RICHT[w].x, .12, RICHT[w].y).normalized())
	toene.welle.pitch_scale = [1.12, 1.0, .75, .84, 1.2, .92, .66, 1.05][w]; toene.welle.play(); spieler.stoss(); hud.neue_wahrheit(w); blitz = 1.

func setze_malstil(n: int) -> void:
	malstil = posmod(n + 1, 12) - 1; Einst.w.malen = malstil; if malstil >= 0: Einst.w.malwahl = malstil
	nachhall = 0.; stil_da = malstil; Einst.sichere()
func schalte_malen() -> void: setze_malstil(-1 if malstil >= 0 else clampi(int(Einst.w.malwahl), 0, 10))      # B: aus und wieder an, der gewaehlte Stil bleibt
func malt_schon() -> bool:                         # im Browser uebersetzt die Seite die Malprogramme erst nach dem Start, so lange bleibt es bei der ungemalten Welt
	if not farben_da: farben_da = not OS.has_feature("web") or reihe % 20 == 0 and JavaScriptBridge.eval("window.FARBEN === false ? 0 : 1") == 1
	return farben_da
var farben_da := false
func malstil_name() -> String: return Texte.t("aus") if malstil < 0 else Texte.t("stile")[malstil]

func setze_stufe(n: int) -> void:
	stufe = n; var an: float = [.3, .6, 1.][n]; weite = [.5, .72, 1.][n]
	gras.multimesh.visible_instance_count = int(gras.multimesh.instance_count * an)
	for x in luft_mm: x.multimesh.visible_instance_count = int(x.multimesh.instance_count * sqrt(an))
	momente.stufe(an)
	RenderingServer.directional_shadow_atlas_set_size([1536, 2048, 4096][n], true); sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if n == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	var v := get_viewport(); v.scaling_3d_scale = [.6, .8, 1.][n]; v.msaa_3d = Viewport.MSAA_DISABLED if n == 0 else Viewport.MSAA_2X
	for k in kacheln: k.lod = -1
	if m_malen: m_malen.set_shader_parameter("lagen", 1 if einfach and n == 0 else 2)

var _traeg := 0.0
func _pruefe_tempo(dt: float) -> void:      # vier Sekunden unter 32 Bildern: eine Stufe tiefer
	if not selbst or zeit < 6.: return
	_traeg = clampf(_traeg + (dt if dt > 1. / 32. else -dt), 0., 9.)
	if _traeg <= 4.: return
	_traeg = 0.; if stufe > 0: setze_stufe(stufe - 1); selbst = stufe > 0 or malstil >= 0; hud.melde(Texte.t("gesenkt"), 4.)
	else: malstil = -1; selbst = false; hud.melde(Texte.t("ungemalt"), 4.)      # nur fuer diesen Besuch

func gesehen_alle() -> void: hud.ansage_t = 99.; hud.tipp_t = 0.

# ------------------------------------------------------------------ Entdecken und Reisen
func naechstes(w: int, ab := 0.) -> Vector2:      # Mitte des naechsten Bauwerks einer Welt
	var p := Vector2(spieler.position.x, spieler.position.z); var best := Vector2.INF
	for b in bauten:
		if b.n[w] == null: continue
		var c: Vector2 = b.p + Vector2(roundf((p.x - b.p.x) / L), roundf((p.y - b.p.y) / L)) * L; var d := c.distance_to(p); if d >= ab and d < best.distance_to(p): best = c
	return best

func _drache() -> Vector3:                         # Kopf des Drachen, wie pfad() in shaders/tier.gdshader
	var u: float = (zeit + tier_ab[2]) * .13; return tier_fest.get(2, tier_mitte) + Vector3(cos(u) * (165. + 40. * sin(u * 3.)), 92. + 30. * sin(u * 2. + .7) + 9. * sin(u * 7.), sin(u) * (165. + 40. * sin(u * 3.)) + 20. * sin(u * 5.))

func _entdecken() -> void:
	if reihe % 12 != 0: return
	var w := jetzt; ziel = Vector2.INF; if w == LEER: return
	var p: Vector3 = spieler.position; var frei: bool = not film.an
	if frei and innen_wert > .95 and innen: _fund("innen")
	elif frei and kosmos > .9 and not innen: _fund("oben")
	if kosmos > .4: return
	if frei and (stimm[w] if w < 4 else stimm2[w - 4]) > .6: _fund("w%d" % w)
	var c := naechstes(w); var d := c.distance_to(Vector2(p.x, p.z)); if frei and d < 75. and p.y - hoehe(c) < 90. and gilt(c, w) > .9: _fund("b%d" % w)
	if not Einst.funde.has("b%d" % w) and d < 900.: ziel = c
	if frei and tier_da[w] > .8:
		for n in tiere[w].n:                       # nah genug und im Blick
			var d2: Vector3 = (n.position if w != 2 else _drache()) - p; if d2.length() < [85., 105., 105., 120., 85., 95., 95., 85.][w] and d2.normalized().dot(-spieler.kamera.global_basis.z) > .8: _fund("t%d" % w); break

func _fund(k: String) -> void:
	if Einst.funde.has(k): return
	Einst.funde[k] = true; Einst.sichere(); var n: int = Einst.funde.size(); var i := int(k.substr(1)); if k[0] == "w": return
	toene.fund.play(); hud.melde((Texte.t("gefunden") % (Texte.t("planet") if k == "oben" else Texte.t("herz") if k == "innen" else Texte.t("bau")[i] if k[0] == "b" else Texte.t("tier")[i])) + "     %d / %d" % [n, Einst.ALLE], 5.)
	if n == Einst.ALLE: hud.ansage(Texte.t("name"), Texte.t("fertig"), Color(1, 1, 1), "", 9.)

func versetze(z: int) -> void:                     # 0-7 zum Bauwerk dieser Welt, 8 hinauf, 9 hinein. Die Welt entfaltet sich dann vom Ankunftsort aus.
	if galerie.durch.tor != null: galerie.durch.tor_weg()
	momente.halt(); momente.war.clear(); var s := spieler; film.stopp(); innen = false; s.tempo = Vector3.ZERO; s.ladung = Vector2.ZERO; s.wahl = -1; s.wahl_t = 0.; s.tauch = 0.; s.ausbruch = 0.; s.gleissen = 0.; s.roll = 0.
	if z >= 8:
		if jetzt == LEER: rufe(1, Vector2(s.position.x, s.position.z))
		innen = z == 9; s.fliegt = true; s.am_boden = false; s.position.y = 640. if z == 8 else 70.; s.neig = -1.42 if z == 8 else .35; k_ist = krumm_ziel(); return
	var c := naechstes(z, 150.); var r: Vector2 = RICHT[z]; var p := c; var best := 1e9; var hc := h4(c.x, c.y, z >= 4)[z % 4]
	for d in [128., 120., 136., 112., 144., 104., 152.]:                # eben ankommen, mit freiem Blick auf das Bauwerk
		var q: Vector2 = c - r * d; var m := absf(maxf(h4(q.x, q.y, z >= 4)[z % 4], 0.) - maxf(hc, 0.)) * .5 + absf(d - 128.) * .1
		for f in [0., 12., 26.]:
			var v: Vector2 = q + r * f; var k = kacheln[posmod(int(floorf(v.y / KG)), K) * K + posmod(int(floorf(v.x / KG)), K)]; var o := Vector2(wrapf(v.x, 0., KG), wrapf(v.y, 0., KG)); m += maxf(h4(v.x, v.y, z >= 4)[z % 4] - h4(q.x, q.y, z >= 4)[z % 4] - 2., 0.) * 2.
			for x in k.stamm[z]: if o.distance_to(Vector2(x.x, x.y)) < x.z + 6.: m += 8.
		if m < best: best = m; p = q
	s.fliegt = false; s.am_boden = true; s.gier = -atan2(r.x, -r.y); s.neig = .06; s.position = Vector3(p.x, 0, p.y); k_ist = krumm_ziel(); rufe(z, p); s.position.y = maxf(hoehe(p), 0.) + s.AUGE

func stell_dich(a: Dictionary) -> void:             # genau die Ansicht eines Gemaeldes (data/galerie/ansichten.json) oder eines eigenen Fotos
	momente.halt(); var s := spieler; s.tempo = Vector3.ZERO; s.ladung = Vector2.ZERO; s.wahl = -1; s.wahl_t = 0.; s.tauch = 0.; s.ausbruch = 0.; s.gleissen = 0.; s.roll = 0.; if not film.an: tier_ab.fill(0.)
	var i := int(a.w); wellen = []; grundw = i; jetzt = i; innen = a.get("innen", false); stimm = _eins(i); stimm2 = _eins(i - 4); leer = 1. - stimm.dot(Vector4.ONE) - stimm2.dot(Vector4.ONE); h_alt = stimm; h_neu = stimm; h_alt2 = stimm2; h_neu2 = stimm2; h_lauf = 1.
	s.position = Vector3(a.p[0], a.p[1], a.p[2]); s.gier = a.gier; s.neig = a.neig; zeit = a.zeit; tier_mitte = Vector3(a.m[0], a.m[1], a.m[2]) if a.has("m") else Vector3(a.p[0], clampf(a.p[1] - 25., 0., 110.), a.p[2])
	s.fliegt = innen or s.position.y > hoehe(Vector2(s.position.x, s.position.z)) + 3.5; s.am_boden = not s.fliegt; k_ist = krumm_ziel(); innen_wert = clampf(-k_ist * R_PLANET, 0., 1.); kosmos = innen_wert * .85 if innen else smoothstep(170., 520., s.position.y)
	for k in 8: tier_da[k] = 1. if k == i else 0.

# Ansichtskarte: eine Ansicht als Zahlenreihe in der Adresse (#v=...), im Browser und mit  -- karte=...  am PC
func karte() -> String:
	var k: Camera3D = spieler.kamera; var p := k.global_position; var r := k.global_rotation; var z := [p.x, p.y, p.z, r.y, r.x, k.fov, fposmod(zeit, 36000.), tier_mitte.x, tier_mitte.y, tier_mitte.z]; var g := [.1, .1, .1, .001, .001, .1, .1, 1., 1., 1.]
	return "%d,%d,%d," % [jetzt, malstil, int(innen)] + ",".join(range(10).map(func(i): return str(snappedf(z[i], g[i]))))
func zeige_karte(t: String) -> bool:                # was in der Adresse steht, kann jeder geschrieben haben: nur Zahlen, nur in Grenzen
	var v := t.split_floats(","); if v.size() != 13: return false
	for x in v: if not is_finite(x) or absf(x) > 1e6: return false
	var w := clampi(int(v[0]), 0, LEER); malstil = clampi(int(v[1]), -1, 10); var p := Vector3(v[3], 0, v[5]); p.y = clampf(v[4], maxf(h4(p.x, p.z, w >= 4)[w % 4], 0.) + .3 if w < LEER else 1.7, 900.)
	stell_dich({"w": w, "p": [p.x, p.y, p.z], "gier": v[6], "neig": clampf(v[7], -1.5, 1.5), "innen": v[2] > .5 and w < LEER, "zeit": clampf(v[9], 0., 36000.), "m": [v[10], clampf(v[11], -100., 400.), v[12]]})
	spieler.sicht_halt = clampf(v[8], 12., 110.); spieler.kamera.fov = spieler.sicht_halt; if w < LEER: hud.gesehen[w] = true; hud.ansage(Texte.t("namen")[w], Texte.t("titel")[w], hud.farbe(w), Texte.t("karte_da"), 6.)
	return true

const LAGE := ["grundw", "jetzt", "innen", "stimm", "stimm2", "leer", "h_alt", "h_neu", "h_alt2", "h_neu2", "h_lauf", "kosmos", "innen_wert", "k_ist", "zeit", "tier_mitte", "drift", "farbe_da", "stil_da", "gast", "nachhall"]
const LAGE_S := ["position", "gier", "neig", "tempo", "fliegt", "am_boden", "ladung", "wahl", "wahl_t", "tauch", "ausbruch", "gleissen", "roll"]
func lage() -> Dictionary:                         # alles, was man braucht, um hierher zurueckzukommen
	var d := {"wellen": wellen.duplicate(true), "tier_da": tier_da.duplicate(), "fov": spieler.kamera.fov, "kam": spieler.kamera.transform, "tier_ab": tier_ab.duplicate()}
	for n in LAGE: d[n] = get(n)
	for n in LAGE_S: d["s_" + n] = spieler.get(n)
	return d
func stelle_lage(d: Dictionary) -> void:
	wellen = d.wellen.duplicate(true); for i in 8: tier_da[i] = d.tier_da[i]
	tier_ab = d.tier_ab.duplicate(); for n in LAGE: set(n, d[n])
	for n in LAGE_S: spieler.set(n, d["s_" + n])
	spieler.kamera.fov = d.fov; spieler.kamera.transform = d.kam

func biege(t: Transform3D) -> Transform3D:         # wie biege() und drehe() in shaders/welt.gdshaderinc, fuer etwas Starres
	var v := t.origin; var d := Vector2(v.x - biege_ort.x, v.z - biege_ort.z); var l := d.length(); if l < .001 or absf(k_ist) < 1e-7: return t
	var r := d / l; var a := clampf(l * k_ist, -PI, PI); var h := v.y * sin(a) + sin(a) / k_ist; var s := sin(a * .5)
	return Transform3D(Basis(Vector3(r.y, 0, -r.x), a) * t.basis, Vector3(biege_ort.x + r.x * h, v.y * cos(a) - 2. * s * s / k_ist, biege_ort.z + r.y * h))

func beginne_neu() -> void:                        # leeres Papier, die Entdeckungen bleiben
	if galerie.durch.tor != null: galerie.durch.tor_weg()
	film.stopp(); leere(); hud.gesehen = {}
	hud.ansage(Texte.t("name"), Texte.t("motto"), Color(.24, .26, .32), Texte.t("los"), 8.)
func leere() -> void:
	momente.halt(); momente.war.clear()
	wellen = []; grundw = LEER; jetzt = LEER; innen = false; stimm = Vector4.ZERO; stimm2 = Vector4.ZERO; h_alt = Vector4.ZERO; h_neu = Vector4.ZERO; h_alt2 = Vector4.ZERO; h_neu2 = Vector4.ZERO; h_lauf = 1.; kosmos = 0.; for i in 8: tier_da[i] = 0.
	var s := spieler; s.position = Vector3(-20, hoehe(Vector2(-20, 0)) + s.AUGE, 0); s.tempo = Vector3.ZERO; s.ladung = Vector2.ZERO; s.wahl = -1; s.wahl_t = 0.; s.gier = -PI / 2.; s.neig = .03; s.fliegt = false; s.am_boden = true; s.ausbruch = 0.; s.gleissen = 0.; k_ist = krumm_ziel(); leer = 1.; m_funken.set_shader_parameter("front", Vector4(0, 0, -1e6, LEER))      # Blick nach Osten: Wiese, Wasser, Wal und geradeaus die Pagode

func krumm_ziel() -> float:
	if innen: return -1. / R_PLANET
	var y: float = spieler.position.y; return lerpf(1. / 2600., 1. / R_PLANET, smoothstep(90., 540., y))

# ------------------------------------------------------------------ Bild fuer Bild
func _process(dt: float) -> void:
	zeit += dt; _pruefe_tempo(dt)
	for q in wellen: q.t += dt; q.r = .5 + 30. * q.t + 11. * q.t * q.t if q.t < 14. else 1e6
	while wellen.size() > 0 and wellen[0].t >= 14.: grundw = wellen[0].w; wellen.pop_front()
	var z := krumm_ziel(); var d := z - k_ist
	k_ist = lerpf(k_ist, z, 1. - exp(-dt * (1.15 if absf(d) > .0008 else 2.2))); innen_wert = clampf(-k_ist * R_PLANET, 0., 1.)
	var y: float = spieler.position.y; var kz := 0. if innen else smoothstep(170., 520., y); kosmos = lerpf(kosmos, maxf(kz, innen_wert * .85), 1. - exp(-dt * 2.))
	stimm = stimm.lerp(_eins(jetzt), 1. - exp(-dt * .9)); stimm2 = stimm2.lerp(_eins(jetzt - 4), 1. - exp(-dt * .9)); leer = 1. - stimm.dot(Vector4.ONE) - stimm2.dot(Vector4.ONE); blitz = maxf(blitz - dt * .8, 0.)
	h_lauf = minf(h_lauf + dt / 5.5, 1.); momente.pflege(dt); lebe(dt); _mischen(dt); _entdecken()

func lebe(dt: float) -> void:                       # alles, was sich bewegt, auch hinter einem Gemaelde
	drift += (Vector3(1.6, -1.7, .7) * stimm.x + Vector3(1.9, -.9, 1.1) * stimm.y + Vector3(.7, 2.1, .3) * stimm.z + Vector3(.15, .16, .1) * stimm.w
		+ Vector3(.9, -.75, .5) * stimm2.x + Vector3(2.3, -.8, 1.3) * stimm2.y + Vector3(.12, -.4, .1) * stimm2.z + Vector3(.08, .25, .06) * stimm2.w) * dt
	if galerie.an: zeit += dt
	_global(); _stimmung(dt); _malen(dt); _kacheln_pflegen(); _tiere_pflegen(dt)

func _global() -> void:
	var RS := RenderingServer
	for i in 6:
		var v := Vector4(0, 0, -1e6, LEER)
		if i < wellen.size(): var q = wellen[i]; v = Vector4(q.p.x, q.p.y, q.r, q.w)
		RS.global_shader_parameter_set("w%d" % i, v)
	RS.global_shader_parameter_set("w_basis", float(grundw)); RS.global_shader_parameter_set("spieler", spieler.position); biege_ort = spieler.position
	RS.global_shader_parameter_set("kruemm", k_ist); RS.global_shader_parameter_set("stimm", stimm); RS.global_shader_parameter_set("stimm2", stimm2)
	RS.global_shader_parameter_set("kosmos", kosmos); RS.global_shader_parameter_set("innen", innen_wert)
	m_flocken.set_shader_parameter("drift", drift)
	if wellen.size() > 0: var q = wellen[-1]; m_funken.set_shader_parameter("front", Vector4(q.p.x, q.p.y, q.r, q.w))

func lin(c: Color) -> Color: return c.srgb_to_linear() if einfach else c      # fuer Farben, die im Browser unser Bilddurchgang statt Godot verrechnet

func _stimmung(_dt: float) -> void:
	var g := [stimm.x, stimm.y, stimm.z, stimm.w, stimm2.x, stimm2.y, stimm2.z, stimm2.w, leer]
	var s := Vector3.ZERO; var f := Color(0, 0, 0); var kr := 0.; var um := 0.; var ne := 0.; var du := 0.; var le := 0.
	for i in 9: s += SONNE[i] * g[i]; f += SFARBE[i] * g[i]; kr += SKRAFT[i] * g[i]; um += UMGEB[i] * g[i]; ne += NEBEL[i] * g[i]; du += DUNST[i] * g[i]; le += LEUCHT[i] * g[i]
	var kk := kosmos * (1. - innen_wert); s = s.normalized().slerp(SONNE[9].normalized(), kk * .75).normalized()
	f = f.lerp(SFARBE[9], kk * .6); kr = lerpf(kr, SKRAFT[9] * (1. - .5 * stimm.x), kk)
	sonne.basis = Basis.looking_at(-s, Vector3.UP); sonne.light_color = f; sonne.light_energy = kr * (1. - innen_wert); himmel.set_shader_parameter("sonne", s)
	himmel.set_shader_parameter("alt_", h_alt); himmel.set_shader_parameter("neu_", h_neu); himmel.set_shader_parameter("lauf", h_lauf); himmel.set_shader_parameter("alt2_", h_alt2); himmel.set_shader_parameter("neu2_", h_neu2)
	sonne.directional_shadow_max_distance = lerpf(300., 1100., smoothstep(60., 500., spieler.position.y)); sonne.visible = innen_wert < .98
	herzlicht.light_energy = innen_wert * 7.; herz.visible = innen_wert > .02
	var oben := Vector3(spieler.position.x, R_PLANET, spieler.position.z); herz.position = oben; herzlicht.position = oben
	kranz.visible = kosmos > .45 and not innen; var rp := 1. / maxf(k_ist, 1e-5); kranz.position = Vector3(oben.x, -rp, oben.z); kranz.scale = Vector3.ONE * rp / R_PLANET
	m_kranz.set_shader_parameter("sonne", s); m_kranz.set_shader_parameter("mitte", kranz.position); m_kranz.set_shader_parameter("ra", 380. * rp / R_PLANET); m_kranz.set_shader_parameter("ri", rp + 6.)
	var tint := Color(1., .86, .68).lerp(FARBE[jetzt], .18); herzlicht.light_color = tint; momente.licht()
	env.ambient_light_energy = lerpf(um, 1.0 - .35 * stimm.x, maxf(kk, innen_wert)); env.ambient_light_sky_contribution = 1. - maxf(kk * .7, innen_wert * .8)
	env.ambient_light_color = Color(.42, .47, .66).lerp(FARBE[jetzt] * .6, innen_wert * .6)
	env.fog_density = ne * (1. - maxf(kosmos, innen_wert * .8)); env.volumetric_fog_density = du * (1. - maxf(kosmos, innen_wert))
	env.fog_light_color = lin(f.lerp(Color(.55, .07, .05), stimm2.z)); env.fog_light_energy = .3; env.fog_aerial_perspective = .85 - .75 * stimm2.z; env.volumetric_fog_ambient_inject = .25 * (1. - stimm2.z); env.volumetric_fog_emission = Color(.30, .035, .03) * stimm2.z * .35
	if einfach:
		for m: ShaderMaterial in ([m_ausgabe, m_malen] if m_malen else [m_ausgabe]):
			for n in ["alt_", "neu_", "alt2_", "neu2_", "lauf", "wohin", "sonne"]: m.set_shader_parameter(n, himmel.get_shader_parameter(n))
			m.set_shader_parameter("fern", env.fog_density); m.set_shader_parameter("luft", env.fog_aerial_perspective); m.set_shader_parameter("fernlicht", Vector3(env.fog_light_color.r, env.fog_light_color.g, env.fog_light_color.b) * env.fog_light_energy)
			m.set_shader_parameter("dichte", env.volumetric_fog_density); m.set_shader_parameter("licht", Vector3(lin(f).r, lin(f).g, lin(f).b) * kr * .11)
			m.set_shader_parameter("grund", Vector3(env.volumetric_fog_emission.r, env.volumetric_fog_emission.g, env.volumetric_fog_emission.b) * .3)
	env.glow_intensity = (le + blitz * .15) * (4. if einfach else 1.); env.tonemap_exposure = 1. + blitz * blitz * .12 + spieler.gleissen * 6.

func _malen(dt: float) -> void:      # legt die gemalte Fassung ueber das Bild
	nachhall = maxf(nachhall - dt, 0.); var will := gast if nachhall > 0. else malstil if malt_schon() else -1; if farbe_da <= 0. and will >= 0: stil_da = will
	if will >= 0 and nachhall > 0.: stil_da = will
	farbe_da = move_toward(farbe_da, 1. if will >= 0 and stil_da == will else 0., dt * (1.6 if malstil >= 0 else .45 if will < 0 and gast >= 0 else 1.6)); if farbe_da <= 0. and nachhall <= 0.: gast = -1
	var an := farbe_da > 0.
	if an and leinwand == null:
		m_malen = ShaderMaterial.new(); m_malen.shader = load("res://shaders/malen_web.gdshader" if einfach else "res://shaders/malen.gdshader"); m_malen.render_priority = -127; m_malen.set_shader_parameter("lagen", 1 if einfach and stufe == 0 else 2); var q := QuadMesh.new(); q.size = Vector2(2, 2); q.material = m_malen
		if einfach: q.subdivide_width = 47; q.subdivide_depth = 26
		leinwand = MeshInstance3D.new(); leinwand.mesh = q; leinwand.custom_aabb = WEIT; leinwand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(leinwand)
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if an else Environment.TONE_MAPPER_ACES; env.adjustment_enabled = not an
	if leinwand == null: return
	leinwand.visible = an; if einfach: ausgabe.visible = not an
	if not an: return
	m_malen.set_shader_parameter("stil", maxi(stil_da, 0))
	m_malen.set_shader_parameter("staerke", smoothstep(0., 1., farbe_da)); m_malen.set_shader_parameter("sonne", himmel.get_shader_parameter("sonne")); m_malen.set_shader_parameter("hw", stimm); m_malen.set_shader_parameter("hv", stimm2)

func _mischen(dt: float, laut := 1.) -> void:
	laut *= film.leiser()
	var a := 1. - maxf(kosmos * .75, innen_wert * .7); var v := {"nord": stimm.x * a, "ost": stimm.y * a, "sued": stimm.z * a, "west": stimm.w * a, "nordost": stimm2.x * a, "suedost": stimm2.y * a, "suedwest": stimm2.z * a, "nordwest": stimm2.w * a, "leer": leer * a, "kosmos": kosmos * (1. - innen_wert), "innen": innen_wert, "wind": clampf(spieler.tempo.length() / 70., .03, 1.) * .8}
	for n in v: toene[n].volume_db = lerpf(toene[n].volume_db, linear_to_db(maxf(sqrt(v[n]) * .8 * laut, .0008)), 1. - exp(-dt * 3.))
	toene.wind.pitch_scale = .8 + clampf(spieler.tempo.length() / 90., 0., .9)

# ------------------------------------------------------------------ Aufbau
func _licht() -> void:
	sonne = DirectionalLight3D.new(); sonne.shadow_enabled = true; sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sonne.directional_shadow_split_1 = .05; sonne.directional_shadow_split_2 = .15; sonne.directional_shadow_split_3 = .4
	sonne.directional_shadow_blend_splits = true; sonne.shadow_normal_bias = 1.6; sonne.shadow_bias = .06; sonne.light_angular_distance = .6; sonne.light_volumetric_fog_energy = .8; sonne.directional_shadow_fade_start = .85; add_child(sonne)
	himmel = ShaderMaterial.new(); himmel.shader = load("res://shaders/himmel.gdshader")
	var sky := Sky.new(); sky.sky_material = himmel; sky.process_mode = Sky.PROCESS_MODE_REALTIME; sky.radiance_size = Sky.RADIANCE_SIZE_256
	env = Environment.new(); env.background_mode = Environment.BG_SKY; env.sky = sky; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 7.
	env.ssao_enabled = true; env.ssao_radius = 2.2; env.ssao_intensity = 2.2; env.ssao_power = 1.4
	env.ssr_enabled = true; env.ssr_max_steps = 64; env.ssr_fade_in = .1; env.ssr_fade_out = 2.
	env.glow_enabled = true; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_ADDITIVE; env.glow_bloom = .0; env.glow_hdr_threshold = 1.35; env.glow_strength = 1.05
	for i in 7: env.set_glow_level(i, [0., .5, .7, .8, .7, .5, .3][i])
	env.fog_enabled = true; env.fog_aerial_perspective = .85; env.fog_sky_affect = 0.; env.fog_sun_scatter = .04
	env.volumetric_fog_enabled = true; env.volumetric_fog_length = 220.; env.volumetric_fog_detail_spread = 2.2; env.volumetric_fog_ambient_inject = .25; env.volumetric_fog_sky_affect = 0.; env.volumetric_fog_anisotropy = .55
	env.adjustment_enabled = true; env.adjustment_saturation = 1.12; env.adjustment_contrast = 1.08
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	if einfach:
		himmel.set_shader_parameter("kodiert", true); env.glow_hdr_threshold = 1.05; env.ssao_enabled = false; env.ssr_enabled = false; env.fog_enabled = false; env.volumetric_fog_enabled = false
		m_ausgabe = ShaderMaterial.new(); m_ausgabe.shader = load("res://shaders/ausgabe.gdshader"); m_ausgabe.render_priority = -128; var qa := QuadMesh.new(); qa.size = Vector2(2, 2); qa.subdivide_width = 47; qa.subdivide_depth = 26; qa.material = m_ausgabe
		var ma := MeshInstance3D.new(); ma.mesh = qa; ma.custom_aabb = WEIT; ma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ma); ausgabe = ma
	var sp := SphereMesh.new(); sp.radius = 26.; sp.height = 52.; sp.radial_segments = 96; sp.rings = 48; var hm := ShaderMaterial.new(); hm.shader = load("res://shaders/herz.gdshader"); sp.material = hm
	herz = MeshInstance3D.new(); herz.mesh = sp; herz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(herz)
	var sk := SphereMesh.new(); sk.radius = 380.; sk.height = 760.; sk.radial_segments = 96; sk.rings = 48; m_kranz = ShaderMaterial.new(); m_kranz.shader = load("res://shaders/luftkranz.gdshader"); sk.material = m_kranz
	kranz = MeshInstance3D.new(); kranz.mesh = sk; kranz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(kranz)
	herzlicht = OmniLight3D.new(); herzlicht.omni_range = 620.; herzlicht.omni_attenuation = .35; herzlicht.shadow_enabled = false; herzlicht.light_volumetric_fog_energy = 0.; add_child(herzlicht)

const WEIT := AABB(Vector3(-4000, -4000, -4000), Vector3(8000, 8000, 8000))

func netz(n: String) -> ArrayMesh:
	if netze.has(n): return netze[n]
	var b := FileAccess.get_file_as_bytes(daten + "netze/%s.netz" % n); var nv := b.decode_s32(0); var ni := b.decode_s32(4); var o := 8; var A := []; A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
	A[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
	A[Mesh.ARRAY_COLOR] = b.slice(o, o + nv * 16).to_color_array(); o += nv * 16
	A[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
	A[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
	A[Mesh.ARRAY_CUSTOM0] = b.slice(o, o + nv * 16).to_float32_array(); o += nv * 16
	A[Mesh.ARRAY_INDEX] = b.slice(o, o + ni * 4).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); netze[n] = m; return m

func _netze() -> void:
	var sh := load("res://shaders/wesen.gdshader"); var ka := load("res://data/karten.png")
	for w in 8:
		var z := []
		for k in 3: var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("wahr", w); m.set_shader_parameter("klasse", k); m.set_shader_parameter("karten", ka); m.set_shader_parameter("dauer", [2.6, 6.5, 4.][k]); z.append(m)
		mat.append(z)

func _gitter(t: int) -> ArrayMesh:            # Kachel mit Schuerze gegen Ritzen
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var s := KG / t; var q := t + 3
	for j in q:
		for i in q:
			var rand := i == 0 or j == 0 or i == q - 1 or j == q - 1
			v.append(Vector3(clampf((i - 1) * s, 0, KG), -5. if rand else 0., clampf((j - 1) * s, 0, KG)))
	for j in q - 1:
		for i in q - 1: var a := j * q + i; ix.append_array([a, a + 1, a + q, a + 1, a + q + 1, a + q])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m

func _boden() -> void:
	var mb := ShaderMaterial.new(); mb.shader = load("res://shaders/boden.gdshader")
	for t in [128, 64, 32]: var g := _gitter(t); g.surface_set_material(0, mb); boden_lod.append(g)
	for j in K:
		for i in K:
			var n := MeshInstance3D.new(); n.mesh = boden_lod[2]; n.custom_aabb = WEIT; add_child(n)
			kacheln.append({"o": Vector2(i * KG, j * KG), "pos": Vector2(i * KG, j * KG), "boden": n, "pfl": [], "stamm": [[], [], [], [], [], [], [], []], "lod": -1, "da": [false, false, false, false, false, false, false, false, false], "war": [false, false, false, false, false, false, false, false]})
	# Spiegel auf Hoehe null
	var v := PackedVector3Array([Vector3.ZERO]); var ix := PackedInt32Array(); var S := 160; var Z := 90
	for r in Z:
		for s in S: var a := s * TAU / S; var ra := 985. * pow((r + 1.) / Z, 1.7); v.append(Vector3(cos(a) * ra, 0, sin(a) * ra))
	for s in S: ix.append_array([0, 1 + s, 1 + (s + 1) % S])
	for r in Z - 1:
		for s in S: var a := 1 + r * S + s; var b := 1 + r * S + (s + 1) % S; ix.append_array([a, a + S, b, b, a + S, b + S])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	m_wasser = ShaderMaterial.new(); m_wasser.shader = load("res://shaders/wasser.gdshader"); m.surface_set_material(0, m_wasser)
	var wn := MeshInstance3D.new(); wn.mesh = m; wn.custom_aabb = WEIT; wn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(wn)

func _mmi(m: Mesh, xf: Array, ma: Material, custom := []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = custom.size() > 0; mm.mesh = m; mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		if custom.size() > 0: mm.set_instance_custom_data(i, custom[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = ma; n.custom_aabb = WEIT; return n

func _nah_platz(p: Vector2, r: float, art := 2) -> bool:      # art: 0 Himmelsrichtungen, 1 Mischwelten, 2 alle
	for q in plaetze: if (art == 2 or q[3] == 2 or q[3] == art) and Vector2(wrapf(p.x - q[0], -L/2, L/2), wrapf(p.y - q[1], -L/2, L/2)).length() < r: return true
	return false

func _pflanzen() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 11; var no := FastNoiseLite.new(); no.seed = 4; no.frequency = .011
	for k in kacheln:
		var li := []; for w in 8: li.append([[], [], []])
		for kl in 3:
			for i in [46, 52, 60][kl]:
				var p := Vector2(rng.randf(), rng.randf()) * KG; var g: Vector2 = k.o + p; var dreh := rng.randf() * TAU; var gr := rng.randf(); var wuerfel := rng.randf()
				if Vector2(wrapf(g.x, -L/2, L/2), wrapf(g.y, -L/2, L/2)).length() < [16., 7., 5.][kl]: continue
				var nah := [_nah_platz(g, [76., 70., 62.][kl], 0), _nah_platz(g, [76., 70., 62.][kl], 1)]; if nah[0] and nah[1]: continue
				var c := no.get_noise_2d(g.x, g.y) * .5 + .5
				var hh := [h4(g.x, g.y), h4(g.x, g.y, true)]; var hhx := [h4(g.x + 2., g.y), h4(g.x + 2., g.y, true)]; var hhz := [h4(g.x, g.y + 2.), h4(g.x, g.y + 2., true)]
				for w in 8:
					if nah[w / 4]: continue
					var h: float = hh[w / 4][w % 4]; var hx: float = hhx[w / 4][w % 4]; var hz: float = hhz[w / 4][w % 4]
					var st := Vector2(hx - h, hz - h).length() * .5; if h < [1.6, .9, .5][kl]: continue
					var ok := false
					match w:
						0: ok = [st < .75 and h < 85. and wuerfel < c * 1.7 - .35, st < 1.1 and wuerfel < .34, st < 1.2 and wuerfel < .6][kl]
						1: ok = [st < .6 and wuerfel < c * 1.6 - .42, st < .6 and wuerfel < (1. - c) * 1.3 - .1, wuerfel < .5][kl]
						2: ok = [st < .7 and wuerfel < c * .9 - .2, st < 1. and wuerfel < (1. - c) * .9, st < 1.2 and wuerfel < .55][kl]
						3: ok = [st < .8 and wuerfel < c * 1.2 - .25, st < 1.1 and wuerfel < .75, st < 1.1 and wuerfel < .8][kl]
						4: ok = [st < .45 and wuerfel < c * 1.5 - .45, st < .5 and wuerfel < c * 1.3 - .15, st < 1. and wuerfel < .4][kl]
						5: ok = [st < .5 and wuerfel < c * 1.7 - .55, st < .6 and wuerfel < (1. - c) * .8 - .1, st < .9 and wuerfel < .35][kl]
						6: ok = [st < .8 and wuerfel < (1. - c) * 1.1 - .2, st < 1. and wuerfel < c * 1.2 - .15, st < 1.2 and wuerfel < .5][kl]
						7: ok = [st < .7 and wuerfel < c * 1.1 - .3, st < 1. and wuerfel < (1. - c) * 1.3 - .1, st < 1.1 and wuerfel < .45][kl]
					if not ok: continue
					var s: float = [[.75 + gr * .75, .7 + gr * 1.1, .6 + gr * gr * 2.4], [.7 + gr * .8, .55 + gr * .7, .5 + gr * gr * 2.], [.7 + gr * .8, .8 + gr * 1.3, .6 + gr * 1.2], [.55 + gr * gr * 1.7, .9 + gr * 1.7, .7 + gr * 1.1],
						[.7 + gr * .9, .5 + gr * .9, .5 + gr * gr * 1.6], [.75 + gr * .9, .4 + gr * .5, .5 + gr * gr * 2.], [.6 + gr * gr * 1.5, .6 + gr * 1., .6 + gr * 1.3], [.55 + gr * gr * 1.3, .5 + gr * .9, .5 + gr * gr * 2.2]][w][kl]
					var b := Basis(Vector3.UP, dreh); if kl > 0: b = Basis(Vector3(-(hz - h) * -.25, 0, -(hx - h) * .25).limit_length(.5).normalized() if st > .05 else Vector3.RIGHT, minf(st, .5) * .5) * b
					li[w][kl].append(Transform3D(b.scaled(Vector3.ONE * s), Vector3(p.x, -.1, p.y)))
					if kl == 0: k.stamm[w].append(Vector3(p.x, p.y, [.5, .75, .7, .9, .65, .75, 1.9, 1.2][w] * s))
					elif kl == 1 and (w == 0 or w == 2): k.stamm[w].append(Vector3(p.x, p.y, [1.4, 0, 2.2][w] * s))
		for w in 8:
			var zeile := []
			for kl in 3:
				var n = null
				if li[w][kl].size() > 0: n = _mmi(netz("%s%d_2" % ["TMS"[kl], w]), li[w][kl], mat[w][0]); n.visible = false; add_child(n)
				zeile.append(n)
			k.pfl.append(zeile)
	# Gras: ein Feld, das mitwandert
	var xf := []; var cu := []; var W := 116.; var z := 330
	for j in z:
		for i in z: xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(.7, 1.35)), Vector3((i + rng.randf()) * W / z, 0, (j + rng.randf()) * W / z)))
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for b in 5:
		var a := b * 2.4 + .3; var d := Vector3(cos(a), 0, sin(a)); var q := Vector3(-d.z, 0, d.x); var fu := d * (.05 + .05 * b); var ho := [.62, .5, .74, .44, .56][b] as float; var i0 := v.size()
		for s in 4:
			var t := s / 3.; var m := fu + d * .26 * t * t + Vector3.UP * ho * t * (1. - .12 * t); var br := .021 * (1. - t * .92)
			for sg in [-1., 1.]: v.append(m + q * br * sg); nn.append((d * .7 + Vector3.UP * .5).normalized()); uv.append(Vector2(sg * .5 + .5, t))
		for s in 3: var o := i0 + s * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_NORMAL] = nn; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_INDEX] = ix; var gm := ArrayMesh.new(); gm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	xf.shuffle(); var mg := ShaderMaterial.new(); mg.shader = load("res://shaders/gras.gdshader"); var g := _mmi(gm, xf, mg); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)
	gras = g
	# Flocken und Funken
	var qm := QuadMesh.new(); xf = []; cu = []
	for i in 5000: xf.append(Transform3D(Basis.IDENTITY, Vector3(rng.randf(), rng.randf(), rng.randf()) * 64.)); cu.append(Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	m_flocken = ShaderMaterial.new(); m_flocken.shader = load("res://shaders/flocken.gdshader"); var fl := _mmi(qm, xf, m_flocken, cu); fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fl)
	xf = []; cu = []
	for i in 26000: xf.append(Transform3D.IDENTITY); cu.append(Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	m_funken = ShaderMaterial.new(); m_funken.shader = load("res://shaders/funken.gdshader"); var fu := _mmi(qm, xf, m_funken, cu); fu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fu); luft_mm = [fl, fu]

func _einzel(n: String, w: int, kl: int, p: Vector3, s: float, dreh: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = netz(n); m.material_override = mat[w][kl]; m.custom_aabb = AABB(WEIT.position / s, WEIT.size / s); m.transform = Transform3D(Basis(Vector3.UP, dreh).scaled(Vector3.ONE * s), p); m.visible = false; add_child(m); return m

const LUFTMASS := [1., 1.15, 1.1, .9, 1.15, 1.25, 1.1, 1.2]
func _luft() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var n := 0; var alle: Array[Vector2] = []
	while n < 34:
		var p := Vector2(rng.randf(), rng.randf()) * L; if n < 3: p = [Vector2(120, -95), Vector2(-150, 130), Vector2(-60, -210)][n]
		var frei := not _nah_platz(p, 105.) and (n < 3 or Vector2(wrapf(p.x, -L/2, L/2), wrapf(p.y, -L/2, L/2)).length() > 90.)
		for q in alle: if Vector2(wrapf(p.x - q.x, -L/2, L/2), wrapf(p.y - q.y, -L/2, L/2)).length() < 125.: frei = false
		if not frei: continue
		alle.append(p); var h := h4(p.x, p.y); var hb := h4(p.x, p.y, true); var ho := maxf(maxf(maxf(h.x, h.y), maxf(h.z, h.w)), maxf(maxf(hb.x, hb.y), maxf(hb.z, hb.w))); var y := maxf(ho * .5 + 52. + rng.randf() * 58., ho + 34.); var s := rng.randf_range(.65, 1.5); var d := rng.randf() * TAU; var e := []
		for w in 8: e.append(_einzel("A%d_1" % w, w, 2, Vector3(p.x, y, p.y), s * LUFTMASS[w], d))
		schweber.append({"p": p, "jetzt": p, "y": y, "s": s, "n": e}); n += 1

func _bauten() -> void:
	for q in plaetze:
		var e := []; for w in 8: e.append(_einzel("L%d_0" % w, w, 1, Vector3(q[0], -.1, q[1]), 1., DREH[w]) if q[3] == 2 or int(q[3]) == w / 4 else null)
		bauten.append({"p": Vector2(q[0], q[1]), "jetzt": Vector2(q[0], q[1]), "n": e})

func _tiere() -> void:
	var sh := load("res://shaders/tier.gdshader")
	for w in 8:
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("wahr", w); m.set_shader_parameter("karten", load("res://data/karten.png")); m.set_shader_parameter("da", 0.); var l := []
		for i in [11, 1, 1, 2, 17, 1, 1, 9][w]:
			var n := MeshInstance3D.new(); n.mesh = netz(["manta", "wal", "drache", "qualle", "kranich", "phoenix", "anglerfisch", "narwal"][w]); n.material_override = m; n.custom_aabb = WEIT; n.set_instance_shader_parameter("ph", i * 1.7); n.visible = false; add_child(n); l.append(n)
		tiere.append({"m": m, "n": l})

func _klang() -> void:
	for n in ["nord", "ost", "sued", "west", "nordost", "suedost", "suedwest", "nordwest", "leer", "kosmos", "innen", "wind", "welle", "schritt", "m0", "m1", "m2", "m3", "m4", "m5", "m6", "m7"]:
		var p := AudioStreamPlayer.new(); var s: AudioStream; var ogg: String = daten + n + ".ogg"; var endlos: bool = n not in ["welle", "schritt"] and not n[1].is_valid_int()
		if FileAccess.file_exists(ogg): var o := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(ogg)); o.loop = endlos; s = o
		else:
			var q: AudioStreamWAV = load("res://data/klang/%s.wav" % n).duplicate(); s = q
			if endlos: q.loop_mode = AudioStreamWAV.LOOP_FORWARD; q.loop_end = int(q.get_length() * q.mix_rate)
		p.stream = s; p.volume_db = -60. if endlos else -1. if n[1].is_valid_int() else [-3., -20.][int(n == "schritt")]; add_child(p); toene[n] = p
		if endlos: p.play()
	var d := PackedByteArray(); d.resize(66150)
	for i in 33075:      # Glocke fuer Entdeckungen: drei Toene nacheinander
		var x := 0.; for k in 3: var q: float = i / 22050. - k * .13; if q > 0.: x += sin(TAU * q * [523.25, 783.99, 1174.66][k]) * exp(-q * 4.5) * minf(q * 300., 1.) * .22 + sin(TAU * q * [523.25, 783.99, 1174.66][k] * 2.76) * exp(-q * 11.) * .05
		d.encode_s16(i * 2, int(clampf(x * minf((33075 - i) / 3000., 1.), -1., 1.) * 32000.))
	var g := AudioStreamWAV.new(); g.format = AudioStreamWAV.FORMAT_16_BITS; g.mix_rate = 22050; g.data = d; var gp := AudioStreamPlayer.new(); gp.stream = g; gp.volume_db = -9.; add_child(gp); toene["fund"] = gp
	for n in toene: if not n[1].is_valid_int(): toene[n].process_mode = Node.PROCESS_MODE_ALWAYS      # klingt im Menue leise weiter

# ------------------------------------------------------------------ Pflege
func _wahr_in(c: Vector2, rad: float) -> Array:      # welche Wahrheiten in einem Kreis vorkommen
	var da := [false, false, false, false, false, false, false, false, false]
	for i in range(wellen.size() - 1, -1, -1):
		var q = wellen[i]; var e := c.distance_to(q.p)
		if q.r - e < -rad - 17.: continue
		da[q.w] = true
		if q.r - e - rad - 17. > 34. + .1 * e: return da
	da[grundw] = true; return da

func _setz_mm(n: MultiMeshInstance3D, name_: String) -> void:
	var m := netz(name_); if n.multimesh.mesh != m: n.multimesh.mesh = m

func _kacheln_pflegen() -> void:
	var sp := Vector2(spieler.position.x, spieler.position.z); var y: float = spieler.position.y; var cam: Camera3D = spieler.kamera; var bl := -cam.global_basis.z; var bv := Vector2(bl.x, bl.z); var flach := bv.length() > .45 and absf(k_ist) < 1. / 900.; bv = bv.normalized()
	for ki in kacheln.size():
		var k = kacheln[ki]; var c: Vector2 = k.o + Vector2(KG, KG) * .5; c += Vector2(roundf((sp.x - c.x) / L), roundf((sp.y - c.y) / L)) * L
		var e: Vector2 = c - Vector2(KG, KG) * .5; var d := c.distance_to(sp); var hin := flach and d > 150. and (c - sp).dot(bv) < -95.
		var b: MeshInstance3D = k.boden; b.visible = not hin
		if e != k.pos or k.lod < 0: k.pos = e; b.position = Vector3(e.x, 0, e.y)
		var d3 := sqrt(d * d + maxf(y - 40., 0.) * maxf(y - 40., 0.)) / weite; var lod := 0 if d3 < 175. else 1 if d3 < 420. else 2
		if lod != k.lod: k.lod = lod; b.mesh = boden_lod[lod]
		var sch := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d < (250. if y < 150. else 420.) * weite else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; b.cast_shadow = sch
		if (ki + reihe) % 4 == 0 or d < 260.: k.da = _wahr_in(c, 91.)
		for w in 8:
			if not k.da[w] and not k.war[w]: continue
			k.war[w] = k.da[w]
			for kl in 3:
				var n: MultiMeshInstance3D = k.pfl[w][kl]; if n == null: continue
				var s: bool = k.da[w] and not hin and d3 < [2000., 520., 260.][kl]; n.visible = s
				if s: n.position = Vector3(e.x, 0, e.y); _setz_mm(n, "%s%d_%d" % ["TMS"[kl], w, 0 if d3 < [120., 105., 90.][kl] else 1 if d3 < [330., 230., 170.][kl] else 2]); n.cast_shadow = sch
	for s in schweber:
		var c: Vector2 = s.p + Vector2(roundf((sp.x - s.p.x) / L), roundf((sp.y - s.p.y) / L)) * L; s.jetzt = c; var da := _wahr_in(c, 20.); var d := Vector3(c.x - sp.x, s.y - y, c.y - sp.y).length()
		for w in 8:
			var n: MeshInstance3D = s.n[w]; n.visible = da[w]; if not da[w]: continue
			n.position = Vector3(c.x, s.y, c.y); n.mesh = netz("A%d_%d" % [w, 0 if d < 170. else 1 if d < 520. else 2]); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d < 330. else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in bauten:
		var c: Vector2 = s.p + Vector2(roundf((sp.x - s.p.x) / L), roundf((sp.y - s.p.y) / L)) * L; s.jetzt = c; var da := _wahr_in(c, 5.); var d := c.distance_to(sp)
		for w in 8:
			var n: MeshInstance3D = s.n[w]; if n == null: continue
			n.visible = da[w]; n.position = Vector3(c.x, -.1, c.y); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d < 420. else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	reihe += 1

func _tiere_pflegen(dt: float) -> void:
	var sp: Vector3 = spieler.position; var zi := Vector3(sp.x, clampf(sp.y - 25., 0., 110.), sp.z); tier_mitte = tier_mitte.lerp(zi, 1. - exp(-dt * .16)); if tier_mitte.distance_to(zi) > 420.: tier_mitte = zi + (tier_mitte - zi).limit_length(420.)
	for w in 8:
		tier_da[w] = move_toward(tier_da[w], 1. if jetzt == w and (stimm[w] if w < 4 else stimm2[w - 4]) > .6 else 0., dt * (.28 if jetzt == w else .55)); var t = tiere[w]; t.m.set_shader_parameter("da", tier_da[w])
		for n in t.n: n.visible = tier_da[w] > .005
		if tier_da[w] < .005: continue
		var uhr: float = zeit + tier_ab[w]; var mitte: Vector3 = tier_fest.get(w, tier_mitte)
		match w:
			0:
				for i in t.n.size(): _bahn(mitte, t.n[i], uhr * .085 + i * .13 + .2 * sin(i * 5.), 150. + 26. * sin(i * 2.4), 78. + 17. * sin(i * 1.7 + uhr * .2), 1.5 + .5 * sin(i * 3.1))
			1: _bahn(mitte, t.n[0], uhr * .042 - .9, 165., 92. + 7. * sin(uhr * .2), 1.35)
			2: t.m.set_shader_parameter("mitte", mitte); t.m.set_shader_parameter("bahn", uhr * .13)
			3:
				for i in t.n.size(): _bahn(mitte, t.n[i], uhr * .02 + i * 2.3 + 3.6, 210. + i * 60., 128. + i * 18. + 9. * sin(uhr * .3 + i), [46., 30.][i]); t.n[i].rotation = Vector3(.12 * sin(uhr * .21 + i), 0, .12 * cos(uhr * .17))
			4:                                             # Kraniche ziehen im Keil
				for i in t.n.size(): var r := float((i + 1) / 2); _bahn(mitte, t.n[i], uhr * .10 - r * .055, 135. + (r * 7.5 if i % 2 else -r * 7.5), 62. + 2.5 * sin(uhr * .5 + i * 1.3) + r * .8, 1.9)
			5: _bahn(mitte, t.n[0], uhr * .115, 150. + 25. * sin(uhr * .13), 78. + 16. * sin(uhr * .24), 2.1)
			6: _bahn(mitte, t.n[0], -uhr * .035 + 2.4, 150., 58. + 8. * sin(uhr * .17), 1.7, true)
			7:                                             # Narwale springen durch die Luft wie durch Wellen
				for i in t.n.size(): var u: float = uhr * .075 + i * .11 + .16 * sin(i * 3.7); _bahn(mitte, t.n[i], u, 112. + 30. * sin(i * 2.1), 46. + 13. * sin(i * 1.9) + 15. * sin(u * 7. + i), 2.1 + .5 * sin(i * 4.1), false, .62 * cos(u * 7. + i))
		momente.tiere(w, t.n)

func _bahn(mitte: Vector3, n: Node3D, u: float, r: float, y: float, s: float, zurueck := false, steig := 0.) -> void:
	var p := mitte + Vector3(cos(u) * r, y, sin(u) * r); n.transform = Transform3D(Basis.looking_at(Vector3(-sin(u), .06 * sin(u * 3.) + steig, cos(u)) * (-1. if zurueck else 1.), Vector3.UP).rotated(Vector3(-sin(u), 0, cos(u)), .1).scaled(Vector3.ONE * s), p)

# Boden unter den Fuessen: Gelaende, Spiegel, fliegende Inseln
func grund(p: Vector3) -> float:
	var h := maxf(hoehe(Vector2(p.x, p.z)), 0.)
	if jetzt == 1:
		for s in schweber:
			var d: float = Vector2(p.x, p.z).distance_to(s.jetzt); var top: float = s.y + 1.1 * s.s * 1.15
			if d < 12.2 * s.s * 1.15 and p.y > top - 1.2: h = maxf(h, top)
		for b in bauten:                               # Stufen der Pagode
			var d: float = Vector2(p.x, p.z).distance_to(b.jetzt); if d < 47.8 and wahrheit(Vector2(p.x, p.z))[0].y > .9: h += 3.3 if d < 33.8 else 2.2 if d < 40.8 else 1.1
	elif jetzt == 4:                                   # Eisinseln
		for s in schweber:
			var g: float = s.s * LUFTMASS[4]; if Vector2(p.x, p.z).distance_to(s.jetzt) < 11.5 * g and p.y > s.y: h = maxf(h, s.y + 1.3 * g)
	elif jetzt == 5 or jetzt == 7:
		for b in bauten:
			if jetzt == 7 and momente.laeuft(7) and b.jetzt.distance_to(momente.ort) < 9.: h = maxf(h, momente.deck(p)); continue      # es faehrt gerade
			var q: Vector2 = Vector2(p.x, p.z) - b.jetzt; if b.n[jetzt] == null or q.length_squared() > 1800. or gilt(b.jetzt, jetzt) < .9: continue
			var o := hoehe(b.jetzt) - .1; h = maxf(h, o + (_treppe(q, p.y - o) if jetzt == 5 else _deck(q.rotated(DREH[7]), p.y - o)))
	return h

# Weltenbaum: Mitte und Radius des Stamms in der Hoehe z, wie in blender/wesen2.py
func stamm_bei(z: float) -> Vector3:
	var t := clampf((z + 2.) / 44., 0., 1.); return Vector3(2.5 * sin(t * 3.), -(2. * sin(t * 2.2 + 1.) - 1.7), 7.2 * (1. - .52 * t) + 7. * exp(-t * 8.))
func _treppe(q: Vector2, y: float) -> float:       # Wendeltreppe und Plattformen
	var best := -99.
	for i in 4:
		var f := .32 + i * .2; var a := i * 2.1; var m := stamm_bei(f * 40. + .2); var o := f * 40. + .4
		if y > o - 1.2 and q.distance_to(Vector2(m.x + 9.5 * cos(a), m.y - 9.5 * sin(a))) < 4.3: best = maxf(best, o)
	for k in 3:
		var z := clampf(y, 0., 41.); var m := stamm_bei(z); var d := q - Vector2(m.x, m.y); var f := (fposmod(-d.angle(), TAU) + TAU * k) / (TAU * 2.6); if f > 1.02: continue
		var o := f * 40. + .55; if y < o - 1.3: continue
		m = stamm_bei(o); var r := q.distance_to(Vector2(m.x, m.y)); if absf(r - m.z - 1.5) < 2.: best = maxf(best, o)
	return best
var _schiff := Transform3D(Basis(Vector3(0, 1, 0), .13) * Basis(Vector3(1, 0, 0), .20), Vector3(0, 4, 15))
func _deck(q: Vector2, y: float) -> float:         # Schiffsdeck, gerechnet in Blender-Achsen (z oben)
	var zi := Vector2(q.x, -q.y); var l := Vector2(zi.x, zi.y - 4.); var w := Vector3.ZERO; var dk := 0.
	for i in 5: dk = 8.6 + 2.6 * pow(maxf(0., (l.y - 14.) / 18.), 1.6) + 3.8 * smoothstep(-17., -20., l.y); w = _schiff * Vector3(l.x, l.y, dk); l += zi - Vector2(w.x, w.y)
	if l.y < -31.5 or l.y > 30.: return -99.
	var br := 6.8 * (1. - pow(maxf(0., (l.y - 6.) / 27.), 2.1)) * (1. - .22 * maxf(0., (-l.y - 12.) / 20.)); return w.z if absf(l.x) < br and y > w.z - 1.2 else -99.

func schieb(p: Vector3) -> Vector3:                 # Staemme und Pfeiler sind fest
	var q := Vector2(p.x, p.z); var w := jetzt; if w == LEER: return p
	var i := posmod(int(floorf(q.x / KG)), K); var j := posmod(int(floorf(q.y / KG)), K); var k = kacheln[j * K + i]; var g := hoehe(q)
	if p.y - g < 5. and gilt(q, w) > .7:
		for s in k.stamm[w]:
			var m: Vector2 = k.pos + Vector2(s.x, s.y); var d := q - m; var r: float = s.z + .35
			if d.length_squared() < r * r: q = m + d.normalized() * r
	for b in bauten:
		var c: Vector2 = b.jetzt; if b.n[w] == null or q.distance_squared_to(c) > 14000. or momente.laeuft(6) and momente.t > 3. and momente.t < 24.5: continue
		if w == 5 and q.distance_squared_to(c) < 400.:     # der Stamm wird nach oben duenner
			var m := stamm_bei(p.y - 1.7 - g); var mi := c + Vector2(m.x, m.y); var d := q - mi; if p.y - g < 46. and d.length() < m.z + .35: q = mi + d.normalized() * (m.z + .35)
		if p.y > 32. or (w >= 4 and p.y - g > 9.): continue
		for s in kollision[w]:
			if w == 5 and s[2] > 5.: continue
			var m := c + Vector2(s[0], -s[1]).rotated(-DREH[w]); var d := q - m; var r: float = s[2] + .35
			if d.length_squared() < r * r: q = m + d.normalized() * r
	return momente.reling(Vector3(q.x, p.y, q.y))
