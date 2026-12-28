extends Node3D
# Die acht grossen Momente: Kommt man an ein Bauwerk heran, antwortet es. Einmal je Ankunft, danach liegt wieder jeder Stein an seinem Platz.
# Wie sich die Teile bewegen, steht in shaders/moment.gdshaderinc. Hier: wann es losgeht, Licht, Ton, Tiere, Teilchen und die Fahrt auf dem Schiff.
const Texte := preload("res://scripts/texte.gd")
const Einst := preload("res://scripts/einstellungen.gd")
const DAUER := [22., 24., 25., 26., 24., 25., 27., 44.]
const NAH := 116.0                 # so nah muss man sein
const WEG := 260.0                 # und so weit fort, bis es noch einmal geschieht
const STOSS := [[[4.6, .7]], [[2., .3]], [[.6, .4], [2.4, .6], [4.4, 1.7]], [[3., .5]], [[2., .3]], [[2.6, .5]], [[.3, .7], [1.6, .8], [7.6, 1.6], [9., 1.1], [24.6, 1.]], [[.4, .5], [1.6, .7], [2.6, 1.5], [40.6, 1.1]]]      # wann der Boden bebt
var welt: Node3D
var w := -1                        # laeuft gerade
var t := 0.0
var ort := Vector2.ZERO
var war := {}                      # hat schon geantwortet: Welt -> Ort
var seite := 1.0
var hoch := 40.0
var blick := 0.0                   # Leviathan: zum Spieler
var lage_s := Transform3D.IDENTITY # Schiff gegen seine Ruhelage, in Achsen des Bauwerks
var an_bord := false
var gefahren := false              # diese Fahrt ist vorbei, erst wieder an Bord gehen
var steht := 0.0                   # so lange schon an Deck
var bord := 0.0                    # weich nachgefuehrt
var teilchen: MultiMeshInstance3D
var vorhang: MeshInstance3D
var voegel: MultiMeshInstance3D
var m_teil: ShaderMaterial
var m_vor: ShaderMaterial
var m_vogel: ShaderMaterial
var probe := []                    # Aufrufe zum Pruefen und Mitschneiden: moment=2-5 oder moment=alle

func _ready() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 11; var xf := []; var cu := []
	for i in 9000: xf.append(Transform3D.IDENTITY); cu.append(Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	m_teil = _stoff("moment"); teilchen = welt._mmi(QuadMesh.new(), xf, m_teil, cu); _dazu(teilchen)
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var A := 192; var B := 14      # Vorhang: zwei Mantelflaechen, x Umlauf, y Hoehe, z Lage
	for l in 2:
		for j in B + 1: for i in A + 1: v.append(Vector3(float(i) / A, float(j) / B, l))
	for l in 2:
		for j in B: for i in A: var a: int = l * (A + 1) * (B + 1) + j * (A + 1) + i; ix.append_array([a, a + 1, a + A + 1, a + 1, a + A + 2, a + A + 1])
	var F := []; F.resize(Mesh.ARRAY_MAX); F[Mesh.ARRAY_VERTEX] = v; F[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, F)
	m_vor = _stoff("momentvorhang"); vorhang = MeshInstance3D.new(); vorhang.mesh = m; vorhang.material_override = m_vor; vorhang.custom_aabb = welt.WEIT; _dazu(vorhang)
	m_vogel = _stoff("momentvogel"); voegel = welt._mmi(welt.netz("kranich"), _scheiben(), m_vogel); _dazu(voegel)
	for a in OS.get_cmdline_user_args(): if a.begins_with("moment="): probe = range(8) if a == "moment=alle" else Array(a.substr(7).split("-")).map(func(x): return int(x))

func _stoff(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); return m
func _dazu(n: GeometryInstance3D) -> void: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; add_child(n)
func _scheiben() -> Array:                          # Mitte und Farbe jeder Glasscheibe des Glasgartens: daraus wird je ein Kranich
	var A: Array = welt.netz("L4_0").surface_get_arrays(0); var P: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var G: PackedVector2Array = A[Mesh.ARRAY_TEX_UV2]; var C: PackedColorArray = A[Mesh.ARRAY_COLOR]; var c0: PackedFloat32Array = A[Mesh.ARRAY_CUSTOM0]; var X := {}
	for i in P.size():
		if G[i].y < 4.5 or G[i].y > 5.5 or absf(U[i].x - 2.) > .2: continue
		var k := Vector3i((Vector3(c0[i * 4], c0[i * 4 + 1], c0[i * 4 + 2]) * 8.).round())
		if not X.has(k): X[k] = [Vector3.ZERO, 0, C[i], U[i].y, Vector3(c0[i * 4], c0[i * 4 + 1], c0[i * 4 + 2])]
		X[k][0] += P[i]; X[k][1] += 1
	return X.values().map(func(x): return Transform3D(Basis(Vector3(x[2].r, x[2].g, x[2].b), x[4], Vector3(x[3], 0, 0)), x[0] / x[1]))      # kein Drehmass, sondern Gepaeck fuer den Shader

func stufe(an: float) -> void: teilchen.multimesh.visible_instance_count = int(teilchen.multimesh.instance_count * an)

# ------------------------------------------------------------------ Ablauf
func laeuft(i := -1) -> bool: return w >= 0 and (i < 0 or i == w)
func ab(i: int, c: Vector2) -> void:                # das Bauwerk der Welt i bei c antwortet
	halt(); w = i; t = 0.; ort = c; war[i] = c; blick = 0.; if i == 7: _kurs_waehlen()
	welt.toene["m%d" % i].play(); if not welt.film.an: welt.hud.melde(Texte.t("moment")[8 if i == 7 and steht > 0. else i], 5.)
	teilchen.visible = true; vorhang.visible = true; voegel.visible = i == 4; _melden()
func halt() -> void:                                # sofort in die Ruhelage
	if w < 0: return
	welt.toene["m%d" % w].stop(); w = -1; gefahren = gefahren or an_bord; an_bord = false; bord = 0.; lage_s = Transform3D.IDENTITY; teilchen.visible = false; vorhang.visible = false; voegel.visible = false; welt.herzlicht.omni_attenuation = .35; _melden()

func bereit(i: int, c: Vector2) -> bool:            # steht es schon? Wellen brauchen eine Weile, bis der letzte Stein sitzt
	if welt.gilt(c, i) < .99: return false
	if not welt.wellen.is_empty(): var q = welt.wellen[-1]; var e: float = c.distance_to(q.p); return q.w == i and q.r - e > 8.6 * (34. + .1 * e)
	return welt.grundw == i

func pflege(dt: float) -> void:
	if not probe.is_empty(): _probe()
	var s = welt.spieler; var p := Vector2(s.position.x, s.position.z)
	if w < 0:
		if welt.film.an or welt.kosmos > .4 or welt.innen or welt.jetzt == welt.LEER or not Einst.w.momente: return
		var i: int = welt.jetzt; var c: Vector2 = welt.naechstes(i); if c == Vector2.INF: return
		var d := c.distance_to(p); if war.has(i) and (war[i].distance_to(p) > WEG): war.erase(i)
		if i == 7 and _an_deck(s, c):                    # wer an Bord geht, sticht in See, auch wenn das Schiff eben erst zurueck ist
			steht += dt; if steht > 1. and not gefahren and bereit(i, c): ab(i, c)
			return
		steht = 0.; gefahren = false
		if d > NAH or war.has(i) and war[i].distance_to(c) < 1.: return
		var y: float = s.position.y - welt.hoehe(c); if y > 130.: return
		var bl: Vector3 = -s.kamera.global_basis.z; var hin := Vector3(c.x - p.x, clampf(30. - y, -200., 30.), c.y - p.y).normalized()
		if d > 40. and bl.dot(hin) < .55 or not bereit(i, c): return      # man soll es auch sehen
		ab(i, c); return
	var t0 := t; t += dt
	if t >= DAUER[w] or welt.gilt(ort, w) < .02 or welt.kosmos > .8: halt(); return
	var fern := clampf(1. - (ort.distance_to(p) - 60.) / 200., 0., 1.)
	for x in STOSS[w]: if t0 < x[0] and t >= x[0]: s.ruck = maxf(s.ruck, x[1] * fern)
	if w == 6: var z := (Vector2(p.x - ort.x, p.y - ort.y)).rotated(welt.DREH[6]) - Vector2(0, 21.2); blick = lerpf(blick, clampf(atan2(-z.x, -z.y), -.9, .9), 1. - exp(-dt * .8))
	if w == 3 and t < 3.: blick = wrapf(-Vector2(p.x - ort.x, p.y - ort.y).angle() + PI / 2., -PI / 2., PI / 2.)      # das Horn zeigt dem Ankommenden seine Breitseite
	if w == 7: _fahre(s); bord = move_toward(bord, 1. if an_bord else 0., dt * .8)
	var wl := -80. if fern <= 0. else linear_to_db(clampf(1.25 - ort.distance_to(p) / 330., .02, 1.)); welt.toene["m%d" % w].volume_db = wl - 1.
	_melden()

func _melden() -> void:
	var R := RenderingServer; R.global_shader_parameter_set("mom", Vector4(ort.x, ort.y, t, w)); var o := lage_s; var q := o.basis.get_rotation_quaternion()
	if w == 7: var c := Vector3(0, 15, -4); o.origin = o * c - c
	if w == 2: o.origin = Vector3(0, sonne_hoch(), 0)
	R.global_shader_parameter_set("mom_o", Vector4(o.origin.x, o.origin.y, o.origin.z, 0)); R.global_shader_parameter_set("mom_q", Vector4(q.x, q.y, q.z, q.w)); R.global_shader_parameter_set("mom_p", Vector4(blick, 0, 0, 0) if w == 6 or w == 3 else Vector4(seite, hoch, 0, 0))

static func s01(a: float, b: float, x: float) -> float: x = clampf((x - a) / (b - a), 0., 1.); return x * x * x * (x * (x * 6. - 15.) + 10.)
static func zeit4(a: float, b: float, c: float, d: float, x: float) -> float: return s01(a, b, x) - s01(c, d, x)
func sonne_hoch() -> float: return 60. * zeit4(4.4, 10.5, 17., 22.6, t)

# ------------------------------------------------------------------ Schiff
func fahrt(x: float) -> float: x = clampf((x - 3.) / 37., 0., 1.); return x - sin(TAU * x) / TAU
func kurs(x: float) -> Vector3: var f := fahrt(x); return Vector3(seite * 78. * (1. - cos(TAU * f)), hoch * smoothstep(0., .16, f) * smoothstep(1., .84, f), -78. * sin(TAU * f))
func _kurs_waehlen() -> void:                       # die Seite mit weniger Inseln im Weg, hoch genug ueber dem Land
	var best := -1e9; var wahl := 1.
	for si in [1., -1.]:
		seite = si; var frei := 1e9
		for k in 37:
			var g: Vector3 = kurs(3. + k); var z := ort + Vector2(g.x, g.z).rotated(-welt.DREH[7])
			for i in welt.schweber: var d: Vector2 = z - i.p; frei = minf(frei, Vector2(wrapf(d.x, -1024., 1024.), wrapf(d.y, -1024., 1024.)).length())
		if frei > best: best = frei; wahl = si
	seite = wahl; var o: float = welt.h4(ort.x, ort.y, true).w; hoch = 34.
	for k in range(6, 32): var g: Vector3 = kurs(3. + k); var z := ort + Vector2(g.x, g.z).rotated(-welt.DREH[7]); hoch = maxf(hoch, welt.h4(z.x, z.y, true).w - o + 16.)
	hoch = minf(hoch, 90.)
func _lage(x: float) -> Transform3D:
	var a := TAU * fahrt(x) * seite; var k := zeit4(2.6, 9., 33., 40.5, x); var ruhe := Basis(Vector3(0, 0, -1), .13) * Basis(Vector3(1, 0, 0), .20)
	var steig := clampf((kurs(x + .5).y - kurs(x - .5).y) * .018, -.22, .22); var ziel := Basis(Vector3(0, 0, -1), .20 * seite * sin(PI * fahrt(x)) + .03 * sin(x * .9)) * Basis(Vector3(1, 0, 0), steig + .025 * sin(x * .7)) * ruhe.inverse()
	var b := Basis(Vector3.UP, -a) * Basis(Quaternion.IDENTITY.slerp(ziel.get_rotation_quaternion(), k)); var c := Vector3(0, 15, -4); return Transform3D(b, c + kurs(x) + Vector3(0, 2.5 * sin(PI * s01(2.2, 6., x)), 0) - b * c)
func _an_deck(s, c: Vector2) -> bool: var p: Vector3 = s.position; return not s.fliegt and s.am_boden and Vector2(p.x, p.z).distance_squared_to(c) < 1600. and welt._deck((Vector2(p.x, p.z) - c).rotated(welt.DREH[7]), p.y - s.AUGE + .3 - welt.hoehe(c) + .1) > -90.
func _boden() -> float: return welt.hoehe(ort) - .1
func _zu(p: Vector3) -> Vector3: var q := (Vector2(p.x, p.z) - ort).rotated(welt.DREH[7]); return Vector3(q.x, p.y - _boden(), q.y)
func _von(v: Vector3) -> Vector3: var q := Vector2(v.x, v.z).rotated(-welt.DREH[7]) + ort; return Vector3(q.x, v.y + _boden(), q.y)
func _fahre(s) -> void:                             # Wer an Deck steht, faehrt mit
	var alt := lage_s; lage_s = _lage(t); var f: Vector3 = s.position - Vector3(0, s.AUGE, 0); var r := alt.affine_inverse() * _zu(f); var d: float = welt._deck(Vector2(r.x, r.z), r.y + .3); var war_an := an_bord
	an_bord = not s.fliegt and not welt.innen and d > -90. and r.y > d - 1.4 and r.y < d + 4.5
	if not an_bord: return
	var g := _von(lage_s * r) - f; s.position += g; var v0 := alt.basis * Vector3(0, 0, -1); var v1 := lage_s.basis * Vector3(0, 0, -1); var dr := wrapf(atan2(-v1.x, -v1.z) - atan2(-v0.x, -v0.z), -PI, PI); s.gier += dr; s.tempo = s.tempo.rotated(Vector3.UP, dr); if s.auto != null: s.auto.gier += dr
	if not war_an and t > 3.: s.ruck = maxf(s.ruck, .2)
func deck(p: Vector3) -> float:                     # Hoehe des Decks unter p in der Welt, -INF daneben
	var r := lage_s.affine_inverse() * _zu(p); var d: float = welt._deck(Vector2(r.x, r.z), r.y); return -INF if d < -90. else _von(lage_s * Vector3(r.x, d, r.z)).y
func _drauf(r: Vector3) -> bool: return welt._deck(Vector2(r.x + .35 * signf(r.x), r.z), r.y + 1.) > -90. and welt._deck(Vector2(r.x, r.z + .35 * signf(r.z + 4.)), r.y + 1.) > -90.      # eine Handbreit vor der Kante, sonst wirft einen das Schlingern hinaus
func reling(p: Vector3) -> Vector3:                 # waehrend der Fahrt faellt niemand ueber Bord, nur Abheben fuehrt hinaus
	if not an_bord or t < 2. or t > 41.: return p
	var r := lage_s.affine_inverse() * _zu(p - Vector3(0, 1.7, 0)); if _drauf(r): return p
	var l := Vector2(0, -4) - Vector2(r.x, r.z)
	for i in 24: r.x += l.x * .02; r.z += l.y * .02; if _drauf(r): break
	var z := _von(lage_s * r) + Vector3(0, 1.7, 0); return Vector3(z.x, p.y, z.z)

# ------------------------------------------------------------------ Licht und Tiere
func licht() -> void:                               # das Licht der Hohlwelt hat draussen nichts zu tun, es leuchtet hier
	if w < 0: return
	var y := 40.; var x := Vector3.ZERO; var f: Color = welt.FARBE[w]; var k := 0.
	match w:
		0: y = 58. + 74. * zeit4(3.4, 9., 15.6, 20.2, t); k = .9 * zeit4(2., 8., 16., 21., t); f = Color(.35, 1., .85)
		1: y = 46.; k = .8 * zeit4(2.5, 7., 17., 22., t); f = Color(1., .72, .36)
		2: y = 38. + sonne_hoch(); k = (.5 + .5 * sin(t * 34.) * .3) * smoothstep(0., 4.4, t) if t < 4.4 else 1.1 * (1. - s01(19., 24.8, t)) + 2.5 * exp(-(t - 4.4) * 2.5); f = Color(1., .45, .14)
		3: y = 60.; k = .7 * zeit4(1., 6., 19., 25., t)
		4: y = 30. + 40. * s01(2., 10., t); k = .7 * zeit4(1.5, 5., 18., 23., t)
		5: y = 62. - 30. * s01(5., 13., t); k = 1.2 * zeit4(2.4, 6., 12., 20., t); f = Color(1., .5, .14)
		6: y = 30. + 40. * zeit4(3., 8., 18., 24., t); x = Vector3(0, 0, -30); k = 1. * zeit4(.3, 5., 19., 26., t) * (.55 + .45 * pow(.5 + .5 * sin(t * 5.), 3.))
		7: x = lage_s * Vector3(0, 24, 0); y = x.y; x.y = 0.; k = lerpf(.7, .10, bord) * zeit4(1.5, 5., 37., 43., t); f = f.lerp(Color(1., .66, .36), bord)      # an Deck nur Laternenschein, sonst waescht es die Planken aus
	var q := Vector2(x.x, x.z).rotated(-welt.DREH[w]) + ort; var l: OmniLight3D = welt.herzlicht; l.omni_attenuation = 1.; l.light_color = f; l.light_energy = 62. * k * welt.gilt(ort, w)
	l.position = welt.biege(Transform3D(Basis.IDENTITY, Vector3(q.x, welt.hoehe(ort) + y, q.y))).origin

func tiere(i: int, l: Array) -> void:               # nach welt._tiere_pflegen: Mantas umkreisen den Turm, der Wal die Pagode, der Phoenix steigt aus dem Laub, Narwale begleiten das Schiff
	if i != w: return
	var o := Vector3(ort.x, welt.hoehe(ort), ort.y)
	for j in l.size():
		var z: Transform3D; var k := 0.
		match w:
			0: k = zeit4(1. + j * .25, 8. + j * .25, 15., 21.5, t); z = _kreis(o, t * (.42 + .02 * (j % 3)) + j * TAU / 11., 34. + 9. * sin(j * 2.4), 62. + j * 6.5 + 4. * sin(t * .8 + j), .16, 1.5 + .4 * sin(j * 3.1))
			1: k = zeit4(.5, 8., 16., 23.5, t); z = _kreis(o, t * .16 + 2., 74., 52. + 14. * sin(t * .22), .05, 1.35)
			5: k = zeit4(4.4, 6.2, 18., 24.5, t); var h := s01(4.6, 17., t); z = _kreis(o, t * .95, 17. + 44. * h, 14. + 118. * h, .42, 1.2 + .9 * h)
			7:
				var tt := t - .9 + (j % 3) * .55; var a := _lage(tt); var si := -1. if j % 2 else 1.; var y := sin(t * 1.5 + j * 1.9); k = zeit4(4.5 + j * .3, 9.5 + j * .3, 34., 40., t)
				var loc: Vector3 = a * (Vector3(0, 15, -4)) + a.basis * Vector3(si * (15. + 4.5 * (j / 2)), -4. + 5.5 * y, 20. - 8. * (j / 2)); var ba := a.basis * Basis(Vector3.RIGHT, .42 * cos(t * 1.5 + j * 1.9)); z = Transform3D(Basis(Vector3.UP, welt.DREH[7]) * ba.scaled(Vector3.ONE * (1.7 + .4 * sin(j * 4.1))), _von(loc))
			_: return
		if k > 0.: l[j].transform = l[j].transform.interpolate_with(z, k)
func _kreis(o: Vector3, u: float, r: float, y: float, steig: float, s: float) -> Transform3D: return Transform3D(Basis.looking_at(Vector3(-sin(u), steig, cos(u)), Vector3.UP).rotated(Vector3(-sin(u), 0, cos(u)), .28).scaled(Vector3.ONE * s), o + Vector3(cos(u) * r, y, sin(u) * r))

func _probe() -> void:                              # hinreisen, abwarten, zeigen, weiter
	if w >= 0: return
	var i: int = probe[0]; if not has_meta("p") or get_meta("p") != i: set_meta("p", i); set_meta("d", false); war.clear(); welt.versetze(i); return
	if get_meta("d"): probe.pop_front(); set_meta("p", -1); return
	var c: Vector2 = welt.naechstes(i); if bereit(i, c): set_meta("d", true); ab(i, c)
