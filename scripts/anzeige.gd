extends CanvasLayer
# Titel, Ansagen und die Windrose.
const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
var welt: Node3D
var rose: Control
var grund: GradientTexture2D         # weicher dunkler Fleck, damit Schrift auch auf Schnee und Lava lesbar ist
var tipp_f: TextureRect
var gross_f: TextureRect             # derselbe Fleck hinter den Ansagen
var gross: Label
var klein: Label
var tipp: Label
var takt: Label
var ansage_t := 0.0
var ansage_d := 5.0
var tipp_t := 9.0
var gesehen := {}
var aus := false
var mass := 1.0                    # auf kleinen Schirmen groesser
var lebt := false
var wartet := OS.has_feature("web")      # im Browser laeuft die Begruessung erst, wenn das Startbild weg ist

func _schrift(g: int, w := 400) -> LabelSettings:
	var fv := FontVariation.new(); fv.base_font = load("res://data/fraunces.woff2"); var ts := TextServerManager.get_primary_interface(); fv.variation_opentype = {ts.name_to_tag("wght"): w}; fv.spacing_glyph = int(g * .16)
	var l := LabelSettings.new(); l.font = fv; l.font_size = g; l.shadow_size = 3; l.shadow_color = Color(0, 0, 0, .28); l.shadow_offset = Vector2(0, 2); return l
func _label(g: int, y: float, h: float) -> Label:
	var l := Label.new(); l.label_settings = _schrift(g); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.anchor_right = 1.; l.anchor_top = y; l.anchor_bottom = y; l.offset_bottom = h; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(l); return l

func _ready() -> void:
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0., .25, .5, .75, 1.]); gr.colors = PackedColorArray([.34, .27, .14, .04, 0.].map(func(x): return Color(.03, .04, .08, x))); grund = GradientTexture2D.new(); grund.gradient = gr; grund.fill = GradientTexture2D.FILL_RADIAL; grund.fill_from = Vector2(.5, .5); grund.fill_to = Vector2(1., .5); grund.width = 256; grund.height = 64
	tipp_f = TextureRect.new(); tipp_f.texture = grund; tipp_f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tipp_f.stretch_mode = TextureRect.STRETCH_SCALE; tipp_f.mouse_filter = Control.MOUSE_FILTER_IGNORE; tipp_f.anchor_left = .5; tipp_f.anchor_right = .5; tipp_f.anchor_top = .80; tipp_f.anchor_bottom = .80; tipp_f.offset_top = -22.; tipp_f.offset_bottom = 58.; add_child(tipp_f)
	gross_f = tipp_f.duplicate(); gross_f.anchor_top = .30; gross_f.anchor_bottom = .30; gross_f.offset_top = -58.; gross_f.offset_bottom = 226.; add_child(gross_f)
	gross = _label(92, .30, 120.); klein = _label(30, .30, 40.); klein.offset_top = 128.; klein.offset_bottom = 170.; tipp = _label(24, .80, 40.); takt = _label(24, 0., 40.); takt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; takt.offset_left = 28.; takt.offset_top = 18.
	for l in [klein, tipp]: l.label_settings.outline_size = 7
	rose = Control.new(); rose.anchor_left = .5; rose.anchor_right = .5; rose.anchor_top = 1.; rose.anchor_bottom = 1.; rose.offset_top = -92.; rose.mouse_filter = Control.MOUSE_FILTER_IGNORE; rose.draw.connect(_rose); add_child(rose)
	ansage(Texte.t("name"), Texte.t("motto"), Color(.24, .26, .32), Texte.t("los"), 8.)

func farbe(w: int) -> Color: return welt.FARBE[w].lerp(Color.WHITE, .78)
func ansage(a: String, b: String, c: Color, t := "", d := 5.0) -> void:
	gross.text = a; klein.text = b; ansage_t = 0.; ansage_d = d; gross.modulate = c; klein.modulate = c; gross.label_settings.shadow_color = Color(0, 0, 0, .0 if c.v < .4 else .55); klein.label_settings.shadow_color = gross.label_settings.shadow_color; tipp.label_settings.shadow_color = gross.label_settings.shadow_color; for l in [klein, tipp]: l.label_settings.outline_color = Color(.02, .03, .07, 0. if c.v < .4 else .42)
	if t != "": tipp.text = t; tipp_t = d + 1.; tipp.modulate = c if c.v < .4 else Color.WHITE
func fuer_finger() -> void: mass = 1.5; rose.offset_top = -138.; klein.label_settings.font_size = 40; klein.offset_top = 136.; tipp.label_settings.font_size = 38;
func neue_wahrheit(w: int) -> void:
	if welt.film.an: welt.film.karte(w); return
	if gesehen.has(w): return
	gesehen[w] = true; var t := ""
	if welt.spieler.auto == null: t = {1: Texte.t("tipp1_f" if mass > 1. else "tipp1"), 2: Texte.t("tipp2"), 3: Texte.t("tipp3_f") if mass > 1. else Texte.t("tipp3") % Texte.tief(), 4: Texte.t("tipp4_f" if mass > 1. else "tipp4"), 5: Texte.t("tipp5_f" if mass > 1. else "tipp5")}.get(gesehen.size(), "")
	ansage(Texte.t("namen")[w], Texte.t("titel")[w], farbe(w), t, 4.5)
func melde(m: String, d := 2.5) -> void: tipp.text = m; tipp_t = d; ansage_t = maxf(ansage_t, 2.5); tipp.modulate = Color(1, 1, 1); tipp.label_settings.shadow_color = Color(0, 0, 0, .55); tipp.label_settings.outline_color = Color(.02, .03, .07, .42)

func _process(dt: float) -> void:
	if wartet:
		var drin = JavaScriptBridge.eval("window.DRIN ? window.DRIN : 0"); wartet = drin == 0; dt = 0.; var f = welt.film
		if wartet and not f.an and welt.jetzt == welt.LEER and welt.malt_schon() and JavaScriptBridge.eval("window.SCHAU ? 1 : 0") == 1: f.zeige_vor()      # die Welt lebt schon hinter der Startseite
		if f.vorschau and not lebt and f.t > 5.4: lebt = true; JavaScriptBridge.eval("window.LEBT && window.LEBT()")
		if not wartet and f.vorschau: f.abbruch(); welt.beginne_neu()
		if drin == 2: welt.film.start()              # die Startseite hat einen eigenen Knopf fuer den Rundflug
	ansage_t += dt; tipp_t -= dt; var a := smoothstep(0., 1.1, ansage_t) * smoothstep(ansage_d, ansage_d - 1.5, ansage_t); gross.self_modulate.a = a; klein.self_modulate.a = a * .95; tipp.self_modulate.a = clampf(tipp_t, 0., 1.) * smoothstep(1., 2.5, ansage_t)
	var tb := tipp.label_settings.font.get_string_size(tipp.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tipp.label_settings.font_size).x * .5 + 110.; tipp_f.offset_left = -tb; tipp_f.offset_right = tb; tipp_f.modulate.a = tipp.self_modulate.a * 1.5 * (1. if tipp.modulate.v > .5 else 0.)
	var gb := maxf(gross.get_minimum_size().x, klein.get_minimum_size().x) * .5 + 230.; gross_f.offset_left = -gb; gross_f.offset_right = gb; gross_f.modulate.a = a * 1.35 * (1. if gross.modulate.v > .5 else 0.)
	rose.visible = not aus and Einst.w.kompass; rose.queue_redraw(); takt.visible = Einst.w.bilder; if takt.visible: takt.text = "%d" % Engine.get_frames_per_second()

func _rose() -> void:
	var hell: float = 1. - welt.leer * (1. - welt.kosmos); rose.draw_set_transform(Vector2.ZERO, 0., Vector2.ONE * mass); if hell > .02: rose.draw_texture_rect(grund, Rect2(-520, -74, 1040, 200), false, Color(1, 1, 1, hell * 1.35))
	_rose1(Vector2(0, 1.5), true); _rose1(Vector2.ZERO, false)

func _rose1(o: Vector2, dunkel: bool) -> void:      # erst Schatten, dann Schrift
	rose.draw_set_transform(o, 0., Vector2.ONE * mass)
	var s = welt.spieler; var f: Font = tipp.label_settings.font; var br := 300.; var hell: float = welt.leer * (1. - welt.kosmos); var g := Color(.95, .97, 1.).lerp(Color(.25, .27, .33), hell); if dunkel and hell > .5: return
	if dunkel: g = Color(0, 0, 0)
	for i in 73:
		var w := wrapf(deg_to_rad(i * 5.) + s.gier, -PI, PI); if absf(w) > 1.35: continue
		var x := sin(w) * br; var al := pow(cos(w), 1.6); var gr := i % 18 == 0; var ha := i % 18 == 9
		rose.draw_line(Vector2(x, 46), Vector2(x, 46 - (15 if gr else 7 if i % 9 == 0 else 4)), Color(g, al * (.95 if gr else .6)), (2.5 if gr else 1.6) + (2. if dunkel else 0.), true)
		if (gr or ha) and i < 72:
			var k := i / 18 + (4 if ha else 0); var c: Color = welt.FARBE[k].lerp(g, .25) if hell < .5 and not dunkel else g; var t: String = Texte.t("rose")[k]; var an: bool = welt.jetzt == k; var gz := (34 if an else 25) if gr else (25 if an else 16)
			var o2 := Vector2(x - gz * (.36 if gr else .78), 24)
			if dunkel: rose.draw_string_outline(f, o2, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gz, 7, Color(.02, .03, .07, al * .5))
			else: rose.draw_string(f, o2, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gz, Color(c, al * (1. if an else .9)))
			var la: float = clampf(s.ladung.dot(welt.RICHT[k]) / .8, 0., 1.) if s.wahl == k or s.wahl < 0 and s.ladung.normalized().dot(welt.RICHT[k]) > .93 else 0.; if not an and la > .05: rose.draw_line(Vector2(x - 26 * la, 54), Vector2(x + 26 * la, 54), Color(c, al), 3., true)
	rose.draw_line(Vector2(0, 58), Vector2(0, 66), Color(g, .9), 2., true)
	var z: Vector2 = welt.ziel      # Wegmarke: naechstes Bauwerk dieser Welt, das noch nicht entdeckt ist
	if z != Vector2.INF:
		var d := z - Vector2(s.position.x, s.position.z); var w := clampf(wrapf(atan2(d.x, -d.y) + s.gier, -PI, PI), -1.2, 1.2); var x := sin(w) * br; var c: Color = welt.FARBE[welt.jetzt].lerp(g, .3) if not dunkel else g
		rose.draw_colored_polygon([Vector2(x, -14), Vector2(x + 8, -5), Vector2(x, 4), Vector2(x - 8, -5)], Color(c, .95)); var m := "%d m" % (roundi(d.length() / 10.) * 10)
		if dunkel: rose.draw_string_outline(f, Vector2(x - 60., -24), m, HORIZONTAL_ALIGNMENT_CENTER, 120., 18, 6, Color(.02, .03, .07, .5))
		else: rose.draw_string(f, Vector2(x - 60., -24), m, HORIZONTAL_ALIGNMENT_CENTER, 120., 18, Color(g, .95))
	if s.tauch > .05: rose.draw_arc(Vector2(0, -40), 22., -PI / 2, -PI / 2 + TAU * s.tauch / .9, 40, Color(1., .8, .5), 3., true)
