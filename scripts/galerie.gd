extends CanvasLayer
# Die Galerie: ein achteckiger Saal, jede Wand eine Himmelsrichtung. Landschaft, Bauwerk und Tier jeder Welt haengen als Gemaelde,
# der kleine Planet an der Decke, die Hohlwelt als Glasfenster im Boden, eigene Fotos auf den Staffeleien.
# Was noch nicht entdeckt ist, bleibt Vorzeichnung. In jedes fertige Bild kann man hineingehen.
const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
var welt: Node3D
var an := false
var sv: SubViewport
var rahmen: SubViewportContainer
var kamera: Camera3D
var bilder := []                   # {k, p, n, b, h, m, art}
var ansichten := {}
var ort := Vector3(0, 1.7, 5.2)
var gier := 0.0
var neig := 0.0
var schritt := 0.0
var tempo := Vector2.ZERO
var blick = null                   # das Bild vor der Nase
var hinein = null                  # {b, t, von, q0}: gerade auf dem Weg in ein Bild
var t_auf := 0.0
var auf_t := 0
var schleier: ColorRect
var flug: TextureRect              # das Bild ueber dem ganzen Schirm, waehrend dahinter die Welt erscheint
var gross: Label
var klein: Label
var hinweis: Label
var punkt: ColorRect
var weite := 12.5

func _ready() -> void:
	layer = 3; process_mode = Node.PROCESS_MODE_ALWAYS; visible = false; ansichten = JSON.parse_string(FileAccess.get_file_as_string("res://data/galerie/ansichten.json"))

# ------------------------------------------------------------------ Aufbau beim ersten Besuch
func _baue() -> void:
	rahmen = SubViewportContainer.new(); rahmen.stretch = true; rahmen.set_anchors_preset(Control.PRESET_FULL_RECT); rahmen.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(rahmen)
	sv = SubViewport.new(); sv.own_world_3d = true; sv.msaa_3d = Viewport.MSAA_4X; sv.handle_input_locally = false; sv.gui_disable_input = true; sv.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; rahmen.add_child(sv)
	var we := WorldEnvironment.new(); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(.02, .015, .012); env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; we.environment = env; sv.add_child(we)
	kamera = Camera3D.new(); kamera.near = .05; kamera.far = 60.; sv.add_child(kamera); kamera.current = true
	var S = JSON.parse_string(FileAccess.get_file_as_string("res://data/galerie/saal.json")); weite = S.weite; var ra: Texture2D = load("res://data/rauschen.png")
	var spiegel := Node3D.new(); spiegel.scale = Vector3(1, -1, 1); sv.add_child(spiegel); var netze := _netz(); var stoffe := []
	for n in ["saal", "saal_boden"]: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); m.set_shader_parameter("rausch", ra); stoffe.append(m)
	for x in [[netze[0], stoffe[0], sv], [netze[0], stoffe[0], spiegel], [netze[1], stoffe[1], sv]]: var mi := MeshInstance3D.new(); mi.mesh = x[0]; mi.material_override = x[1]; x[2].add_child(mi)
	for b in S.bilder: _haenge(b, 0, ra, [sv, spiegel])
	for b in S.staffelei: _haenge(b, 0, ra, [sv, spiegel])
	_haenge({"k": "oben", "p": [0, S.decke.y, 0], "n": [0, -1, 0], "b": S.decke.r * 2., "h": S.decke.r * 2.}, 1, ra, [sv, spiegel]); _haenge({"k": "innen", "p": [0, S.boden.y, 0], "n": [0, 1, 0], "b": S.boden.r * 2., "h": S.boden.r * 2.}, 2, ra, [sv])
	schleier = ColorRect.new(); schleier.set_anchors_preset(Control.PRESET_FULL_RECT); schleier.color = Color(.03, .02, .02, 1.); schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(schleier)
	punkt = ColorRect.new(); punkt.set_anchors_preset(Control.PRESET_CENTER); punkt.size = Vector2(5, 5); punkt.position = -Vector2(2.5, 2.5); punkt.color = Color(1, 1, 1, .55); punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(punkt)
	var grund := TextureRect.new(); grund.texture = welt.hud.grund; grund.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; grund.anchor_left = .5; grund.anchor_right = .5; grund.anchor_top = 1.; grund.anchor_bottom = 1.; grund.offset_left = -760.; grund.offset_right = 760.; grund.offset_top = -240.; grund.offset_bottom = 40.; grund.mouse_filter = Control.MOUSE_FILTER_IGNORE; grund.name = "Grund"; add_child(grund)
	gross = _label(44, -196.); klein = _label(26, -132.); hinweis = _label(24, -84.)
func _label(g: int, y: float) -> Label:
	var l := Label.new(); l.label_settings = welt.hud._schrift(g); l.label_settings.shadow_color = Color(0, 0, 0, .6); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.anchor_right = 1.; l.anchor_top = 1.; l.anchor_bottom = 1.; l.offset_top = y; l.offset_bottom = y + g * 1.4; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(l); return l

func _netz() -> Array:                             # saal.bin aus blender/galerie.py: [alles ausser Boden, Boden]
	var b := FileAccess.get_file_as_bytes("res://data/galerie/saal.bin"); var nv := b.decode_s32(0); var ni := b.decode_s32(4); var o := 8; var A := []; A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; var no := PackedVector3Array(); no.resize(nv); var li := PackedColorArray(); li.resize(nv); var uv := PackedVector2Array(); uv.resize(nv); var st := PackedVector2Array(); st.resize(nv); var o2 := o + nv * 4; var o3 := o2 + nv * 4
	for i in nv:
		var j := i * 4; no[i] = Vector3(b.decode_s8(o + j), b.decode_s8(o + j + 1), b.decode_s8(o + j + 2)) / 127.; st[i] = Vector2(b[o + j + 3], b[o2 + j + 3]); li[i] = Color(b[o2 + j] / 255., b[o2 + j + 1] / 255., b[o2 + j + 2] / 255.); uv[i] = Vector2(b.decode_half(o3 + j), b.decode_half(o3 + j + 2))
	A[Mesh.ARRAY_NORMAL] = no; A[Mesh.ARRAY_COLOR] = li; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_TEX_UV2] = st; o = o3 + nv * 4; var ix := b.slice(o, o + ni * 4).to_int32_array(); var teile := [PackedInt32Array(), PackedInt32Array()]
	for i in range(0, ni, 3): var t: int = int(st[ix[i]].x == 3.); teile[t].append(ix[i]); teile[t].append(ix[i + 1]); teile[t].append(ix[i + 2])
	return teile.map(func(t): A[Mesh.ARRAY_INDEX] = t; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m)

func _haenge(b: Dictionary, form: int, ra: Texture2D, wo: Array) -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/gemaelde.gdshader"); m.set_shader_parameter("rausch", ra); m.set_shader_parameter("form", form); var q := QuadMesh.new(); q.size = Vector2(b.b, b.h); q.material = m
	var n := Vector3(b.n[0], b.n[1], b.n[2]).normalized(); var p := Vector3(b.p[0], b.p[1], b.p[2])
	for w in wo: var mi := MeshInstance3D.new(); mi.mesh = q; mi.position = p; mi.basis = Basis.looking_at(-n, Vector3.UP if form == 0 else Vector3(0, 0, -1)); w.add_child(mi)
	bilder.append({"k": b.k, "p": p, "n": n, "b": b.b, "h": b.h, "m": m, "form": form, "da": false, "gemalt": 0., "tex": null, "a": null})
	if not b.k.begins_with("e"): var im := Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://data/galerie/%s.webp" % b.k)); im.generate_mipmaps(); bilder[-1].tex = ImageTexture.create_from_image(im); m.set_shader_parameter("bild", bilder[-1].tex); bilder[-1].a = ansichten[b.k]

# ------------------------------------------------------------------ Auf und zu
func oeffne() -> void:
	if an: return
	if welt.menue.foto: welt.menue._foto_ende()
	if welt.menue.offen: welt.menue.schliesse()
	if welt.film.an: welt.film.stopp()
	if sv == null: _baue()
	var f: Array = Einst.fotos; an = true; visible = true; auf_t = Time.get_ticks_msec(); t_auf = 0.; hinein = null; get_tree().paused = true; get_viewport().disable_3d = true; welt.hud.visible = false; ort = Vector3(0, 1.7, 5.2); tempo = Vector2.ZERO; neig = 0.; gier = 0.
	if welt.jetzt < 8: var r: Vector2 = welt.RICHT[welt.jetzt]; ort = Vector3(-r.x * 3.6, 1.7, -r.y * 3.6); gier = -atan2(r.x, -r.y)      # Blick auf die Wand der Welt, aus der man kommt
	for b in bilder:
		if b.k.begins_with("e"):
			var i := f.size() - 1 - int(b.k.substr(1)); b.a = f[i] if i >= 0 else null; b.da = i >= 0; b.tex = Einst.foto_bild(f[i]) if i >= 0 else null; b.gemalt = 1. if b.da else 0.; b.m.set_shader_parameter("leer", 0. if b.da else 1.); b.m.set_shader_parameter("bild", b.tex)
		else: b.da = Einst.funde.has(b.k); b.gemalt = 1. if b.da and Einst.gemalt.has(b.k) else 0.
		b.m.set_shader_parameter("gemalt", b.gemalt)
	welt.menue.fange()
func schliesse() -> void:
	an = false; visible = false; hinein = null; get_viewport().disable_3d = false; get_tree().paused = false; welt.hud.visible = true; Einst.sichere(); welt.menue.fange()

func tritt_ein(b: Dictionary) -> void:
	if hinein != null or b.a == null or not b.da: return
	hinein = {"b": b, "t": 0., "von": kamera.position, "q": kamera.quaternion, "fov": kamera.fov}; welt.toene.welle.pitch_scale = 1.3; welt.toene.welle.play()
func _drin() -> void:
	var b = hinein.b; var bs := get_viewport().get_visible_rect().size; var asp := bs.x / bs.y; schliesse(); welt.stell_dich(b.a); if not b.k.begins_with("e"): welt.nachhall = 3.5
	welt.farbe_da = 1. if welt.nachhall > 0. or welt.malstil >= 0 else 0.; var bild_asp := 1.5
	welt.spieler.kamera.fov = rad_to_deg(2. * atan(tan(deg_to_rad(b.a.sicht) * .5) * minf(bild_asp / asp, 1.)))      # so gross wie das Bild, wenn es den Schirm fuellt
	if flug == null: flug = TextureRect.new(); flug.set_anchors_preset(Control.PRESET_FULL_RECT); flug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; flug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; flug.mouse_filter = Control.MOUSE_FILTER_IGNORE; welt.hud.add_child(flug); welt.hud.move_child(flug, 0)
	flug.texture = b.tex; flug.modulate.a = 1.; var t := flug.create_tween(); t.tween_interval(.25); t.tween_property(flug, "modulate:a", 0., 1.1)

# ------------------------------------------------------------------ Eingaben
func _unhandled_input(e: InputEvent) -> void:
	if not an or e.is_action("voll") or e.is_action("bild"): return
	get_viewport().set_input_as_handled(); var frisch := Time.get_ticks_msec() - auf_t < 300
	if hinein != null: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION and welt.finger.an: return
	var zu: bool = e.is_action_pressed("pause") or e.is_action_pressed("galerie") or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B
	if zu and not frisch: schliesse()
	elif zu: pass
	elif e is InputEventMouseMotion and (Einst.maus_da() or e.button_mask & MOUSE_BUTTON_MASK_LEFT): schau(e.relative * .0021 * Einst.w.maus * Vector2(1., -1. if Einst.w.umkehr else 1.))
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not Einst.maus_da(): welt.menue.fange()
	elif not frisch and (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e.is_action_pressed("hoch") or e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER]): betritt()
func schau(r: Vector2) -> void: gier -= r.x; neig = clampf(neig - r.y, -1.5, 1.5)
func betritt() -> void: if blick != null: tritt_ein(blick)

# ------------------------------------------------------------------ Gehen und Sehen
func _process(dt: float) -> void:
	if not an: return
	dt = minf(dt, .1); t_auf += dt; schleier.color.a = 1. - smoothstep(.05, .7, t_auf); _ton(dt)
	kamera.fov = Einst.w.sicht - 8.
	if hinein != null: _gang(dt); return
	var bl := Input.get_vector("bli", "bre", "bho", "bti"); schau(Vector2(bl.x * absf(bl.x), bl.y * absf(bl.y) * (-1. if Einst.w.umkehr else 1.)) * dt * 2.6)
	var ein := Input.get_vector("li", "re", "vor", "zur"); var z := ein.rotated(-gier) * (6.4 if Input.is_action_pressed("schnell") else 3.3); tempo = tempo.lerp(z, 1. - exp(-dt * 8.)); var p := Vector2(ort.x, ort.z) + tempo * dt
	for w in 8: var r: Vector2 = welt.RICHT[w]; var d := p.dot(r) - (weite - .62); if d > 0.: p -= r * d
	for i in 8:                                    # Saeulen, Staffeleien, Baenke
		var a := PI / 8. + i * PI / 4.; for x in [[weite / cos(PI / 8.) - .12, .85], [7.4 if i % 2 == 0 else 1e3, .85], [6.6, .8] if i % 2 == 0 else [1e3, 0.]]:
			var q := Vector2.from_angle(a + (PI / 4. if x[0] == 6.6 else 0.)) * float(x[0]); var d: float = p.distance_to(q); if d < x[1]: p = q + (p - q).normalized() * float(x[1])
	ort = Vector3(p.x, 1.7, p.y); schritt += tempo.length() * dt * .62; kamera.position = ort + Vector3(0, sin(schritt * PI) * .022 * minf(tempo.length() / 3., 1.) * float(Einst.w.bewegung), 0); kamera.rotation = Vector3(neig, gier, 0)
	_sieh(dt)
	if blick != null and blick.form == 0 and blick.da and (ort - blick.p).slide(Vector3.UP).dot(blick.n) < (.95 if not blick.k.begins_with("e") else 1.05) and Vector3(tempo.x, 0, tempo.y).dot(blick.n) < -1.2: betritt()      # einfach weitergehen
func _sieh(dt: float) -> void:
	var o := kamera.position; var v := -kamera.basis.z; blick = null; var nah := 1e9
	for b in bilder:
		var c: float = v.dot(b.n)
		if c < -.05:
			var t: float = (b.p - o).dot(b.n) / c
			if t > 0. and t < nah and t < (30. if b.form else 11.):
				var x: Vector3 = o + v * t - b.p; var hoch: Vector3 = Vector3.UP.slide(b.n).normalized() if b.form == 0 else Vector3.FORWARD; var seit := hoch.cross(b.n)
				if absf(x.dot(hoch)) < b.h * .5 + .2 and absf(x.dot(seit)) < b.b * .5 + .2: blick = b; nah = t
		if b.da and b.gemalt < 1. and t_auf > .6 and (b.p - o).normalized().dot(v) > .80 and (b.p - o).length() < 14.: b.gemalt = minf(b.gemalt + dt / 3.2, 1.); b.m.set_shader_parameter("gemalt", b.gemalt); if b.gemalt >= 1.: Einst.gemalt[b.k] = true
		if b.form == 2: b.m.set_shader_parameter("leucht", 1. + .25 * sin(t_auf * .9))
	_schrift(dt)
func _schrift(dt: float) -> void:
	var a := ""; var c := ""; var h := ""
	if blick != null:
		var k: String = blick.k; var w := int(k.substr(1)) if k.length() == 2 else -1
		if k.begins_with("e"):
			a = Texte.t("g_eigen") if blick.da else Texte.t("g_leer"); c = (Texte.t("titel")[int(blick.a.w)] if int(blick.a.w) < 8 else "") if blick.da else Texte.t("g_leer2_f" if welt.finger.an else "g_leer2")
		elif blick.da: a = Texte.t({"w": "titel", "b": "bau", "t": "tier"}[k[0]])[w] if w >= 0 else Texte.t("planet" if k == "oben" else "herz"); c = Texte.t("stile")[w + 1 if w >= 0 else 9 if k == "oben" else 10]
		else: a = Texte.t("unbekannt"); c = Texte.t("g_geh") % Texte.t("namen")[w].capitalize() if w >= 0 else Texte.t("tipp2") if k == "oben" else Texte.t("tipp3_f") if welt.finger.an else Texte.t("tipp3") % Texte.tief()
		if blick.da: h = Texte.t("g_hinein_f" if welt.finger.an else "g_hinein")
	elif t_auf < 7.: a = Texte.t("m_gal"); c = Texte.t("g_zahl") % [bilder.filter(func(b): return b.da and not b.k.begins_with("e")).size(), Einst.ALLE]; h = Texte.t("g_zurueck_f" if welt.finger.an else "g_zurueck")
	var neu := a != ""
	for x in [[gross, a], [klein, c], [hinweis, h]]:
		if neu: x[0].text = x[1]
		x[0].modulate.a = move_toward(x[0].modulate.a, (1. if x[0] == gross else .85) if neu else 0., dt * 5.)
	get_node("Grund").modulate.a = gross.modulate.a * 1.6
func _gang(dt: float) -> void:                     # in das Bild hinein, bis es den Schirm fuellt
	hinein.t += dt / 1.25; var b = hinein.b; var f := ease(clampf(hinein.t, 0., 1.), -2.4); var bs := get_viewport().get_visible_rect().size; var asp := bs.x / bs.y; var ta := tan(deg_to_rad(kamera.fov) * .5); var hb: float = b.h if b.form == 0 else b.h * .62
	var d := minf(hb * .5 / ta, hb * 1.5 * .5 / (ta * asp)); var ziel: Vector3 = b.p + b.n * d; var q := Basis.looking_at(-b.n, Vector3.UP if b.form == 0 else Vector3(0, 0, -1)).get_rotation_quaternion()
	kamera.position = hinein.von.lerp(ziel, f); kamera.quaternion = hinein.q.slerp(q, minf(f * 1.4, 1.))
	for x in [gross, klein, hinweis, get_node("Grund")]: x.modulate.a = move_toward(x.modulate.a, 0., dt * 4.)
	if hinein.t >= 1.: _drin()
func _ton(dt: float) -> void:                      # im Saal ist es still, nur das leere Papier klingt nach
	for n in welt.toene: if n not in ["welle", "schritt", "fund"]: welt.toene[n].volume_db = lerpf(welt.toene[n].volume_db, -20. if n == "leer" else -60., 1. - exp(-dt * 2.))
