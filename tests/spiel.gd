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
