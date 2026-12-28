extends Node
# Lebende Gemaelde. Tritt man an ein fertiges Bild heran, rechnet eine zweite Kamera die Welt dahinter mit. Von weitem steht sie genau dort,
# wo das Bild gemalt wurde, aus der Naehe wandert sie mit dem Auge: Aus dem Bild wird ein Fenster. Beim Hindurchgehen tauschen Saal und Welt nur
# die Rollen, beide Kameras stehen in diesem Moment am selben Ort. Danach steht der Rahmen in der Landschaft und zeigt den Saal.
# fenster: Lage des Bildes, x nach rechts, y nach oben, z zum Betrachter, einmal im Saal (b.lage) und einmal in der Welt.
var g: CanvasLayer                 # galerie.gd
var welt: Node3D
var wv: SubViewport                # die Welt, gesehen durch das Bild
var wk: Camera3D
var bild = null                    # das lebende Bild
var fenster := Transform3D()
var weit := 1.6                    # Augenabstand, aus dem das Fenster genau das gemalte Bild zeigt
var reif := 0                      # Bilder, seit die Welt dahinter steht
var da := 0.0                      # 0 gemalt, 1 lebendig
var nah := 0.0
var heim = null                    # Zustand der Welt vor dem Besuch
var tor = null                     # {b, fenster, z, weg}: der Rahmen, der nach dem Durchgehen in der Welt steht
var kasten: MeshInstance3D
var m_tor: ShaderMaterial
var hinten: MeshInstance3D         # Rueckseite des Rahmens: der Saal, am Bild gespiegelt. Uebrig bleibt nur das Gold.
const WEG := 150.0                 # so weit bleibt der Rahmen stehen

func _baue() -> void:
	wv = SubViewport.new(); wv.world_3d = welt.get_viewport().find_world_3d(); wv.handle_input_locally = false; wv.gui_disable_input = true; wv.render_target_update_mode = SubViewport.UPDATE_DISABLED; g.sv.add_child(wv)
	wk = Camera3D.new(); wk.near = .08; wk.far = 5000.; wv.add_child(wk); wk.current = true
	for b in g.bilder: b.m.set_shader_parameter("weltbild", wv.get_texture())
	m_tor = ShaderMaterial.new(); m_tor.shader = load("res://shaders/tor.gdshader"); m_tor.render_priority = 10; m_tor.set_shader_parameter("saalbild", g.sv.get_texture()); kasten = MeshInstance3D.new(); kasten.mesh = BoxMesh.new(); kasten.material_override = m_tor; kasten.visible = false; kasten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; welt.add_child(kasten)
	hinten = MeshInstance3D.new(); hinten.mesh = g.saal_netz; hinten.material_override = g.saal_stoff.duplicate(); hinten.material_override.set_shader_parameter("rueck", true); hinten.visible = false; g.sv.add_child(hinten)

func _gleich() -> void:            # selbe Aufloesung und Kantenglaettung wie das Hauptbild
	var v := welt.get_viewport(); var s: Vector2i = v.size
	if wv.size != s: wv.size = s
	if g.sv.size != s: g.sv.size = s
	wv.msaa_3d = v.msaa_3d; wv.scaling_3d_scale = v.scaling_3d_scale; wv.scaling_3d_mode = v.scaling_3d_mode
	if not welt.einfach: wv.screen_space_aa = v.screen_space_aa

func _reicht(b: Dictionary) -> float: return b.h * .5 / tan(deg_to_rad(g.kamera.fov) * .5)      # Abstand, bei dem das Bild den Schirm fuellt
func auge(b: Dictionary) -> Vector3: return b.lage.affine_inverse() * g.kamera.position
static func ist_drin(b: Dictionary, l: Vector3, rand := 0.) -> bool: return absf(l.x) < b.b * .5 + rand and absf(l.y) < b.h * .5 + rand if b.form == 0 else Vector2(l.x, l.y).length() < b.h * .5 + rand
func bereit(b) -> bool: return bild == b and da >= 1.

static func ansicht(b: Dictionary) -> Array:      # [Fenster in der Welt, Augenabstand]
	var a: Dictionary = b.a; var w := Basis.from_euler(Vector3(a.neig, a.gier, 0)); var d: float = b.h * .5 / tan(deg_to_rad(a.sicht) * .5); return [Transform3D(w, Vector3(a.p[0], a.p[1], a.p[2]) - w.z * d), d]

# ------------------------------------------------------------------ im Saal
func raeume() -> void: tor_weg(); _loese(); heim = null; if wv: wv.render_target_update_mode = SubViewport.UPDATE_DISABLED
func auf() -> void: tor_weg(); heim = welt.lage(); bild = null; da = 0.
func zu() -> void: _loese(); wv.render_target_update_mode = SubViewport.UPDATE_DISABLED; if heim != null: welt.stelle_lage(heim)
func _loese() -> void:
	if bild != null: bild.m.set_shader_parameter("lebt", 0.)
	bild = null; da = 0.

func _waehle():
	if welt.film.an: return welt.film.ziel if welt.film.ziel != null and welt.film.ziel.gemalt >= 1. else null
	if g.hinein != null: return g.hinein.b
	var best = null; var wert := 1.; var o: Vector3 = g.kamera.position; var v: Vector3 = -g.kamera.basis.z
	for b in g.bilder:
		if not b.da or b.gemalt < 1. or b.a == null: continue
		var l := auge(b); var w := 9.; if l.z <= 0. and bild != b: continue
		if b.form > 0: w = .5 if g.blick == b else .99 if bild == b and v.dot(b.p - o) > 0. else 9.
		elif absf(l.x) < b.b * .5 + l.z * .9 and (l.z < 1.2 or v.dot((b.p - o).normalized()) > .3): w = l.z / (_reicht(b) * 2.7) + maxf(absf(l.x) / b.b - .5, 0.) * .5
		if bild == b: w *= .85
		if w < wert: wert = w; best = b
	return best

func lauf(dt: float) -> void:
	var b = _waehle(); _gleich()
	if b != bild and bild != null:
		da = move_toward(da, 0., dt * 5.)
		if da <= 0. or b != null and g.hinein != null: _loese()
	if bild == null and b != null:
		bild = b; reif = 0; da = 0.; var x := ansicht(b); fenster = x[0]; weit = x[1]; welt.stell_dich(b.a); welt.gast = 0 if not b.k.begins_with("e") else int(b.a.get("mal", -1)); welt.farbe_da = 1. if welt.gast >= 0 else 0.
	wv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if bild != null else SubViewport.UPDATE_DISABLED
	if bild == null: welt.get_viewport().disable_3d = true; return
	b = bild; reif += 1; if reif > 8 and b == _waehle(): da = move_toward(da, 1., dt / .7)
	welt.nachhall = 3.5 if welt.gast >= 0 else 0.
	var l := auge(b); var r := _reicht(b); nah = 1. - smoothstep(r * 1.15, r * 2.6, l.z)
	if l.z > r:                                    # eigener Ausschnitt genau in Bildgroesse, das Auge irgendwo zwischen Maler und Betrachter
		var o := Vector3(0, 0, weit).lerp(l, nah); var bs := Vector2(wv.size); var h: float = maxf(b.h, (b.b if b.form == 0 else b.h * 1.5) / (bs.x / bs.y)); var s := .08 / o.z
		wk.set_frustum(h * s, Vector2(-o.x, -o.y) * s, .08, 5000.); wk.global_transform = Transform3D(fenster.basis, fenster * o)
	else: wk.set_perspective(g.kamera.fov, .08, 5000.); wk.global_transform = fenster * b.lage.affine_inverse() * g.kamera.transform      # ab hier dieselbe Kamera, nur woanders
	var s: Node3D = welt.spieler; s.position = wk.global_position; s.kamera.global_transform = wk.global_transform; s.kamera.fov = g.kamera.fov
	welt.lebe(dt if da > 0. else 0.); welt.get_viewport().disable_3d = l.z > .7 or not bereit(b)      # kurz vor dem Rahmen laeuft das Hauptbild schon mit: Nebel und Leuchten brauchen ein paar Bilder Anlauf
	b.m.set_shader_parameter("lebt", smoothstep(0., 1., da)); b.m.set_shader_parameter("nah", nah); b.m.set_shader_parameter("auf_bild", wk.get_camera_projection() * Projection(wk.get_camera_transform().affine_inverse() * fenster))
	if l.z < 0. and bereit(b) and ist_drin(b, l): _hindurch()

func _hindurch() -> void:                          # vom Saal in die Welt
	var b = bild; var k := wk.global_transform; var s: Node3D = welt.spieler; var t: Vector3 = fenster.basis * b.lage.basis.inverse() * (g.gang_v if g.hinein != null else Vector3(g.tempo.x, 0, g.tempo.y))
	g.verlasse(); b.m.set_shader_parameter("lebt", 0.); bild = null; da = 0.; heim = null; wv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var e := k.basis.get_euler(); s.position = k.origin; s.gier = e.y; s.neig = clampf(e.x, -1.5, 1.5); s.kipp = (Basis.from_euler(Vector3(s.neig, s.gier, 0)).inverse() * k.basis).get_rotation_quaternion(); s.tempo = t; s.kamera.fov = g.kamera.fov; s.kamera.global_transform = k; welt.nachhall = 3.5 if welt.gast >= 0 else 0.
	stelle_tor(b, fenster, welt.gast)

func stelle_tor(b: Dictionary, wo: Transform3D, stil: int, weg := WEG) -> void:      # Rahmen in die Landschaft setzen, die Kamera steht dahinter
	tor_weg(); tor = {"b": b, "fenster": wo, "z": -.01, "stil": stil, "weg": weg}; b.m.set_shader_parameter("ist_tor", true); var m := .33 if b.k[0] == "w" else .25 if b.form == 0 and b.k[0] != "e" else .07 if b.form == 0 else .36; tor.rand = m
	kasten.mesh.size = Vector3(b.b + 2. * m, b.h + 2. * m, .5); var n: Vector3 = b.n; hinten.basis = Basis(Vector3(1. - 2. * n.x * n.x, -2. * n.x * n.y, -2. * n.x * n.z), Vector3(-2. * n.y * n.x, 1. - 2. * n.y * n.y, -2. * n.y * n.z), Vector3(-2. * n.z * n.x, -2. * n.z * n.y, 1. - 2. * n.z * n.z)); hinten.position = b.p * 1. - hinten.basis * b.p
	tor_lauf(0.)

# ------------------------------------------------------------------ in der Welt
func haelt(p: Vector3) -> bool: return tor != null and p.distance_to(tor.fenster.origin) < 60.      # rund um den Rahmen bleibt die Welt des Bildes
func tor_weg() -> void:
	if tor == null: return
	tor.b.m.set_shader_parameter("ist_tor", false); tor = null; kasten.visible = false; hinten.visible = false; g.sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; welt.spieler.heben = 0.; _zeige(0)
func _zeige(modus: int) -> void:
	var RS := RenderingServer; if tor == null: RS.global_shader_parameter_set("tor_p", Vector4.ZERO); return
	var b = tor.b; RS.global_shader_parameter_set("tor_p", Vector4(b.p.x, b.p.y, b.p.z, modus)); RS.global_shader_parameter_set("tor_n", Vector4(b.n.x, b.n.y, b.n.z, b.form)); RS.global_shader_parameter_set("tor_m", Vector4(b.b * .5, b.h * .5, tor.rand, 0))

func tor_lauf(_dt: float) -> void:
	if tor == null: return
	var k: Camera3D = welt.get_viewport().get_camera_3d(); var s: Node3D = welt.spieler; var b = tor.b; var f: Transform3D = welt.biege(tor.fenster); var l: Vector3 = f.affine_inverse() * k.global_position; var d := l.length()
	if d > tor.weg or b.a == null: tor_weg(); return
	var frei: bool = not get_tree().paused
	if frei and tor.z < 0. and l.z >= 0. and l.z < 3. and ist_drin(b, l): _zurueck(f, k); return
	if frei and tor.z > 0. and l.z < .4 and l.z > -3. and ist_drin(b, l, tor.rand): s.position += f.basis.z * (.4 - l.z); l.z = .4      # von vorn ist es ein Gemaelde
	tor.z = l.z; var fuss: float = f.origin.y - s.position.y
	s.heben = (1. - smoothstep(.6, 3.2, -l.z)) * clampf(fuss, 0., 4.) if b.form == 0 and not s.fliegt and l.z < 0. and absf(l.x) < b.b * .5 + .4 else move_toward(s.heben, 0., _dt * 4.)      # die letzte Stufe zum Rahmen hinauf
	kasten.global_transform = f; var sicht: bool = d < 5. or (-k.global_basis.z).dot((f.origin - k.global_position).normalized()) > .25; kasten.visible = sicht; hinten.visible = sicht and l.z < 0.; g.sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if sicht else SubViewport.UPDATE_DISABLED
	if not sicht: return
	_gleich(); g.kamera.transform = b.lage * f.affine_inverse() * k.global_transform; g.kamera.fov = k.fov; g.kamera.near = maxf(.01, d * .02); g.kamera.far = 60. + d; _zeige(1 if l.z < 0. else 2)
	m_tor.set_shader_parameter("deck", 1. - smoothstep(tor.weg * .7, tor.weg, d)); m_tor.set_shader_parameter("roh", welt.env.tonemap_mode == Environment.TONE_MAPPER_LINEAR); m_tor.set_shader_parameter("hell", welt.env.tonemap_exposure)

func _zurueck(f: Transform3D, k: Camera3D) -> void:      # aus der Welt in den Saal
	var b = tor.b; var c: Transform3D = b.lage * f.affine_inverse() * k.global_transform; var t: Vector3 = b.lage.basis * f.basis.inverse() * welt.spieler.tempo; var fo := k.fov; welt.spieler.heben = 0.
	var z: float = tor.stil; tor_weg(); heim = welt.lage(); g.betrete(c, t, fo); welt.gast = int(z)
