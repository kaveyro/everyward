// Die gemalte Welt. Jeder Pinselstrich hat einen festen Platz in der Landschaft (Gitter in flachen Weltkoordinaten) und wird von dort ins Bild gerechnet,
// darum haftet er am Boden statt am Bildschirm. Seine Farbe nimmt er dort, wo er sitzt. Mit der Entfernung loest eine groebere Lage die feinere Strich fuer Strich ab.
// Wer das einbindet, liefert vorher bild_bei(uv) (lineare Farbe), bild_grob(uv) (dasselbe weicher) und tiefe_bei(uv) (rohe Tiefe, 0 = Himmel).
uniform int stil = 0;                  // 0 je Richtung, 1-10 fest: Romantik, Impressionismus, Expressionismus, Jugendstil, Farbholzschnitt, Pointillismus, Barock, Sternennacht, Mosaik, Glasfenster
uniform float koernung = 1.;           // groebere Striche
uniform float staerke = 1.;
uniform int lagen = 2;                 // Striche je Zelle: im Browser weniger
#define FERNE 900.
#ifndef BORSTE
#define BORSTE 0.                       // Mipstufe der Borsten und wie dicht sie stehen. Wer das einbindet, setzt beides passend zur Bildgroesse, sonst werden sie zu Koernern
#define FEIN .16
#endif
#ifndef FLACH
#define FLACH(u) sieh_grob(u)           // Farbe ohne Kleinkram, fuer die Platten des Holzschnitts
#endif
#ifndef GEFAELLE
#define GEFAELLE(u) vec2(0.)            // Helligkeitsgefaelle des weichgezeichneten Bildes: daran richten sich die Striche aus
#endif

struct Kamera { mat4 iv; mat4 vp; vec3 ort; float tang; float asp; vec2 eck; vec2 mitte; };      // eck: Bildecke in Blickrichtung (mit Vorzeichen, Vulkan steht auf dem Kopf), mitte: Versatz bei schiefem Ausschnitt
struct Punkt { vec3 p; vec3 d; float l; float t; bool himmel; };      // flache Lage, Blickrichtung, Entfernung entlang des Blicks, Tiefe entlang der Kameraachse

vec3 aces(vec3 c) { return clamp((c * (2.51 * c + .03)) / (c * (2.43 * c + .59) + .14), 0., 1.); }
vec3 sieh(vec2 uv) { return sqrt(aces(bild_bei(clamp(uv, vec2(.001), vec2(.999))) * .72)); }      // Bildfarbe, wie das Auge sie misst, 0..1
vec3 sieh_grob(vec2 uv) { return sqrt(aces(bild_grob(clamp(uv, vec2(.001), vec2(.999))) * .72)); }      // ueber ein paar Bildpunkte gemittelt: sonst flimmern die Striche beim Gehen
float hell(vec3 c) { return dot(c, vec3(.299, .587, .114)); }
vec3 satt(vec3 c, float s) { return clamp(mix(vec3(hell(c)), c, s), 0., 1.); }
vec3 dreh_ton(vec3 c, float a) { vec3 k = vec3(.57735); float co = cos(a); return clamp(c * co + cross(k, c) * sin(a) + k * dot(k, c) * (1. - co), 0., 1.); }
vec3 zufall3(vec3 p) { p = fract(p * vec3(.1031, .1030, .0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
float gewebe(vec2 px) { return sin(px.x * 1.55) * sin(px.y * 1.55) * .5 + (texture(rausch_tex, px / 190.).b - .5); }

vec3 entbiege(vec3 b) {                // Umkehrung von biege()
	if (abs(kruemm) < 1e-6) return b;
	vec2 d = b.xz - spieler.xz; float H = length(d), s = sign(kruemm), Y = b.y + 1. / kruemm; float a = atan(H * s, Y * s), l = a / kruemm; vec2 r = H > .001 ? d / H : vec2(1., 0.);
	return vec3(spieler.x + r.x * l, s * length(vec2(H, Y)) - 1. / kruemm, spieler.z + r.y * l);
}
Punkt punkt(vec2 uv, float z, Kamera k) {
	Punkt o; vec2 n = (uv * 2. - 1.) * k.eck + k.mitte; vec3 dv = normalize(vec3(n, -1.)); o.d = mat3(k.iv) * dv; o.himmel = z <= 0.; o.t = z;
	if (o.himmel) { o.l = FERNE; o.p = o.d * FERNE; } else { o.l = z / -dv.z; o.p = entbiege(k.ort + o.d * o.l); }
	return o;
}
vec3 ins_bild(vec3 p, bool himmel, Kamera k) {      // xy: Bildlage, z: Entfernung
	float a; vec2 r; vec3 b = himmel ? k.ort + p : biege(p, a, r); vec4 q = k.vp * vec4(b, 1.); return vec3(q.xy / max(q.w, 1e-3) * .5 + .5, distance(b, k.ort));
}

struct Strich { vec3 farbe; float deck; float relief; float zufall; vec2 q; vec3 ort; };      // relief: Streiflicht auf der dicken Farbe, -1..1
// Sterne der Sternennacht: Richtung und Groesse des Hofs
const vec4 STERNE[11] = vec4[](vec4(-.74, .52, -.43, .19), vec4(-.30, .62, -.72, .15), vec4(.52, .44, -.73, .24), vec4(.86, .30, -.41, .14), vec4(.93, .28, .24, .20), vec4(.55, .60, .58, .16), vec4(.05, .42, .91, .22), vec4(-.50, .30, .81, .14), vec4(-.90, .38, .22, .21), vec4(.02, .98, .20, .18), vec4(-.95, .22, -.22, .12));

float borsten(vec2 q, vec2 saat, float mip) { return textureLod(rausch_tex, vec2(q.x * .3125, q.y) * FEIN + saat, mip).b - .5; }
float auftrag(vec2 q, vec2 saat, float mip) { return borsten(q, saat, mip) * 1.7 + .30 * smoothstep(.45, .85, abs(q.y)) - .55 * smoothstep(.85, 1.1, abs(q.y)) + .22 * smoothstep(.2, .9, q.x); }      // Hoehe der Farbe: Rillen, Wulst am Rand, Stau am Ende des Zugs
float streif(vec2 q, vec2 saat, float mip, float w) { const vec2 LICHT = vec2(-.55, -.83); float h = auftrag(q, saat, mip); return clamp((h - auftrag(q + vec2(0., .13), saat, mip)) * dot(LICHT, vec2(-sin(w), cos(w))) * -2.2 + (h - auftrag(q + vec2(.10, 0.), saat, mip)) * dot(LICHT, vec2(cos(w), sin(w))) * -1.1, -1., 1.); }
vec3 strichfarbe(vec3 u, Punkt o, vec3 eigen, float w, vec2 q, vec2 saat, float mip, float lang, float asp) {
	float t = tiefe_bei(u.xy); if (o.himmel ? t > 0. : t <= 0. || abs(t - o.t) >= o.t * .22 + .4) return eigen;      // am Sitz des Strichs liegt etwas anderes davor oder dahinter
	vec3 f = sieh_grob(u.xy); vec3 g = sieh_grob(u.xy + vec2(cos(w) / asp, sin(w)) * lang * .42);      // der Pinsel ist nicht sauber: einzelne Borsten tragen schon die Farbe vom Ende des Zugs
	return mix(f, g, smoothstep(-.10, .22, borsten(q, saat, mip) + q.x * .16) * .75 * smoothstep(.42, .16, distance(f, g)));
}

// gr: Laenge des Strichs (Anteil der Bildhoehe), schlank: Breite zu Laenge, art: 0 ruhig, 1 wild, 2 Wirbel, 3 Tupfer. zart: wie sehr feine Formen stehen bleiben, folge: wie sehr die Striche den Formen folgen
void striche(vec2 uv, Punkt o, Kamera k, vec3 eigen, float gr, float schlank, int art, float zart, float folge, int dicht, out Strich s1, out Strich s2) {
	float welt_je_bild = 2. * k.tang; float L = log2(max(gr * welt_je_bild * o.l, 1e-4)), l0 = floor(L), br = schlank * .58, mip = BORSTE;
	s1.ort = o.p; s2.ort = o.p; float b1 = -1., b2 = -1.; vec3 u1 = vec3(uv, o.l), u2 = u1; vec4 e1 = vec4(0.), e2 = vec4(0.); vec3 m1 = vec3(0.), m2 = vec3(0.); float a1 = 0., a2 = 0.;
	for (int f = 0; f < 2; f++) {
		float l = l0 + float(f), z = exp2(l); vec3 g = floor(o.p / z - .5);
		for (int i = 0; i < 8 * dicht; i++) {
			vec3 c = g + vec3(ivec3(i & 1, (i >> 1) & 1, (i >> 2) & 1)); vec3 h = zufall3(c + l * 17.3 + float(i >> 3) * 411.7), h2 = zufall3(c.zxy + 71.7 + l * 5.1 + float(i >> 3) * 133.3);
			float rang = h.z * .98 + (f == 0 ? 1. : 0.); if (rang < b2) continue;
			vec3 sp = (c + .5 + (h - .5) * .68) * z; if (o.himmel) sp = normalize(sp) * FERNE;
			vec3 b = ins_bild(sp, o.himmel, k); float ls = log2(gr * welt_je_bild * b.z), weg = ls - l;
			if (weg > 0. ? h2.x < weg : weg < -1.) continue;                 // feine Striche gehen einzeln, wenn man sich entfernt
			float mass = z / (welt_je_bild * b.z); vec2 d = (uv - b.xy) * vec2(k.asp, 1.) / mass; if (dot(d, d) > .60) continue;
			float w = 0.;
			if (art != 3) {
				float streu; if (art == 0) { w = (o.himmel ? .12 : .35) * (textureLod(rausch_tex, sp.xz / 140. + sp.y / 90., 2.).r - .5) * 6.; streu = o.himmel ? .45 : 1.1; }
				else {                                       // quer zum Gefaelle eines weichen Rauschens: das ergibt Wirbel und Wellen
					vec2 t = o.himmel ? vec2(atan(sp.x, -sp.z) * 4. / TAU, asin(clamp(sp.y / FERNE, -1., 1.)) * .62) * (art == 2 ? .5 : .25) : (sp.xz + sp.y * .6) / (art == 2 ? 700. : 420.); const vec2 e = vec2(.012, 0.);
					vec2 gf = vec2(textureLod(rausch_tex, t + e, 4.).r - textureLod(rausch_tex, t - e, 4.).r, textureLod(rausch_tex, t + e.yx, 4.).r - textureLod(rausch_tex, t - e.yx, 4.).r); w = atan(o.himmel ? -gf.x : gf.x, o.himmel ? -gf.y : -gf.y * .5); streu = art == 2 ? .22 : .55; }
				if (art == 2 && o.himmel) for (int j = 0; j < 11; j++) { vec3 sd = normalize(STERNE[j].xyz); if (distance(sp / FERNE, sd) < STERNE[j].w * 1.25) { vec2 dd = (b.xy - ins_bild(sd * FERNE, true, k).xy) * vec2(k.asp, 1.); w = atan(dd.x, -dd.y); } }
				if (folge > 0.) { vec2 gf = GEFAELLE(b.xy); float m = length(gf), kf = folge * smoothstep(.012, .075, m); if (kf > 0.) { vec2 v = mix(vec2(cos(2. * w), sin(2. * w)), vec2(gf.y * gf.y - gf.x * gf.x, -2. * gf.x * gf.y) / (m * m + 1e-9), kf); w = .5 * atan(v.y, v.x); streu *= 1. - .65 * kf; } }      // laengs der Kante, gerechnet mit doppeltem Winkel: ein Strich hat keine Richtung
				w += (h2.y - .5) * streu;
			}
			float co = cos(w), si = sin(w); vec2 q = vec2(d.x * co + d.y * si, -d.x * si + d.y * co); float la = art == 3 ? .36 + .12 * h2.z : .52 + .13 * h2.z; float r, borste = 0.;
			if (art == 3) { q /= la; r = length(q); } else { q.y += (h2.z - .5) * .34 * (q.x * q.x / la - .3 * la); q /= vec2(la, la * schlank); borste = borsten(q, h.xy, mip); r = length(vec2(max(abs(q.x) - .45, 0.) / .55, q.y * (1. + .22 * q.x))) + borste * .75; }      // leicht gebogen, zum Ende schmaler
			float de = smoothstep(1., .80, r); if (de <= .01) continue;
			if (rang > b1) { b2 = b1; u2 = u1; e2 = e1; m2 = m1; a2 = a1; s2.ort = s1.ort; b1 = rang; u1 = vec3(b.xy, mass); e1 = vec4(q, w, h2.z); m1 = h; a1 = de; s1.ort = sp; } else { b2 = rang; u2 = vec3(b.xy, mass); e2 = vec4(q, w, h2.z); m2 = h; a2 = de; s2.ort = sp; }
		}
	}
	s1.farbe = eigen; s2.farbe = eigen; s1.deck = a1; s2.deck = a2; s1.relief = 0.; s2.relief = 0.;
	if (a1 > 0.) { s1.farbe = strichfarbe(u1, o, eigen, e1.z, e1.xy, m1.xy, mip, art == 3 ? 0. : u1.z, k.asp); if (art != 3) s1.relief = streif(e1.xy, m1.xy, mip, e1.z); }
	if (a2 > 0.) { s2.farbe = strichfarbe(u2, o, eigen, e2.z, e2.xy, m2.xy, mip, art == 3 ? 0. : u2.z, k.asp); if (art != 3) s2.relief = streif(e2.xy, m2.xy, mip, e2.z); }
	s1.deck *= 1. - zart * smoothstep(.22, .60, distance(s1.farbe, eigen)); s2.deck *= 1. - zart * smoothstep(.22, .60, distance(s2.farbe, eigen));      // feine Formen bleiben lesbar
	s1.relief *= s1.deck; s2.relief *= s2.deck * (1. - s1.deck); s1.zufall = e1.w; s2.zufall = e2.w; s1.q = e1.xy; s2.q = e2.xy;
}

float kante(vec2 uv, float l, float w, Kamera k) {      // 1/Entfernung ist auf ebenen Flaechen linear: so zeichnen sich nur echte Kanten ab
	vec2 e = vec2(w / k.asp, w); float m = 1. / l; float s = 0.;
	for (int i = 0; i < 2; i++) { vec2 r = i == 0 ? vec2(e.x, 0.) : vec2(0., e.y); float a = tiefe_bei(uv + r), b = tiefe_bei(uv - r); a = a <= 0. ? 0. : 1. / a; b = b <= 0. ? 0. : 1. / b; s = max(s, abs(a + b - 2. * m) / max(m, max(a, b))); }
	return s;
}
float farbkante(vec2 uv, float w, Kamera k) { vec2 e = vec2(w / k.asp, w); vec3 a = sieh(uv + e) - sieh(uv - e), b = sieh(uv + e * vec2(1., -1.)) - sieh(uv - e * vec2(1., -1.)); return length(a) + length(b); }

// Flaechen fuer Mosaik, Glas und Ornament: die Ebene, der die Stelle am naechsten liegt
vec2 ebene(Punkt o, vec3 n, out vec3 u, out vec3 v) { vec3 a = abs(n); if (a.y >= max(a.x, a.z)) { u = vec3(1., 0., 0.); v = vec3(0., 0., 1.); } else if (a.x > a.z) { u = vec3(0., 0., 1.); v = vec3(0., 1., 0.); } else { u = vec3(1., 0., 0.); v = vec3(0., 1., 0.); } return vec2(dot(o.p, u), dot(o.p, v)); }
vec3 sitz(vec2 uv, vec3 dp, Punkt o, Kamera k, vec3 eigen) { vec3 p = o.p + dp; vec3 b = ins_bild(o.himmel ? normalize(p) * FERNE : p, o.himmel, k); if (any(lessThan(b.xy, vec2(0.))) || any(greaterThan(b.xy, vec2(1.)))) return eigen; float t = tiefe_bei(b.xy); return (t <= 0.) == o.himmel && (o.himmel || abs(t - o.t) < o.t * .25 + .5) ? sieh_grob(b.xy) : eigen; }

vec3 hof(vec3 f, vec3 ort, float zu) {      // Sterne malen sich als Ringe aus Strichen
	vec3 d = normalize(ort); for (int j = 0; j < 11; j++) { float a = distance(d, normalize(STERNE[j].xyz)) / STERNE[j].w; if (a < 1.) f = mix(f, a < .22 ? vec3(1., .93, .55) : mix(vec3(.99, .80, .28), vec3(.62, .82, .80), smoothstep(.2, .9, a)), smoothstep(1., .35, a) * (.55 + .45 * step(.35, fract(a * 3.2 + zu * .25)))); } return f;
}
float riss(vec2 px) { float a = texture(rausch_tex, px / 700.).g, b = texture(rausch_tex, px / 260. + .4).g; return smoothstep(.030, .0, a) * .7 + smoothstep(.022, .0, b) * .4; }      // Krakelee im Firnis

vec3 male(vec2 uv, vec2 frag, vec2 schirm, Kamera k, vec3 sonne_, vec4 st1, vec4 st2) {
	float z = tiefe_bei(uv); Punkt o = punkt(uv, z, k); vec3 roh = sieh(uv); vec2 px = frag / schirm.y * 1080.; float gr0 = koernung;
	// Welcher Stil gilt hier? Die Welle malt mit: an ihrem Rand wechselt Fleck fuer Fleck
	int s = stil; if (s == 0) {
		vec4 W = st1, V = st2; if (!o.himmel) { Ort q = wahrheit(o.p.xz); W = q.W; V = q.V; } vec3 f = o.himmel ? o.d * 3. : o.p / 26.; float r = clamp((texture(rausch_tex, f.xz * .5 + f.y * .4).r - .5) * 1.9 + .5, .02, .98), su = 0.;
		for (int i = 0; i < 8; i++) { su += i < 4 ? W[i] : V[i - 4]; if (su > r) { s = i + 1; break; } }
		if (innen > r) s = 10; else if (kosmos * 1.4 > (o.himmel ? mix(r, 1. - max(o.d.y, 0.), .94) : r) + .25) s = o.himmel ? 2 : 9;      // der Planet wird Mosaik, der Himmel bleibt gemalt: von oben faellt die Nacht herab
		if (s == 0) return roh;
	}
	vec3 c = roh; float relief = 0.; Strich a, b;
	const vec4 PINSEL[9] = vec4[](vec4(0., 0., 0., 0.), vec4(.036, .36, 0., .6), vec4(.036, .36, 0., .55), vec4(.088, .24, 1., .35), vec4(.070, .5, 2., .8), vec4(0., 0., 0., 0.), vec4(.0128, 1., 3., 0.), vec4(.042, .32, 0., .6), vec4(.060, .22, 2., .55));      // Laenge, Breite, Art, wie sehr feine Formen stehen bleiben
	const float FOLGE[9] = float[](0., .9, .85, .7, .3, 0., 0., .9, .55);
	if (s < 9 && s != 5) {
		int dicht = lagen + (lagen > 1 && (s == 6 || s == 8) ? 1 : 0); vec4 pi = PINSEL[s]; striche(uv, o, k, roh, pi.x * gr0, pi.y, int(pi.z + .5), pi.w, FOLGE[s], dicht, a, b);
#ifdef FEINLAGE
		float offen_ = (1. - a.deck) * (1. - b.deck); if (s != 6 && s != 4 && offen_ > .04) {      // wo die breiten Striche nicht decken, malt eine feine Lage
			Strich fa, fb; striche(uv, o, k, roh, pi.x * gr0 * .30, pi.y * 1.1, int(pi.z + .5), .25, 1., lagen, fa, fb); vec3 f = mix(mix(roh, fb.farbe, fb.deck), fa.farbe * (.95 + .1 * fa.zufall), fa.deck); a.farbe = mix(f, a.farbe, step(.001, a.deck)); b.farbe = mix(f, b.farbe, step(.001, b.deck)); roh = f; c = f; relief = (fa.relief + fb.relief) * .6 * offen_; }
#endif
	}
	float kn_ = 0.; if (!o.himmel && (s == 3 || s == 4 || s == 5 || s == 8)) kn_ = kante(uv, o.t, s == 5 ? .00135 : s == 3 ? .0026 : s == 4 ? .0024 : .0022, k);
	if (s == 1) {                                                         // Romantik: Lasuren, Dunst, spaetes Licht
	 c = mix(roh, b.farbe, b.deck * .85); c = mix(c, a.farbe * (.95 + .1 * a.zufall), a.deck * .85); relief += (a.relief + b.relief) * .55;
		float so = max(dot(o.d, sonne_), 0.), weite = o.himmel ? smoothstep(.35, .0, o.d.y) : smoothstep(60., 800., o.l); vec3 duft = mix(vec3(.66, .69, .74), vec3(.98, .84, .62), pow(so, 3.) * .9 + .1);
		c = satt(c, .72); c = mix(c, duft, weite * .55); c = mix(c * vec3(.94, .90, .84), c, hell(c)); c += vec3(.20, .13, .04) * pow(so, 6.) * (.4 + .6 * weite); c = mix(vec3(.10, .085, .085), c, .93); c *= 1. - .10 * riss(px);
	} else if (s == 2) {                                                  // Impressionismus: kurze Striche, zerlegte Farbe, blaue Schatten
	 vec3 fa = dreh_ton(satt(a.farbe, 1.38), (a.zufall - .5) * .62), fb = dreh_ton(satt(b.farbe, 1.32), (b.zufall - .5) * .6); c = mix(satt(roh, 1.15), fb * (.93 + .14 * b.zufall), b.deck); c = mix(c, fa * (.90 + .22 * a.zufall), a.deck);
		float d = hell(c); c = mix(c, c * vec3(.86, .88, 1.28) + vec3(.03, .02, .08), smoothstep(.50, .15, d)); c = mix(c, vec3(1., .97, .88), smoothstep(.70, 1., d) * .35); c = pow(c, vec3(.88)); relief += a.relief + b.relief;
	} else if (s == 3) {                                                  // Expressionismus: breite Hiebe, reine Farben, schwarze Risse
	 vec3 f = mix(b.farbe, roh, 1. - b.deck); f = mix(f, a.farbe, a.deck); f = dreh_ton(f, (a.zufall - .5) * .34 * a.deck); float d = hell(f); f = satt(clamp((f - .42) * 1.40 + .50, 0., 1.), 1.55); f = mix(f, floor(f * 6. + .5 + (a.zufall - .5) * .8) / 6., .75); f = vec3(.05, .035, .06) + f * vec3(.90, .90, .80); f.g += .13 * f.r * (1. - f.g) * (.4 + a.zufall); f.b += .05 * f.r;      // Zinnober statt reinem Rot
		f = mix(f, mix(vec3(.05, .15, .34), vec3(.06, .33, .36), step(.72, fract(a.zufall * 7.)) * a.deck), smoothstep(.30, .10, d) * .70); float n = texture(rausch_tex, o.p.xz / (o.l * .22 + 2.) + o.p.y / (o.l * .3 + 2.)).b; float ka = kn_ * step(z, 1e9); f = mix(f, vec3(.035, .02, .04), o.himmel ? 0. : smoothstep(.05, .22, ka - n * .10) * smoothstep(700., 150., o.l) * .9); c = f; relief += (a.relief + b.relief) * 1.25;
	} else if (s == 4) {                                                  // Jugendstil: ruhige Flaechen, fliessende Kontur, Blattgold
		vec3 n = normalize(cross(dFdy(o.p), dFdx(o.p)) + 1e-9), u, v; vec2 q = ebene(o, o.himmel ? vec3(0., 0., 1.) : n, u, v); vec3 f = mix(roh, b.farbe, b.deck); f = mix(f, a.farbe, a.deck); f = mix(f, roh, .25); float d = hell(f), st = floor(d * 5. + .5) / 5.; f *= mix(1., (st + .06) / (d + .06), .75);
		vec3 pal = mix(mix(vec3(.10, .12, .17), vec3(.14, .38, .40), smoothstep(.1, .4, d)), mix(vec3(.62, .56, .36), vec3(.97, .91, .74), smoothstep(.6, .95, d)), smoothstep(.36, .66, d)); f = mix(satt(f, .85), pal, .48);
		float lz = exp2(floor(log2(o.l * .11 + .6))); vec2 w = (o.himmel ? vec2(atan(o.d.x, o.d.z) * 5., o.d.y * 7.) : q / lz); vec2 zi = floor(w), zf = fract(w) - .5; float h = hash1(zi + 7.); zf *= h > .5 ? vec2(-1., 1.) : vec2(1.); float ra = length(zf), wi = atan(zf.y, zf.x) / TAU + h, sp = abs(fract(ra * 5.5 - wi) - .5); float gold = smoothstep(.16, .06, sp) * smoothstep(.47, .40, ra) + smoothstep(.055, .03, abs(ra - .45));
		float wo = smoothstep(.52, .66, texture(rausch_tex, o.himmel ? w * .05 : q / (lz * 22.)).r + (d - .5) * .22) * (o.himmel ? smoothstep(.02, .2, o.d.y) * smoothstep(.9, .5, o.d.y) : smoothstep(420., 120., o.l)); f = mix(f, vec3(.88, .68, .27) * (.72 + .5 * texture(rausch_tex, px / 60.).g), clamp(gold, 0., 1.) * wo * .8);
		float ka = o.himmel ? 0. : smoothstep(.035, .10, kn_) * smoothstep(900., 200., o.l); f = mix(f, vec3(.19, .10, .08), ka * .92); c = f; relief = a.relief * .25;
	} else if (s == 5) {                                                  // Farbholzschnitt: Papier, wenige Platten, Preussischblau
		vec3 pap = vec3(.94, .895, .79); float wasser_ = o.himmel ? 0. : smoothstep(.6, .1, abs(o.p.y)) * smoothstep(3., 25., o.l); vec3 f = mix(FLACH(uv), roh, .22 * (1. - wasser_)); float d = hell(f), mas = texture(rausch_tex, vec2(px.x / 900., px.y / 38.)).b; vec3 ton = f / max(d, .04); float st = (floor(d * 4.2 + (mas - .5) * .35) + .5) / 4.2; ton = mix(vec3(1.), ton, 1.55); f = clamp(ton * st, 0., 1.); f = mix(vec3(.10, .17, .32), f, smoothstep(.02, .42, st) * .80 + .08); f = mix(f, f * pap * 1.10 + .03, .85);
		if (o.himmel) { float y = max(o.d.y, 0.); f = mix(pap, mix(vec3(.55, .70, .76), vec3(.13, .29, .47), smoothstep(.42, .85, y)), smoothstep(.10, .62, y + (mas - .5) * .05)); f = mix(f, satt(roh, .5), smoothstep(.35, .7, hell(satt(roh, 0.))) * .25); float so = dot(o.d, normalize(vec3(sonne_.x, max(sonne_.y, .24), sonne_.z))); f = mix(f, vec3(.80, .20, .15), smoothstep(.9958, .9962, so)); f = mix(f, vec3(.93, .72, .62), smoothstep(.12, .0, y) * .5); }
		else { f = mix(f, pap * vec3(.86, .95, .99), smoothstep(160., 900., o.l) * .5); vec2 nb = vec2(.0052 / k.asp, .0034); float wirr = 0.; for (int i = 0; i < 4; i++) { vec2 e = nb * vec2(i < 2 ? 1. : -1., (i & 1) == 0 ? 1. : -1.); float t = tiefe_bei(uv + e); wirr += t <= 0. ? .5 : smoothstep(.045, .10, kante(uv + e, t, .00135, k)); } wirr = smoothstep(1., 2.6, wirr); float ka = smoothstep(.045, .10, kn_) * (1. - .85 * wirr) + .8 * (1. - wirr) * smoothstep(.34, .62, farbkante(uv, .0011, k)) * smoothstep(160., 30., o.l) * (1. - wasser_); f = mix(f, vec3(.09, .12, .22), clamp(ka, 0., 1.) * mix(.92, .35, smoothstep(100., 800., o.l))); }
		if (o.himmel || o.l > 90.) { float br_ = atan(o.d.x, -o.d.z) / TAU; for (int i = 0; i < 3; i++) { float y0 = vec3(.028, .075, .150)[i], n = texture(rausch_tex, vec2(br_ * (3. + float(i)) + float(i) * .37, .21 + float(i) * .3)).r, dick = vec3(.013, .010, .012)[i] * smoothstep(.50, .60, n); float ba = smoothstep(dick, dick - .0022, abs(o.d.y - y0 - (n - .5) * .02)) * step(.0015, dick); f = mix(f, mix(pap * vec3(1.02, .99, .97), vec3(.95, .80, .72), float(i == 1) * .5), ba * (o.himmel ? .88 : .8 * smoothstep(90., 260., o.l))); } }      // Nebelbaender mit runden Enden
		c = f * (.955 + .09 * mas);
	} else if (s == 6) {                                                  // Pointillismus: reine Tupfer auf hellem Grund, das Auge mischt
	 vec3 unterlage = mix(vec3(.95, .91, .82), satt(roh, 1.15), .84); vec3 fa = satt(a.farbe, 1.35), fb = satt(b.farbe, 1.3); float ha = a.zufall, hb = b.zufall; float la_ = hell(fa), lb_ = hell(fb); fa = dreh_ton(fa, ha < .10 ? 2.2 : ha < .34 ? .5 : ha < .58 ? -.5 : 0.); fb = dreh_ton(fb, hb < .10 ? -2.2 : hb < .34 ? -.5 : hb < .58 ? .5 : 0.); fa = clamp(fa * mix(1., la_ / max(hell(fa), .05), .8), 0., 1.); fb = clamp(fb * mix(1., lb_ / max(hell(fb), .05), .8), 0., 1.);      /* gleiche Helligkeit, anderer Ton: aus der Ferne mischt es sich */ fa = pow(fa, vec3(.86)) * (.92 + .2 * fract(ha * 7.)); fb = pow(fb, vec3(.86)); c = mix(unterlage, fb, b.deck * .95); c = mix(c, fa, a.deck * .97); relief = a.deck * clamp(dot(a.q, vec2(-.55, -.83)), -1., 1.) * .5;
	} else if (s == 7) {                                                  // Barock: Licht faellt auf wenige Inseln, der Rest versinkt in Umbra
	 c = mix(roh, b.farbe, b.deck * .8); c = mix(c, a.farbe, a.deck * .8); c = pow(c, vec3(.62)); float d = hell(c); vec3 f3 = o.himmel ? o.d * 2.2 : o.p / 120.; float insel = smoothstep(.40, .66, texture(rausch_tex, f3.xz * .5 + f3.y * .35 + .13).r) * .85 + (o.himmel ? .10 : .50 * smoothstep(34., 5., o.l)); insel = clamp(insel + pow(max(dot(o.d, sonne_), 0.), 10.) * .8, 0., 1.);
		c = satt(c, .80) * vec3(1.10, .96, .76); float e = pow(d, 1.35) * mix(.72, 1.9, insel); e /= pow(1. + pow(e / 1.0, 4.), .25);      // helle Welten brennen nicht aus
		 c = c / max(d, .03) * e; c = mix(vec3(.095, .058, .040), c, smoothstep(.0, .22, e) * .9 + .1); c = mix(c, vec3(1., .85, .56) * hell(c) * 1.2, .40 * insel * smoothstep(.12, .5, e)); vec2 vi = uv - .5; c *= 1. - dot(vi, vi) * .95; c *= 1. - .16 * riss(px * .8); relief += (a.relief + b.relief) * .8 * (.35 + insel);
	} else if (s == 8) {                                                  // Sternennacht: alles fliesst in Wirbeln
	 vec3 fa = a.farbe, fb = b.farbe; vec3 unterlage = mix(roh, sieh_grob(uv), .7); float d = hell(mix(roh, fa, a.deck)); vec3 f = mix(unterlage, fb * (.82 + .3 * b.zufall), b.deck); f = mix(f, fa * (.78 + .46 * a.zufall), a.deck); f = satt(f, 1.45); vec3 nacht = mix(vec3(.05, .09, .24), vec3(.16, .36, .70), smoothstep(.05, .45, d)); nacht = mix(nacht, vec3(.98, .84, .34), smoothstep(.52, .88, d + (a.zufall - .5) * .14)); if (!o.himmel) { nacht = mix(vec3(.02, .10, .13), vec3(.17, .50, .56), smoothstep(.06, .44, d + (b.zufall - .5) * .10)); nacht = mix(nacht, vec3(.97, .90, .66), smoothstep(.40, .74, d + (a.zufall - .5) * .16)); }      /* das Land gruener und waermer als der Himmel, sonst versinkt alles in Blau */ f = mix(f, nacht, o.himmel ? .52 : .66); f = mix(f, mix(vec3(.03, .06, .18), vec3(.55, .78, .84), step(.5, fract(a.zufall * 9.))), .20 * a.deck); float ka = o.himmel ? 0. : smoothstep(.08, .22, kn_) * smoothstep(500., 120., o.l); if (o.himmel) f = mix(mix(f, hof(f, b.ort, b.zufall) * (.8 + .3 * b.zufall), b.deck), hof(f, a.ort, a.zufall) * (.8 + .34 * a.zufall), a.deck); c = mix(f, vec3(.03, .05, .14), ka * .7); relief += (a.relief + b.relief) * 1.2;
	} else if (s == 9) {                                                  // Mosaik: gesetzte Steine mit Fugen und Goldgrund
		vec3 n = normalize(cross(dFdy(o.p), dFdx(o.p)) + 1e-9), u, v; vec2 q = ebene(o, o.himmel ? o.d : n, u, v); float lz = exp2(floor(log2(.0130 * gr0 * 2. * k.tang * o.l) + .5)); vec2 w = q / lz; w.x += .5 * step(.5, fract(floor(w.y) * .5)); vec3 mitte = sonne_, mu = normalize(cross(mitte, vec3(.13, .97, .2))), mv = cross(mu, mitte); float rs = .0105 * gr0 * 2. * k.tang, ri = 0., rn = 1.;
		if (o.himmel) { ri = acos(clamp(dot(o.d, mitte), -1., 1.)) / rs; rn = max(floor(TAU * sin((floor(ri) + .5) * rs) / rs + .5), 3.); w = vec2((atan(dot(o.d, mv), dot(o.d, mu)) / TAU + .5) * rn, ri); }
		vec2 zi = floor(w), zf = fract(w) - .5; float h = hash1(zi), h2 = hash1(zi + 31.); vec3 dp = -(u * zf.x + v * zf.y) * lz; if (o.himmel) { float ra = (zi.y + .5) * rs, rw = ((zi.x + .5) / rn - .5) * TAU; dp = (mitte * cos(ra) + (mu * cos(rw) + mv * sin(rw)) * sin(ra)) * FERNE - o.p; } vec3 f = sitz(uv, dp, o, k, roh); f = mix(f, roh, o.himmel ? 0. : .35); f = satt(f, 1.3); f = pow(f, vec3(.85)) * (.88 + .24 * h); f = dreh_ton(f, (h2 - .5) * .22);
		float d = hell(f); if (o.himmel) f = max(f, vec3(.035, .065, .19) * (.75 + .6 * h));      // Lapislazuli wie in Ravenna, Gold nur um Sonne und Sterne
		 vec3 gold = vec3(.93, .72, .30) * (.62 + .7 * h2); f = mix(f, gold, (o.himmel ? max(smoothstep(.35, .7, d), .75 * step(h, pow(max(dot(o.d, mitte), 0.), 24.) * .9 + .012)) : smoothstep(.66, .9, d) * .45)); vec2 r = abs(zf) + (h - .5) * .05; float rand_ = max(r.x, r.y), fw = o.himmel ? .08 : fwidth(w.x) + fwidth(w.y); float fuge = smoothstep(.44 - min(fw, .2), .49, rand_); f *= 1. + ((o.himmel ? .10 : .20) * (zf.y - zf.x) + .10 * (h2 - .5)); c = mix(f, o.himmel ? vec3(.022, .03, .075) : f * .42 + vec3(.03, .025, .02), fuge * (o.himmel ? .38 : .8));
	} else {                                                              // Glasfenster: leuchtende Scherben in Blei
		float lz = exp2(floor(log2(.050 * gr0 * 2. * k.tang * o.l) + .5)); vec3 w = o.p / lz, zi = floor(w); float d1 = 9., d2 = 9.; vec3 mz = vec3(0.), mr = vec3(0.), m2 = vec3(1.);
		for (int i = 0; i < 27; i++) { vec3 g = zi + vec3(ivec3(i % 3, (i / 3) % 3, i / 9)) - 1.; vec3 r = g + .5 + (zufall3(g + 5.) - .5) * .8 - w; float d = length(r); if (d < d1) { d2 = d1; m2 = mr; d1 = d; mz = g; mr = r; } else if (d < d2) { d2 = d; m2 = r; } }
		vec3 hz = zufall3(mz + 13.); float h = hz.x; vec3 f = sitz(uv, mr * lz, o, k, roh); f = mix(f, roh, smoothstep(.10, .34, distance(f, roh))); float d = hell(f);      // was feiner ist als eine Scherbe, behaelt seine Farbe
		vec3 edel = h < .22 ? vec3(.10, .22, .72) : h < .40 ? vec3(.78, .08, .12) : h < .58 ? vec3(.95, .66, .12) : h < .74 ? vec3(.10, .52, .32) : h < .88 ? vec3(.42, .16, .62) : vec3(.12, .55, .72);
		vec3 e = satt(f / max(max(f.r, max(f.g, f.b)), .12), 1.85); float grau = 1. - smoothstep(.10, .40, max(e.r, max(e.g, e.b)) - min(e.r, min(e.g, e.b))); e = mix(e, edel * 1.2, .04 + .16 * grau); f = dreh_ton(e, (hz.y - .5) * .26) * (.14 + .94 * d);
		f *= clamp((hell(roh) + .12) / (d + .12), .45, 1.6);                // Schwarzlot: Licht und Schatten der Landschaft sind auf das Glas gemalt
		f *= .86 + .26 * texture(rausch_tex, w.xz * .23 + w.y * .17 + h).r + .10 * hz.z; f = pow(clamp(f, 0., 1.), vec3(.84)); f = mix(f, vec3(1., .95, .80), smoothstep(.93, 1., d) * .55);
		vec3 n = o.himmel ? o.d : normalize(cross(dFdy(o.p), dFdx(o.p)) + 1e-9), wand = normalize(m2 - mr); float quer = length(wand - n * dot(wand, n));      // liegt die Wand flach in der Flaeche, wuerde das Blei zum Fladen
		float blei = smoothstep(.034, .016, dot(.5 * (mr + m2), wand) / max(quer, .2)) * smoothstep(.12, .35, quer) * .85; if (!o.himmel) blei = max(blei, smoothstep(.06, .16, kante(uv, o.t, .0014, k)) * smoothstep(500., 60., o.l) * .42);
		c = mix(f, vec3(.028, .026, .034), blei); relief = 0.;
	}
	relief = clamp(relief, -1., 1.); c = relief > 0. ? c + (1. - c) * c * relief * .55 + relief * relief * .05 : c * (1. + relief * .30);      // Streiflicht: Glanz auf den Graten, Schatten in den Rillen
	 if (s < 9 && s != 5) c *= 1. + gewebe(frag) * .035;
	return mix(roh, clamp(c, 0., 1.), staerke);
}
