extends Control
# Eine Menuezeile: Text links, rechts ein Wert, ein Regler oder Spalten. Mit Maus, Tastatur und Controller gleich bedienbar.
signal gewaehlt                    # Klick, Eingabetaste, A
signal schritt(r: int)             # links -1, rechts +1
signal gesetzt(f: float)           # Regler mit der Maus gezogen, 0..1
var text := ""
var wert := Callable()             # liefert den Text rechts
var regler := Callable()           # liefert 0..1
var spalten := []                  # [x, Text, Deckkraft]
var punkt := Color(0, 0, 0, 0)
var farbe := Color(1, 1, 1)        # Marke der gewaehlten Zeile
var schrift: Font
var g := 34
var an := true
var aktiv := false                 # Seite dieser Zeile ist offen
const REGLER := 260.0
var _zieht := false
var _hell := 0.0

func _init() -> void: focus_mode = Control.FOCUS_ALL; mouse_filter = Control.MOUSE_FILTER_STOP; mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; mouse_entered.connect(func(): grab_focus())
func _ready() -> void: accessibility_name = text
func _process(dt: float) -> void: _hell = move_toward(_hell, 1. if has_focus() else .45 if aktiv else 0., dt * 7.); queue_redraw()
func _gui_input(e: InputEvent) -> void:
	var stellt := wert.is_valid() or regler.is_valid()
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var auf_regler: bool = regler.is_valid() and e.position.x > size.x - REGLER - 130.
		if not e.pressed:
			if _zieht: _zieht = false; schritt.emit(0)      # losgelassen: sichern
		elif auf_regler: _zieht = true; _setze(e.position.x)
		elif stellt: schritt.emit(-1 if e.position.x > size.x - 330. and e.position.x < size.x - 250. else 0 if regler.is_valid() else 1)
		else: gewaehlt.emit()
		accept_event()
	elif e is InputEventMouseMotion and _zieht: _setze(e.position.x); accept_event()
	elif stellt and e.is_action_pressed("ui_left", true): schritt.emit(-1); accept_event()
	elif stellt and (e.is_action_pressed("ui_right", true) or e.is_action_pressed("ui_accept") and not regler.is_valid()): schritt.emit(1); accept_event()
	elif e.is_action_pressed("ui_accept"): gewaehlt.emit(); accept_event()
func _setze(x: float) -> void: gesetzt.emit(clampf((x - (size.x - REGLER - 110.)) / REGLER, 0., 1.))

func _draw() -> void:
	var m := size.y * .5; var y := m + g * .34; var c := Color(1, 1, 1, (.74 + .26 * _hell) if an else .42); var ein := 22. * _hell
	draw_line(Vector2(0, m - 15. * _hell), Vector2(0, m + 15. * _hell), farbe, 4., true)
	if punkt.a > 0.: draw_circle(Vector2(34 + ein, m), 8., punkt if an else Color(punkt, .35), true, -1., true); ein += 34.
	draw_string(schrift, Vector2(ein + (22. if punkt.a > 0. else 0.), y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, g, c)
	for s in spalten: draw_string(schrift, Vector2(s[0], y), s[1], HORIZONTAL_ALIGNMENT_LEFT, -1, g - 4, Color(c, c.a * s[2]))
	if regler.is_valid():
		var f: float = regler.call(); var x := size.x - REGLER - 110.
		draw_line(Vector2(x, m), Vector2(x + REGLER, m), Color(1, 1, 1, .28), 3., true); draw_line(Vector2(x, m), Vector2(x + REGLER * f, m), farbe, 4., true); draw_circle(Vector2(x + REGLER * f, m), 8. + 3. * _hell, Color(1, 1, 1), true, -1., true)
		draw_string(schrift, Vector2(size.x - 90., y), wert.call(), HORIZONTAL_ALIGNMENT_RIGHT, 90., g - 6, c)
	elif wert.is_valid():
		draw_string(schrift, Vector2(size.x - 260., y), wert.call(), HORIZONTAL_ALIGNMENT_CENTER, 220., g - 4, c)
		for r: float in [-1., 1.]: var x: float = size.x - 150. + r * 135.; draw_polyline([Vector2(x - r * 5., m - 9.), Vector2(x + r * 5., m), Vector2(x - r * 5., m + 9.)], Color(1, 1, 1, .4 + .6 * _hell), 2.5, true)
