extends Control
# Eine Zeile im Atlas: eine Welt mit ihren Gemaelden. Entdecktes ist gemalt, der Rest Vorzeichnung. Maus, Finger, Tastatur und Controller.
signal gewaehlt                    # zur Welt reisen
signal bild_gewaehlt(k: String)    # genau an den Ort eines Gemaeldes
const B := 252.0
const H := 168.0
const X := 318.0
const ABSTAND := 24.0
var text := ""                     # Name der Welt
var unten := ""                    # darunter: Richtung
var reisen := ""
var punkt := Color(1, 1, 1)
var schrift: Font
var an := true
var bilder := []                   # {k, name, da, tex}
var wahl := 0
var _hell := 0.0
var _heb := []
var _ab := Vector2.INF             # hier wurde gedrueckt
var _flaechen := []

func _init() -> void:
	focus_mode = Control.FOCUS_ALL; mouse_filter = Control.MOUSE_FILTER_PASS; custom_minimum_size = Vector2(1120, H + 66.)
	mouse_entered.connect(func(): if an: grab_focus())
func _ready() -> void:
	accessibility_name = text; mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if an else Control.CURSOR_ARROW; if not an: focus_mode = Control.FOCUS_NONE
	for i in bilder.size():
		var t := TextureRect.new(); t.texture = bilder[i].tex; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.size = Vector2(B, H); t.position = Vector2(X + i * (B + ABSTAND), 8.); t.pivot_offset = t.size * .5; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/skizze.gdshader"); m.set_shader_parameter("bild", bilder[i].tex); m.set_shader_parameter("da", 1. if bilder[i].da else 0.); t.material = m; add_child(t); _flaechen.append(t); _heb.append(0.)
func _process(dt: float) -> void:
	_hell = move_toward(_hell, 1. if has_focus() else 0., dt * 7.)
	for i in _flaechen.size(): _heb[i] = move_toward(_heb[i], 1. if has_focus() and wahl == i and bilder[i].da else 0., dt * 7.); _flaechen[i].scale = Vector2.ONE * (1. + .035 * _heb[i]); _flaechen[i].material.set_shader_parameter("hell_", _heb[i])
	queue_redraw()
func _bei(x: float) -> int:            # welches Bild liegt unter der Maus
	return clampi(int(floor((x - X + ABSTAND * .5) / (B + ABSTAND))), 0, bilder.size() - 1) if x > X - ABSTAND else 0
func _los() -> void:
	if not an: return
	if wahl == 0: gewaehlt.emit()
	elif bilder[wahl].da: bild_gewaehlt.emit(bilder[wahl].k)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if an: wahl = _bei(e.position.x)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:      # erst beim Loslassen: wer mit dem Finger rollt, will nicht reisen
		if e.pressed: _ab = e.global_position
		else:
			if _ab.distance_to(e.global_position) < 14.: wahl = _bei(e.position.x); _los()
			_ab = Vector2.INF
	elif e.is_action_pressed("ui_left", true): wahl = maxi(wahl - 1, 0); accept_event()
	elif e.is_action_pressed("ui_right", true): wahl = mini(wahl + 1, bilder.size() - 1); accept_event()
	elif e.is_action_pressed("ui_accept"): _los(); accept_event()

func _draw() -> void:
	var c := Color(1, 1, 1, (.78 + .22 * _hell) if an else .42); var y := 62.
	draw_line(Vector2(0, y - 11. - 15. * _hell), Vector2(0, y - 11. + 15. * _hell), punkt, 4., true); draw_circle(Vector2(34., y - 11.), 8., punkt if an else Color(punkt, .35), true, -1., true)
	var g := 26; while g > 16 and schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > X - 72.: g -= 1
	draw_string(schrift, Vector2(56, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, g, c); draw_string(schrift, Vector2(56, y + 36.), unten, HORIZONTAL_ALIGNMENT_LEFT, X - 66., 22, Color(c, c.a * .62))
	if an: draw_string(schrift, Vector2(56, y + 92.), reisen, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(punkt.lerp(Color(1, 1, 1), .55), .35 + .65 * _hell))
	for i in bilder.size():
		var r := Rect2(X + i * (B + ABSTAND), 8., B, H).grow(2. + _heb[i] * 5.); draw_rect(r, Color(.86, .68, .32, .28 + .72 * _heb[i]) if bilder[i].da else Color(1, 1, 1, .12), false, 1.5 + 1.5 * _heb[i], true)
		draw_string(schrift, Vector2(X + i * (B + ABSTAND), H + 40.), bilder[i].name, HORIZONTAL_ALIGNMENT_CENTER, B, 21, Color(1, 1, 1, .62 + .38 * _heb[i]) if bilder[i].da else Color(1, 1, 1, .36))
