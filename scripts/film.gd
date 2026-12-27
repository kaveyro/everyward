extends Node
# Rundflug durch alles. Zwei Arten von Abschnitten:
#  {zu, h, v, n}                Ziel (x, z) anfliegen, h Meter ueber Grund, v m/s, n Neigung des Blicks. Endet am Ziel.
#  {t, b, n, vor, hoch, v}      t Sekunden Blick nach b (Grad ab Nord), n Neigung, Schub vor/hoch, v Schnelligkeit 0..1
const Texte := preload("res://scripts/texte.gd")
var welt: Node3D
var i := 0
var t := 0.0
var an := false
var blick := 0.0
var neig := 0.0
var vor := 0.0
var hoch := 0.0
var schnell := 0.0
var bis := 999
const PLAN := [
	{"t": 5.0, "b": 0, "n": -2, "vor": 0, "hoch": 0, "v": 0, "fuss": true}, {"t": 7.5, "b": 0, "n": 5, "vor": 1, "hoch": 0, "v": 0, "fuss": true},
	{"zu": Vector2(6, -150), "h": 17, "v": 24, "n": 4}, {"zu": Vector2(0, -262), "h": 7, "v": 21, "n": 5}, {"zu": Vector2(0, -450), "h": 10, "v": 26, "n": 10},
	{"zu": Vector2(82, -532), "h": 20, "v": 27, "n": 4}, {"zu": Vector2(222, -596), "h": 23, "v": 23, "n": 5}, {"zu": Vector2(330, -770), "h": 24, "v": 40, "n": 4},
	{"zu": Vector2(505, -745), "h": 18, "v": 36, "n": 5}, {"zu": Vector2(650, -712), "h": 24, "v": 33, "n": 5}, {"zu": Vector2(850, -770), "h": 24, "v": 46, "n": 3},
	{"zu": Vector2(965, -640), "h": 14, "v": 34, "n": 7}, {"zu": Vector2(1066, -545), "h": 27, "v": 25, "n": 8}, {"zu": Vector2(1190, -420), "h": 20, "v": 40, "n": 3},
	{"zu": Vector2(1219, -262), "h": 34, "v": 36, "n": 2}, {"zu": Vector2(1219, -130), "h": 36, "v": 33, "n": 0}, {"zu": Vector2(1190, 45), "h": 34, "v": 42, "n": 0},
	{"zu": Vector2(1080, 150), "h": 20, "v": 31, "n": 7}, {"zu": Vector2(1012, 218), "h": 5, "v": 24, "n": 12, "nah": 14}, {"zu": Vector2(952, 278), "h": 5, "v": 21, "n": 9, "nah": 14}, {"zu": Vector2(820, 420), "h": 24, "v": 40, "n": 5},
	{"zu": Vector2(765, 424), "h": 34, "v": 30, "n": -3}, {"zu": Vector2(612, 487), "h": 42, "v": 25, "n": -7, "nah": 18}, {"zu": Vector2(430, 448), "h": 32, "v": 31, "n": 0},
	{"zu": Vector2(325, 325), "h": 13, "v": 27, "n": 9}, {"zu": Vector2(218, 268), "h": 46, "v": 25, "n": -3}, {"zu": Vector2(60, 60), "h": 12, "v": 36, "n": 12},
	{"t": 5, "b": 315, "n": -20, "vor": .3, "hoch": 1, "v": .8}, {"t": 6, "b": 330, "n": -58, "vor": .1, "hoch": .72, "v": 1.}, {"t": 7, "b": 360, "n": -77, "vor": 0, "hoch": .1, "v": .8, "zieh": Vector2(0, -1)}, {"t": 7, "b": 390, "n": -79, "vor": 0, "hoch": 0, "v": .8, "zieh": Vector2(.7071, .7071)},
	{"t": 6.5, "b": 420, "n": -62, "vor": 0, "hoch": -1.25, "v": 1.}, {"t": 5., "b": 450, "n": -12, "vor": .1, "hoch": -1, "v": .5}, {"t": 4.5, "b": 450, "n": 10, "vor": 0, "hoch": -1, "v": 0}, {"t": 8, "b": 452, "n": 28, "vor": 0, "hoch": .25, "v": 0}, {"t": 7, "b": 500, "n": 32, "vor": .5, "hoch": .45, "v": 0},
	{"t": 13, "b": 540, "n": 66, "vor": .25, "hoch": 1, "v": .12, "bis_aussen": true}, {"t": 7, "b": 560, "n": -40, "vor": 0, "hoch": 0, "v": 0}, {"t": 11, "b": 600, "n": -80, "vor": 0, "hoch": 0, "v": .3, "zieh": Vector2(-.7071, -.7071), "ende": true}]

func start() -> void: an = true; i = 0; t = 0.; blick = -welt.spieler.gier; neig = welt.spieler.neig; vor = 0.; welt.hud.aus = true; if not OS.has_feature("movie"): welt.hud.melde(Texte.t("rundtipp"), 6.)
func ab(n: int) -> void:            # fuer Aufnahmen: mitten im Rundflug anfangen
	start(); i = n; var z := Vector2.ZERO; var r := Vector2(0, -1)
	for k in n: if PLAN[k].has("zu"): r = (PLAN[k].zu - z).normalized(); z = PLAN[k].zu
	var s = welt.spieler; s.position = Vector3(z.x, welt.hoehe(z) + 20., z.y); blick = atan2(r.x, -r.y); s.fliegt = true
	var w := 0; for k in 8: if r.dot(welt.RICHT[k]) > r.dot(welt.RICHT[w]): w = k
	welt.grundw = w; welt.jetzt = w; welt.stimm = welt._eins(w); welt.stimm2 = welt._eins(w - 4); welt.h_neu = welt._eins(w); welt.h_neu2 = welt._eins(w - 4); welt.gesehen_alle()
func stopp() -> void: an = false; welt.spieler.auto = null; welt.hud.aus = false

func _process(dt: float) -> void:
	if not an: return
	var a = PLAN[i]; var s = welt.spieler; t += dt; var p := Vector2(s.position.x, s.position.z); var fertig := false; var zb := blick; var zn := deg_to_rad(a.n); var zv := 0.; var zh := 0.; var zs := 0.; var traege := 1.1
	var zug = null
	if a.has("zu"):
		var d: Vector2 = a.zu - p; zb = atan2(d.x, -d.y); fertig = d.length() < a.get("nah", 28.) or t > 40.; var f: float = a.v
		zs = clampf((f - 24.) / 71., 0., 1.); zv = minf(f / 24., 1.); traege = 1.5
		var h := 0.; for q in [.0, .5, 1.1, 1.8]: h = maxf(h, maxf(welt.hoehe(p + Vector2(s.tempo.x, s.tempo.z) * q), 0.))
		zh = clampf((h + a.h - s.position.y) * .15, -1.5, 2.2) - zv * sin(neig) * lerpf(24., 95., zs) / lerpf(18., 62., zs)
	else:
		zb = deg_to_rad(a.b); fertig = t > a.t or (a.has("bis_aussen") and s.ausbruch > 0.); zv = a.vor; zh = a.hoch; zs = a.v
		if a.has("zieh"): zug = a.zieh
		if a.has("ende") and t < dt * 1.5: welt.hud.ansage(Texte.t("name"), Texte.t("motto"), Color(1, 1, 1), "", 10.)
	var k := 1. - exp(-dt * traege); blick = lerp_angle(blick, zb, k); neig = lerpf(neig, zn, 1. - exp(-dt * .9)); vor = lerpf(vor, zv, 1. - exp(-dt * 1.4)); hoch = lerpf(hoch, zh, 1. - exp(-dt * 2.4)); schnell = lerpf(schnell, zs, 1. - exp(-dt * 1.2))
	var r := Vector2(0, -vor)
	if zug != null: r = zug.rotated(-blick) * minf(t * .4, .8)      # zieht in eine Himmelsrichtung, ohne dorthin zu blicken
	s.auto = {"richtung": r, "hoch": hoch, "boost": schnell, "gier": -blick, "neig": neig, "flug": not a.has("fuss"), "flach": zug != null}
	if fertig: i += 1; t = 0.
	if i >= PLAN.size() or i >= bis:
		stopp(); if OS.has_feature("movie"): get_tree().quit()
