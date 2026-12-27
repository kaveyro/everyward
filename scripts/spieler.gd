extends Node3D
# Gehen, springen, fliegen, tauchen. Wohin du dich bewegst, das wird die Welt.
const Texte := preload("res://scripts/texte.gd")
var welt: Node3D
var web := OS.has_feature("web")
var gefangen := false              # Browser: Esc gibt die Maus frei, ohne dass eine Taste ankommt
var kamera: Camera3D
var tempo := Vector3.ZERO
var gier := 0.0
var neig := 0.03
var fliegt := false
var am_boden := true
var ladung := Vector2.ZERO         # gesammelte Richtung
var wahl := -1                     # Richtung, die gerade eindeutig ist, und wie lange schon
var wahl_t := 0.0
var tauch := 0.0                   # wie lange schon nach unten gedrueckt
var gleissen := 0.0
var ausbruch := 0.0
var schritt := 0.0
var sprung_t := -9.0
var ruck := 0.0
var zeit := 0.0
var roll := 0.0
var auto = null                    # Rundflug: {richtung, hoch, boost, gier, neig}
const AUGE := 1.7

func _ready() -> void:
	kamera = Camera3D.new(); kamera.near = .08; kamera.far = 5000.; kamera.fov = 74.; add_child(kamera); kamera.current = true
	position = Vector3(0, welt.hoehe(Vector2.ZERO) + AUGE, 0)
	if not web and DisplayServer.get_name() != "headless" and not OS.has_feature("movie"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var t := {"vor": [KEY_W, KEY_UP], "zur": [KEY_S, KEY_DOWN], "li": [KEY_A, KEY_LEFT], "re": [KEY_D, KEY_RIGHT], "hoch": [KEY_SPACE], "tief": [KEY_CTRL, KEY_C], "schnell": [KEY_SHIFT], "flug": [KEY_F], "film": [KEY_T], "hilfe": [KEY_H], "bild": [KEY_F12], "voll": [KEY_F11], "pause": [KEY_ESCAPE], "stufe": [KEY_G], "sprache": [KEY_L]}
	if web: t.tief = [KEY_C, KEY_Q]; t.voll = []; t.bild = []      # Strg+W schloesse den Tab, F11 und F12 gehoeren dem Browser
	var b := {"hoch": [JOY_BUTTON_A], "tief": [JOY_BUTTON_B], "schnell": [JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_SHOULDER], "flug": [JOY_BUTTON_Y], "film": [JOY_BUTTON_BACK], "hilfe": [JOY_BUTTON_DPAD_UP], "pause": [JOY_BUTTON_START]}
	var x := {"vor": [JOY_AXIS_LEFT_Y, -1], "zur": [JOY_AXIS_LEFT_Y, 1], "li": [JOY_AXIS_LEFT_X, -1], "re": [JOY_AXIS_LEFT_X, 1], "hoch": [JOY_AXIS_TRIGGER_RIGHT, 1], "tief": [JOY_AXIS_TRIGGER_LEFT, 1], "bli": [JOY_AXIS_RIGHT_X, -1], "bre": [JOY_AXIS_RIGHT_X, 1], "bho": [JOY_AXIS_RIGHT_Y, -1], "bti": [JOY_AXIS_RIGHT_Y, 1]}
	for d in [t, b, x]:
		for n in d:
			if not InputMap.has_action(n): InputMap.add_action(n, .18)
			if d == x: var e := InputEventJoypadMotion.new(); e.axis = d[n][0]; e.axis_value = d[n][1]; InputMap.action_add_event(n, e)
			else:
				for c in d[n]:
					if d == t: var e := InputEventKey.new(); e.physical_keycode = c; InputMap.action_add_event(n, e)
					else: var e := InputEventJoypadButton.new(); e.button_index = c; InputMap.action_add_event(n, e)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or web and e.button_mask & MOUSE_BUTTON_MASK_LEFT) and auto == null: gier -= e.relative.x * .0021; neig = clampf(neig - e.relative.y * .0021, -1.5, 1.5)
	if e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; welt.hud.pause(false)
	if e.is_action_pressed("pause"):
		if auto != null: welt.film.stopp()
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; welt.hud.pause(true)
		else: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; welt.hud.pause(false)
	if e.is_action_pressed("film"): if auto == null: welt.film.start() 
	if e.is_action_pressed("hilfe"): welt.hud.hilfe()
	if e.is_action_pressed("stufe"): welt.setze_stufe((welt.stufe + 1) % 3); welt.selbst = false; welt.hud.melde(Texte.t("stufe")[welt.stufe])
	if e.is_action_pressed("sprache"): welt.hud.wechsle_sprache()
	if e.is_action_pressed("voll"): get_window().mode = Window.MODE_WINDOWED if get_window().mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if e.is_action_pressed("bild"): _bild()
	if auto != null: return
	if e.is_action_pressed("flug"): fliegt = not fliegt; if fliegt: tempo.y = maxf(tempo.y, 7.)
	if e.is_action_pressed("hoch") and not e.is_echo():
		if not fliegt:
			if am_boden: tempo.y = 8.5; am_boden = false
			else: fliegt = true; tempo.y = 9.
		sprung_t = zeit

func _bild() -> void:
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path("res://bilder")); get_viewport().get_texture().get_image().save_png("res://bilder/%s.png" % Time.get_datetime_string_from_system().replace(":", "-"))

func stoss() -> void: ruck = 1.

func _process(dt: float) -> void:
	dt = minf(dt, .1); zeit += dt
	if web:
		var jetzt_gefangen := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		if welt.meldet: JavaScriptBridge.eval("window.LAGE=%s" % JSON.stringify({x = position.x, y = position.y, z = position.z, gier = gier, neig = neig, fliegt = fliegt, jetzt = welt.jetzt, kosmos = welt.kosmos, innen = welt.innen, stufe = welt.stufe, sprache = Texte.sprache, film = auto != null, maus = jetzt_gefangen, hilfe = welt.hud.hilfet.visible}))
		if gefangen != jetzt_gefangen: gefangen = jetzt_gefangen; if auto == null: welt.hud.pause(not gefangen)
	var ein := Input.get_vector("li", "re", "vor", "zur"); var hoch := Input.get_action_strength("hoch") - Input.get_action_strength("tief"); var schnell := 1. if Input.is_action_pressed("schnell") else 0.
	var bl := Input.get_vector("bli", "bre", "bho", "bti"); gier -= bl.x * absf(bl.x) * dt * 3.; neig = clampf(neig - bl.y * absf(bl.y) * dt * 2.2, -1.5, 1.5)
	# Browser duerfen die Mauserfassung verweigern: dort haelt nur die Pause an, und Ziehen dreht den Blick
	if (welt.hud.pausiert if web else Input.mouse_mode != Input.MOUSE_MODE_CAPTURED) and auto == null and Input.get_connected_joypads().is_empty(): ein = Vector2.ZERO
	if auto != null: ein = auto.richtung; hoch = auto.hoch; schnell = auto.boost; gier = auto.gier; neig = auto.neig; if auto.flug and not fliegt: fliegt = true; am_boden = false
	var bas := Basis(Vector3.UP, gier); var y := position.y; var g: float = welt.grund(position) + AUGE; var ziel: Vector3
	if fliegt:
		var blick := bas if auto != null and auto.get("flach", false) else bas * Basis(Vector3.RIGHT, neig); ziel = (blick * Vector3(ein.x, 0, ein.y)).limit_length(1.)
		var v := lerpf(24., 95., schnell) * (1. + .5 * smoothstep(200., 600., y)) * (.55 if welt.innen else 1.); ziel = ziel * v + Vector3.UP * hoch * lerpf(18., 62., schnell); tempo = tempo.lerp(ziel, 1. - exp(-dt * 2.6))
	else:
		ziel = bas * Vector3(ein.x, 0, ein.y) * lerpf(6.2, 15., schnell); var a := 1. - exp(-dt * (9. if am_boden else 1.8)); tempo.x = lerpf(tempo.x, ziel.x, a); tempo.z = lerpf(tempo.z, ziel.z, a); tempo.y -= 19. * dt
	# Hohlwelt: hinein durch den Boden, hinaus durch die Sonne
	if hoch < -.5 and y < g + 1.5 and not welt.innen: tauch += dt
	else: tauch = maxf(tauch - dt * 2., 0.)
	if tauch > .9: tauch = 0.; welt.innen = true; fliegt = true; tempo.y = 16.; ruck = 1.4; welt.toene.welle.pitch_scale = .5; welt.toene.welle.play(); welt.hud.ansage(Texte.t("innen")[0], Texte.t("innen")[1], Color(1., .8, .5), Texte.t("innen")[2])
	if welt.innen and welt.innen_wert > .9:
		gleissen = lerpf(gleissen, smoothstep(150., 252., y) ** 3. * .7, 1. - exp(-dt * 6.))
		if y > 250.: welt.innen = false; ausbruch = 4.2; ruck = 2.; gleissen = 1.; welt.toene.welle.pitch_scale = .62; welt.toene.welle.play(); welt.hud.ansage(Texte.t("oben")[0], Texte.t("oben")[1], Color(.75, .8, 1.), "")
	else: gleissen = move_toward(gleissen, 0., dt * .55)
	if ausbruch > 0.: ausbruch -= dt; tempo.y = lerpf(tempo.y, 118., 1. - exp(-dt * 3.)); tempo.x *= .98; tempo.z *= .98
	tempo.y = minf(tempo.y, (930. - y) * 1.2 if y > 800. else 1e9)
	var p: Vector3 = position + tempo * dt; p = welt.schieb(p); g = welt.grund(p) + AUGE; var stand := am_boden
	if p.y <= g + (.35 if am_boden and tempo.y <= 0.1 and not fliegt else 0.):
		if p.y < g - 2.5 and not am_boden: p.y = lerpf(p.y, g, 1. - exp(-dt * 14.))
		else: p.y = lerpf(p.y, g, 1. - exp(-dt * 18.)) if absf(p.y - g) < 1.2 else g; p.y = maxf(p.y, g - .5)      # auch wenn das Land schnell steigt
		if not stand: ruck = maxf(ruck, clampf(-tempo.y * .03, 0., .6)); _tritt(p)
		if fliegt and hoch <= 0.1 and ziel.y < .5 and tempo.length() < 34.: fliegt = false
		if fliegt: p.y = maxf(p.y, g); tempo.y = maxf(tempo.y, 0.)
		else: tempo.y = 0.; am_boden = true
	else: am_boden = false
	position = p; _richtung(dt)
	var hv := Vector2(tempo.x, tempo.z).length()
	if am_boden and hv > 1.: schritt += dt * hv * .19; if schritt > 1.: schritt -= 1.; _tritt(p)
	ruck = maxf(ruck - dt * 1.6, 0.); var w := sin(schritt * PI) if am_boden else 0.
	roll = lerpf(roll, clampf(-(bas.inverse() * tempo).x * .0035, -.16, .16) if fliegt else 0., 1. - exp(-dt * 3.))
	kamera.position = Vector3(0, w * .055 * minf(hv / 6., 1.), 0); kamera.rotation = Vector3(neig + sin(zeit * 31.) * ruck * ruck * .006, gier, roll + sin(zeit * 27. + 1.) * ruck * ruck * .005)
	kamera.fov = lerpf(kamera.fov, 74. + clampf(tempo.length() * .16, 0., 19.) + ruck * 3., 1. - exp(-dt * 4.))

func _tritt(p: Vector3) -> void:
	welt.m_wasser.set_shader_parameter("tritt", Vector4(p.x, p.z, Time.get_ticks_msec() * .001 if not OS.has_feature("movie") else welt.zeit, 0)); welt.toene.schritt.pitch_scale = randf_range(.85, 1.15); welt.toene.schritt.play()

# Bewegung sammelt sich zu einer Himmelsrichtung. Ist sie eindeutig, antwortet die Welt.
func _richtung(dt: float) -> void:
	var v := Vector2(tempo.x, tempo.z); var s := v.length()
	if s > 1.2: ladung = ladung.lerp(v / s, 1. - exp(-dt * (1.5 + minf(s, 40.) * .02)))
	else: ladung = ladung.lerp(Vector2.ZERO, 1. - exp(-dt * .8))
	var best := 0; for i in 8: if ladung.dot(welt.RICHT[i]) > ladung.dot(welt.RICHT[best]): best = i
	var klar: bool = ladung.length() > .80 and ladung.normalized().dot(welt.RICHT[best]) > .955      # je 17 Grad, dazwischen bleibt alles, wie es ist
	wahl_t = wahl_t + dt if klar and best == wahl else 0.; wahl = best if klar else -1
	if wahl_t > .3 and best != welt.jetzt and (welt.wellen.is_empty() or welt.wellen[-1].t > 1.8): welt.rufe(best, Vector2(position.x, position.z))
