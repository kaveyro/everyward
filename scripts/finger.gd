extends CanvasLayer
# Bedienung mit den Fingern: links entsteht unter dem Daumen ein Stick, rechts wischen zum Umsehen, dazu wenige Knoepfe.
# Der Stick drueckt dieselben Aktionen wie Tastatur und Controller, darum braucht sonst nichts davon zu wissen.
const Einst := preload("res://scripts/einstellungen.gd")
const WEG := 130.                  # so weit ist voller Ausschlag, weiter draussen laeuft man schneller
var welt: Node3D
var an := false
var feld: Control
var stick := -1
var mitte := Vector2.ZERO
var zug := Vector2.ZERO
var blick := -1
var zuletzt := -9999               # letzte Beruehrung: Browser schicken danach noch kuenstliche Mausbewegungen
var knopf := {}                    # Finger -> Knopf

func _ready() -> void:
	layer = 5; process_mode = Node.PROCESS_MODE_ALWAYS; feld = Control.new(); feld.set_anchors_preset(Control.PRESET_FULL_RECT); feld.mouse_filter = Control.MOUSE_FILTER_IGNORE; feld.draw.connect(_mal); add_child(feld)
	if "finger" in OS.get_cmdline_user_args(): _ein()

func _ein() -> void: an = true; welt.hud.fuer_finger()

func _orte() -> Dictionary:        # Name -> [Mitte, Radius]
	var g := feld.size; var d := {"menue": [Vector2(g.x - 130., 110.), 58.], "hoch": [Vector2(g.x - 190., g.y - 370.), 84.], "tief": [Vector2(g.x - 190., g.y - 170.), 84.]}
	if welt.galerie.an:
		d.erase("hoch"); d.erase("tief")
		if welt.galerie.blick != null and welt.galerie.blick.da: d["bild"] = [Vector2(g.x - 230., g.y - 230.), 96.]
	elif welt.menue.foto: d["bild"] = [Vector2(g.x - 420., g.y - 190.), 96.]
	return d

func _input(e: InputEvent) -> void:
	if e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION and an and e is InputEventMouseMotion and e.relative.length() > 2. and stick < 0 and blick < 0 and knopf.is_empty() and Time.get_ticks_msec() - zuletzt > 1500: _los(); an = false; return      # Geraet mit Maus und Touch
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	zuletzt = Time.get_ticks_msec(); if not an: _ein()
	if welt.hud.wartet: return
	if welt.menue.offen or welt.film.an: _los(); return      # dort genuegt der Fingerdruck als Mausklick
	if e is InputEventScreenTouch:
		if not e.pressed: _hebe(e.index); return
		for n in _orte():
			var o: Array = _orte()[n]
			if e.position.distance_to(o[0]) < o[1] * 1.25: knopf[e.index] = n; _druck(n, true); return
		if e.position.x < feld.size.x * .45 and stick < 0: stick = e.index; mitte = e.position; zug = Vector2.ZERO
		elif blick < 0: blick = e.index
	elif e.index == stick: zug = (e.position - mitte) / WEG; _stick()
	elif e.index == blick:
		var r: Vector2 = e.relative * .0034 * Einst.w.maus; if Einst.w.umkehr: r.y = -r.y
		if welt.galerie.an: welt.galerie.schau(r)
		elif welt.menue.foto: welt.menue.f_gier -= r.x * welt.menue.f_sicht / 74.; welt.menue.f_neig = clampf(welt.menue.f_neig - r.y * welt.menue.f_sicht / 74., -1.55, 1.55)
		else: welt.spieler.gier -= r.x; welt.spieler.neig = clampf(welt.spieler.neig - r.y, -1.5, 1.5)

func _hebe(i: int) -> void:
	if knopf.has(i): var n: String = knopf[i]; knopf.erase(i); _druck(n, false)
	if i == stick: stick = -1; zug = Vector2.ZERO; _stick()
	if i == blick: blick = -1
func _los() -> void:
	for i in knopf.keys(): _hebe(i)
	if stick >= 0: _hebe(stick)
	blick = -1

func _stick() -> void:
	var z := zug.limit_length(1.); if z.length() < .16: z = Vector2.ZERO
	for x in [["re", z.x], ["li", -z.x], ["zur", z.y], ["vor", -z.y]]:
		if x[1] > 0.: Input.action_press(x[0], x[1])
		else: Input.action_release(x[0])
	if zug.length() > 1.45: Input.action_press("schnell")
	else: Input.action_release("schnell")

func _druck(n: String, ab: bool) -> void:
	if n == "menue":
		if ab: welt.menue.finger_menue()
	elif n == "bild":
		if ab and welt.galerie.an: welt.galerie.betritt()
		elif ab: welt.menue.bild()
	elif not ab: Input.action_release(n)
	else:
		Input.action_press(n); if not welt.menue.foto: var a := InputEventAction.new(); a.action = n; a.pressed = true; a.strength = 1.; welt.spieler._unhandled_input(a)      # springen, abheben

func _process(_dt: float) -> void:
	feld.visible = an and not welt.menue.offen and not welt.film.an and not welt.hud.wartet and not welt.menue.f_weg; if feld.visible: feld.queue_redraw()

func _mal() -> void:
	var w := Color(1, 1, 1, .85); var o := _orte()
	for n in o:
		var c: Vector2 = o[n][0]; var r: float = o[n][1]; var ab: bool = n in knopf.values(); feld.draw_circle(c, r, Color(.05, .06, .11, .55 if ab else .30), true, -1., true); feld.draw_arc(c, r, 0., TAU, 64, Color(1, 1, 1, .9 if ab else .5), 3., true); var s := r * .38
		if n == "hoch": feld.draw_polyline([c + Vector2(-s, s * .4), c + Vector2(0, -s * .6), c + Vector2(s, s * .4)], w, 7., true)
		elif n == "tief": feld.draw_polyline([c + Vector2(-s, -s * .4), c + Vector2(0, s * .6), c + Vector2(s, -s * .4)], w, 7., true)
		elif n == "bild": feld.draw_circle(c, r * .62, w, true, -1., true)
		elif welt.menue.foto or welt.galerie.an: feld.draw_line(c - Vector2(s, s) * .8, c + Vector2(s, s) * .8, w, 6., true); feld.draw_line(c + Vector2(-s, s) * .8, c + Vector2(s, -s) * .8, w, 6., true)
		else: for k in [-1., 0., 1.]: feld.draw_line(c + Vector2(-s, k * s * .75), c + Vector2(s, k * s * .75), w, 5., true)
	if stick >= 0:
		feld.draw_arc(mitte, WEG, 0., TAU, 72, Color(1, 1, 1, .45), 3., true); feld.draw_circle(mitte + zug.limit_length(1.45) * WEG, 54., Color(1, 1, 1, .8 if zug.length() > 1.45 else .5), true, -1., true)
	elif welt.menue.foto or welt.galerie.an or welt.zeit < 25.:      # am Anfang zeigen, wo der Daumen hingehoert
		var c := Vector2(300., feld.size.y - 270.); feld.draw_arc(c, WEG, 0., TAU, 72, Color(1, 1, 1, .28), 3., true); feld.draw_circle(c, 54., Color(1, 1, 1, .22), true, -1., true)
