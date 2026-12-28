extends SceneTree
# Spielt die Regeln ohne Bild durch. Zeit laeuft in festen Schritten. bash tests/spiel.sh startet alle drei Teile gleichzeitig.
var w; var s; var fehler := 0
func pruef(n: String, ok: bool, zus := "") -> void: print("ok     " if ok else "FEHLER ", n, "  ", zus); if not ok: fehler += 1
func lauf(sek: float, grad: float, vor: float, hoch := 0., schnell := 0., flug := false, neig := 0.) -> void:
	s.auto = {"richtung": Vector2(0, -vor), "hoch": hoch, "boost": schnell, "gier": -deg_to_rad(grad), "neig": neig, "flug": flug}
	for i in int(sek * 30): w._process(1. / 30.); s._process(1. / 30.); tiefst = minf(tiefst, s.position.y - w.hoehe(Vector2(s.position.x, s.position.z)))
var tiefst := 1e9
func _initialize() -> void: los()
func los() -> void:
	w = load("res://welt.tscn").instantiate(); root.add_child(w); await process_frame; w.set_process(false); w.film.set_process(false); s = w.spieler; s.set_process(false)
	var a := OS.get_cmdline_user_args(); if a.is_empty() or "gehen" in a: gehen()
	if a.is_empty() or "fliegen" in a: fliegen()
	if a.is_empty() or "bauten" in a: bauten()
	if a.is_empty() or "momente1" in a: momente(range(0, 4))
	if a.is_empty() or "momente2" in a: momente(range(4, 7))
	if a.is_empty() or "momente3" in a: momente([7]); wann()
	if a.is_empty() or "schiff1" in a: schiff([[0., .6], [1., .6]], true)
	if a.is_empty() or "schiff2" in a: schiff([[1., 0.], [1., PI], [1., -1.4]], false)
	print("FEHLER: %d" % fehler if fehler else "Alles in Ordnung"); quit(fehler)
func gehen() -> void:
	lauf(1., 0, 0.); pruef("Anfang ist leer", w.jetzt == w.LEER and w.wellen.is_empty()); lauf(3., 24.8, 1.); pruef("Auf leerem Papier zaehlt die naechste Richtung", w.jetzt == 4)
	var n := [[0, 0], [45, 4], [90, 1], [135, 5], [180, 2], [225, 6], [270, 3], [315, 7], [0, 0], [90, 1], [270, 3]]
	for q in n: tiefst = 1e9; lauf(6., q[0], 1.); pruef("Gehen nach %d Grad ruft %s" % [q[0], w.NAMEN[q[1]]], w.jetzt == q[1], "Wellen %d" % w.wellen.size()); pruef("  bleibt ueber dem Boden", tiefst > .9, "%.2f m" % tiefst)
	lauf(5., 292.5, 1.); pruef("Zwischen zwei Richtungen aendert sich nichts", w.jetzt == 3)
	lauf(5., 282, 1.); pruef("Ungefaehr geradeaus reicht", w.jetzt == 3)
	lauf(2., 0, 1.); lauf(.8, 90, 1.); lauf(4., 90, 1.); pruef("Schnelles Abbiegen landet richtig", w.jetzt == 1); lauf(6., 270, 1.)
	var p0 = s.position; lauf(1.2, 270, -1.); pruef("Kurz zurueck aendert nichts", w.jetzt == 3)
func fliegen() -> void:
	lauf(6., 270, 1.); lauf(16., 0, 0.); pruef("Alte Wellen werden aufgeraeumt", w.wellen.is_empty() and w.grundw == 3)
	lauf(4., 0, 1., 0., 1., true); pruef("Fliegen nach Norden", w.jetzt == 0 and s.fliegt)
	lauf(11., 0, .2, 1., 1., true); pruef("Oben wird es ein Planet", s.position.y > 520. and w.k_ist > 1. / 330., "y %.0f, Radius %.0f" % [s.position.y, 1. / w.k_ist])
	lauf(8., 0, 0., 1., 1., true); pruef("Es gibt eine Decke", s.position.y < 960., "y %.0f" % s.position.y)
	lauf(25., 0, 0., -1., 1., false); pruef("Halten nach unten fuehrt ins Innere", w.innen, "y %.0f" % s.position.y)
	lauf(5., 0, 0.); pruef("Hohlwelt geschlossen", w.innen_wert > .95, "%.2f" % w.innen_wert)
	lauf(17., 0, 0., 1., 0., true); pruef("Durch die Sonne hinaus", not w.innen and s.position.y > 300., "y %.0f" % s.position.y); lauf(4., 0, 0.); pruef("Danach wieder Planet", w.k_ist > 0.)
	s.fliegt = false; s.position = Vector3(5000.5, 60, -7300.2); lauf(12., 90, 1.); pruef("Weit draussen geht die Welt weiter", s.am_boden and w.jetzt == 1, "%s" % s.position)
func bauten() -> void:
	s.position = Vector3(326, 12, -100); s.tempo = Vector3.ZERO; w.wellen = []; w.grundw = 1; w.jetzt = 1; lauf(1., 90, 0.); s.ladung = Vector2.ZERO
	var hoechst := 0.; s.auto = {"richtung": Vector2(0, -1), "hoch": 0., "boost": 0., "gier": PI, "neig": 0., "flug": false}
	for i in 330: s.ladung = Vector2.ZERO; w._process(1. / 30.); s._process(1. / 30.); hoechst = maxf(hoechst, s.position.y - 1.7)
	pruef("Pagodenstufen tragen", absf(hoechst - 12.3) < .3, "%.2f" % hoechst)
	s.position = w.kacheln[0].boden.position; var k = w.kacheln[0]; var st = k.stamm[1][0]; s.position = Vector3(k.pos.x + st.x, 0, k.pos.y + st.y - 6.); s.position.y = w.hoehe(Vector2(s.position.x, s.position.z)) + 1.7; var nah := 9.
	for i in 120: s.ladung = Vector2.ZERO; s._process(1. / 30.); nah = minf(nah, Vector2(s.position.x, s.position.z).distance_to(k.pos + Vector2(st.x, st.y)))
	pruef("Baeume sind fest", nah >= st.z + .3, "%.2f m bei Stamm %.2f" % [nah, st.z])
	# Mischwelten: Treppe, Deck, Eisinsel, Pfeiler
	var b = null; for x in w.bauten: if x.n[5] != null: b = x
	s.fliegt = false; w.wellen = []; w.grundw = 5; w.jetzt = 5; w._kacheln_pflegen(); var o: float = w.hoehe(b.p) - .1; hoechst = 0.
	for i in 900:                                        # die Wendeltreppe hinauf
		var f := i / 899. * .98; var m: Vector3 = w.stamm_bei(f * 40.); var a := f * TAU * 2.6; var r: float = m.z + 1.5
		var z := Vector3(b.jetzt.x + m.x + r * cos(a), 0, b.jetzt.y + m.y - r * sin(a)); z.y = (s.position.y if i else o + 2.4); s.position = w.schieb(z); s.position.y = w.grund(Vector3(z.x, z.y - 1.7 + .5, z.z)) + 1.7
		if absf(s.position.y - 1.7 - o - f * 40. - .4) < 1.6: hoechst = maxf(hoechst, s.position.y - 1.7 - o)
	pruef("Weltenbaum: Treppe traegt bis in die Krone", hoechst > 38., "%.1f m" % hoechst)
	var inn: Vector3 = w.schieb(Vector3(b.jetzt.x + 2., o + 11.7, b.jetzt.y)); pruef("Weltenbaum: Stamm ist fest", Vector2(inn.x, inn.z).distance_to(b.jetzt) > 5.)
	for x in w.bauten: if x.n[7] != null: b = x
	w.grundw = 7; w.jetzt = 7; w._kacheln_pflegen(); s.position = Vector3(b.jetzt.x, 60, b.jetzt.y); s.tempo = Vector3.ZERO
	for i in 150: s.ladung = Vector2.ZERO; s.auto = {"richtung": Vector2.ZERO, "hoch": 0., "boost": 0., "gier": 0., "neig": 0., "flug": false}; s._process(1. / 30.)
	pruef("Schiff: auf dem Deck landen", s.am_boden and s.position.y - w.hoehe(b.jetzt) > 18., "%.1f m" % (s.position.y - 1.7 - w.hoehe(b.jetzt)))
	w.grundw = 4; w.jetzt = 4; w._kacheln_pflegen(); var e = w.schweber[4]; pruef("Eisinsel traegt", w.grund(Vector3(e.jetzt.x, e.y + 5., e.jetzt.y)) > e.y)
	for x in w.bauten: if x.n[6] != null: b = x
	w.grundw = 6; w.jetzt = 6; w._kacheln_pflegen(); var ri: Vector2 = b.jetzt + Vector2(w.kollision[6][4][0], -w.kollision[6][4][1]).rotated(-w.DREH[6]); var pr: Vector3 = w.schieb(Vector3(ri.x + .1, w.hoehe(ri) + 1.7, ri.y)); pruef("Gerippe: Rippen sind fest", Vector2(pr.x, pr.z).distance_to(ri) > 1.2)

# ------------------------------------------------------------------ Grosse Momente
var E = load("res://scripts/einstellungen.gd")
func setz(i: int, abst: float, hin := true, hoch := 1.7) -> Vector2:      # in die ausgewachsene Welt i, abst Meter vor das Bauwerk, Blick hin oder weg
	w.momente.halt(); w.momente.war.clear(); w.wellen = []; w.grundw = i; w.jetzt = i; s.position = Vector3(0, 60, 0); w._kacheln_pflegen(); var c: Vector2 = w.naechstes(i); var p := c + Vector2(sin(.6), cos(.6)) * abst
	s.position = Vector3(p.x, maxf(w.hoehe(p), 0.) + hoch, p.y); s.tempo = Vector3.ZERO; s.fliegt = hoch > 3.; blick(c, hin); w._kacheln_pflegen(); return c
func blick(c: Vector2, hin := true, vor := 0.) -> void:
	var d := c - Vector2(s.position.x, s.position.z); if not hin: d = -d
	s.gier = atan2(-d.x, -d.y); s.neig = 0.; s.auto = {"richtung": Vector2(0, -vor), "hoch": 0., "boost": 0., "gier": s.gier, "neig": 0., "flug": s.fliegt}; s.kamera.rotation = Vector3(0, s.gier, 0)
func warte(sek: float, halt := true) -> void:
	var p: Vector3 = s.position
	for k in int(sek * 30): s.ladung = Vector2.ZERO; w._process(1. / 30.); if halt: s.position = p; s.tempo = Vector3.ZERO
func momente(l: Array) -> void:
	var m = w.momente; E.w.momente = true
	for i in l:
		var c := setz(i, 100.); warte(.3); var an: bool = m.w == i and m.ort.distance_to(c) < 1.; warte(m.DAUER[i] - 1.); var noch: bool = m.w == i; warte(1.5); var aus: bool = m.w < 0 and m.lage_s == Transform3D.IDENTITY and not m.teilchen.visible and not m.vorhang.visible and not m.voegel.visible; warte(6.)
		pruef("Moment %s: beginnt bei der Ankunft, endet, kommt nicht gleich wieder" % w.NAMEN[i], an and noch and aus and m.w < 0, "%s %s %s" % [an, noch, aus])
func wann() -> void:
	var m = w.momente; E.w.momente = true; var c := setz(2, 100.); warte(.3); m.halt(); s.position += Vector3(300, 0, 0); warte(.3); s.position -= Vector3(300, 0, 0); blick(c); warte(.3); pruef("Weit fort und zurueck: noch einmal", m.w == 2)
	c = setz(2, 100., false); warte(1.); var weg: bool = m.w < 0; blick(c); warte(.3); pruef("Erst wenn man hinsieht", weg and m.w == 2)
	setz(2, 150.); warte(1.); pruef("Zu weit weg geschieht nichts", m.w < 0)
	setz(2, 60., true, 180.); warte(1.); pruef("Hoch darueber geschieht nichts", m.w < 0)
	setz(2, 100.); E.w.momente = false; warte(1.); pruef("Abgeschaltet geschieht nichts", m.w < 0); E.w.momente = true
	setz(2, 100.); w.film.an = true; warte(1.); pruef("Im Rundflug geschieht nichts", m.w < 0); w.film.an = false
	c = setz(1, 100.); w.jetzt = 2; w.wellen = [{"p": Vector2(s.position.x, s.position.z), "r": 60., "w": 2}]; pruef("Halb gewachsen wartet es noch", not m.bereit(2, c))
	setz(6, 100.); warte(.3); w.versetze(3); pruef("Wegreisen beendet den Moment", m.w < 0 and w.toene.m6.playing == false)
	# Leviathan: solange er steht, haelt kein Gerippe den Weg auf
	c = setz(6, 100.); warte(4.); var b = null; for x in w.bauten: if x.n[6] != null: b = x
	var ri: Vector2 = b.jetzt + Vector2(w.kollision[6][4][0], -w.kollision[6][4][1]).rotated(-w.DREH[6]); var q := Vector3(ri.x + .1, w.hoehe(ri) + 1.7, ri.y); var fr: Vector3 = w.schieb(q); m.halt(); var fe: Vector3 = w.schieb(q); pruef("Leviathan steht: Weg frei, danach wieder fest", fr.distance_to(q) < .2 and fe.distance_to(q) > .9, "%.2f %.2f" % [fr.distance_to(q), fe.distance_to(q)])
func schiff(wege: Array, rest: bool) -> void:
	var m = w.momente; E.w.momente = true; var c: Vector2; var ab := 0.; for z in [0., 44.]: var l: Transform3D = m._lage(z); for e in [Vector3(0, 40, -28), Vector3(6, 10, 28), Vector3(-6, 0, 0)]: ab = maxf(ab, (l * e).distance_to(e))
	pruef("Schiff: Abfahrt und Ankunft ohne Sprung", ab < .05, "%.3f m" % ab)
	for lr in wege:
		var geht: float = lr[0]
		c = setz(7, 60.); var h0: float = w.hoehe(c); s.fliegt = false; s.position = Vector3(c.x, h0 + 50., c.y); s.gier = w.DREH[7] + lr[1]; m.war[7] = c
		for k in 120: s.ladung = Vector2.ZERO; s.auto = {"richtung": Vector2.ZERO, "hoch": 0., "boost": 0., "gier": s.gier, "neig": 0., "flug": false}; s._process(1. / 30.)
		var steht: bool = s.am_boden; var p0: Vector3 = s.position; m.ab(7, c); var fort := 0.; var luft := 0; var bord := 0; var n := 0; 
		for k in 43 * 30:
			s.auto.richtung = Vector2(0, -geht if k > 75 and k < 1200 else 0.); s.ladung = Vector2.ZERO; w._process(1. / 30.); s._process(1. / 30.); n += 1; fort = maxf(fort, Vector2(s.position.x - p0.x, s.position.z - p0.z).length()); if m.an_bord: bord += 1
			if absf(s.position.y - 1.7 - m.deck(s.position - Vector3(0, .5, 0))) > .8: luft += 1
		warte(2., false); s._process(1. / 30.); var zur := Vector2(s.position.x - p0.x, s.position.z - p0.z).length()
		pruef("Schiff: %s an Deck (%.1f), faehrt mit und kommt heim" % ["gehend" if geht else "stehend", lr[1]], steht and bord > n * .98 and fort > 120. and luft < 20 and (zur < 1.5 or geht > 0.) and s.position.y > h0 + 15. and m.w < 0, "Deck %d von %d, fort %.0f m, zurueck auf %.1f m, daneben %d" % [bord, n, fort, zur, luft])
	if not rest: return
	c = setz(7, 60.); s.position = Vector3(c.x, w.hoehe(c) + 50., c.y); s.fliegt = false; m.war[7] = c
	for k in 120: s.ladung = Vector2.ZERO; s.auto = {"richtung": Vector2.ZERO, "hoch": 0., "boost": 0., "gier": 0., "neig": 0., "flug": false}; s._process(1. / 30.)
	m.ab(7, c); for k in 450: s.ladung = Vector2.ZERO; w._process(1. / 30.); s._process(1. / 30.)
	var vor: bool = m.an_bord; s.auto.hoch = 1.; s.auto.flug = true; for k in 90: s.ladung = Vector2.ZERO; w._process(1. / 30.); s._process(1. / 30.)
	pruef("Schiff: Abheben fuehrt von Bord", vor and not m.an_bord and s.fliegt and m.w == 7)
	# An Bord gehen loest die naechste Fahrt aus, wer danach stehen bleibt, bleibt im Hafen
	c = setz(7, 60.); m.gefahren = false; m.war[7] = c; warte(1.); var ruht: bool = m.w < 0; landen(c); warte(1.5, false); var los_: bool = m.w == 7 and m.an_bord; warte(45., false); var da: bool = m.w < 0; warte(4., false); var bleibt: bool = m.w < 0
	s.position += Vector3(60, 30, 0); s.fliegt = true; warte(.3); landen(c); warte(1.5, false); pruef("Schiff: an Bord gehen sticht in See, erst nach neuem Betreten wieder", ruht and los_ and da and bleibt and m.w == 7, "%s %s %s %s %s" % [ruht, los_, da, bleibt, m.w == 7])
func landen(c: Vector2) -> void:
	s.fliegt = false; s.tempo = Vector3.ZERO; s.position = Vector3(c.x, w.hoehe(c) + 50., c.y); s.auto = {"richtung": Vector2.ZERO, "hoch": 0., "boost": 0., "gier": 0., "neig": 0., "flug": false}
	for k in 120: s.ladung = Vector2.ZERO; s._process(1. / 30.)
