// Die acht grossen Momente: Wie sich die Teile eines Bauwerks bewegen, wenn es antwortet. Ablauf, Licht, Ton und Tiere: scripts/momente.gd
// Jedes Teil traegt in UV eine Marke (Gruppe, Lage in der Gruppe 0..1), gesetzt in blender/wesen.py und wesen2.py ueber z.g. Alles beginnt und endet in Ruhelage.
global uniform vec4 mom;                 // x, z des Bauwerks, Sekunden seit Beginn, Welt (-1: Ruhe)
global uniform vec4 mom_o;               // Verschiebung des freien Teils (Sonne, Schiff)
global uniform vec4 mom_q;               // und seine Drehung
global uniform vec4 mom_p;               // Schiff: Seite, Flughoehe. Leviathan: Blickwinkel zum Spieler

float s01(float a, float b, float x) { x = clamp((x - a) / (b - a), 0., 1.); return x * x * x * (x * (x * 6. - 15.) + 10.); }
float zeit4(float a, float b, float c, float d, float x) { return s01(a, b, x) - s01(c, d, x); }
vec3 um(vec3 v, vec3 a, float w) { float c = cos(w), s = sin(w); return v * c + cross(a, v) * s + a * dot(a, v) * (1. - c); }
vec3 qdreh(vec4 q, vec3 v) { return v + 2. * cross(q.xyz, cross(q.xyz, v) + q.w * v); }
vec2 cmul(vec2 a, vec2 b) { return vec2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x); }
float zufall(float x) { return fract(sin(x * 127.1 + 3.7) * 43758.5453); }

// Schiff: eine Runde durch die Luft, zurueck in den Kamm der Welle. Dasselbe rechnet scripts/momente.gd fuer die Fuesse.
float fahrt(float t) { float x = clamp((t - 3.) / 37., 0., 1.); return x - sin(6.2832 * x) / 6.2832; }
vec3 kurs(float t) { float x = fahrt(t), a = 6.2832 * x; return vec3(mom_p.x * 78. * (1. - cos(a)), mom_p.y * smoothstep(0., .16, x) * smoothstep(1., .84, x), -78. * sin(a)); }

void moment(int w, float t, vec2 g, int art, vec3 piv, float geb, inout vec3 v, inout vec3 n, inout float gl) {
	int gr = art == 0 || art == 5 ? int(g.x + .5) : -1; float u = g.y;
	if (w == 0) {                                                         // Kathedrale: Der Turm oeffnet sich wie eine Bluete, sein Kern steigt
		if (gr == 4) { float k = zeit4(.6 + 2.4 * u, 2.6 + 2.4 * u, 16. + 2. * u, 19. + 2. * u, t); v = piv + (v - piv) * (1. + vec3(.15, .65, .15) * k * (1. + .06 * sin(t * 2. + u * 40.))); gl += k * .10; }
		else if (gr == 1) { float k = zeit4(4.6, 8.6, 16.6, 20.6, t); vec3 h = piv + vec3(0., 30., 0.), d = normalize(vec3(h.x, 0., h.z)), a = normalize(cross(vec3(0., 1., 0.), d)); float x = k * (1.22 + .05 * sin(t * 1.3 + u * 6.28)); v = h + um(v - h, a, x); n = um(n, a, x); gl += k * .22; }
		else if (gr == 2) { float q = u * 64., lv = floor(q / 16. + .001), k = zeit4(5. + lv * .3, 9. + lv * .3, 16. - lv * .2, 20.4, t), x = 6.2832 * s01(5., 20.6, t) * (mod(lv, 2.) < .5 ? 1. : -1.), s = 1. + k * (1.5 + .5 * lv); v.xz *= s; v.y += k * (14. + lv * 19. + 1.6 * sin(t * .9 + lv)); v = um(v, vec3(0., 1., 0.), x); n = um(n, vec3(0., 1., 0.), x); gl += k * .5; }
		else if (gr == 3) { float k = zeit4(3.4, 9., 15.6, 20.2, t), x = 18.85 * s01(3., 21., t); vec3 c = vec3(0., 58., 0.); v = c + um(v - c, vec3(0., 1., 0.), x) * (1. + .9 * k) + vec3(0., 74. * k, 0.); n = um(n, vec3(0., 1., 0.), x); gl += zeit4(.5, 3.5, 17., 21., t) * 2.2; }
		else if (gr == 5) { float k = zeit4(2. + 3. * u, 4. + 3. * u, 17., 20., t); v = piv + (v - piv) * (1. + .9 * k); gl += k * .3; }
		if (art == 5) gl += .55 * zeit4(1., 4., 17., 21., t) * (.5 + .5 * sin(t * 2.6 - v.z * .12)) ;
	} else if (w == 1) {                                                  // Pagode: Die Stockwerke loesen sich voneinander
		if (gr == 1 || gr == 3) {
			float q = u * 8., an = 1.6 + (7. - q) * .32, ab = 16.4 + q * .55, k = q < .5 ? 0. : zeit4(an, an + 4.2, ab, ab + 3., t), x = 3.14159 * s01(an, ab + 3., t) * (mod(q, 2.) < .9 ? -1. : 1.) * step(.5, q); vec3 c = vec3(0.);
			v.y += k * (q * 6.2 + .9 * sin(t * 1.1 + q * 1.4)) + step(.5, q) * .5 * sin(clamp((t - ab - 2.7) / .5, 0., 1.) * 3.1416); v = um(v, vec3(0., 1., 0.), x); n = um(n, vec3(0., 1., 0.), x); gl += k * .035;
			if (gr == 3) { float l = zeit4(an + 1., an + 6., ab - 3., ab + 2., t), y = l * (1.1 + .2 * sin(t * .5 + q)); v.xz *= 1. + l * .75; v = um(v, vec3(0., 1., 0.), y); v.y += l * (10. + 5. * sin(t * .6 + q * 2.)); gl += l * .5; }
			if (art == 5) gl += .7 * k;
		} else if (gr == 2) { for (int i = 0; i < 3; i++) { float x = t - .3 - (4. - u * 8.) * .24 - float(i) * (i == 2 ? 9.6 : 1.7); v.y += 2.6 * sin(clamp(x / .9, 0., 1.) * 3.1416); gl += .5 * sin(clamp(x / 1.3, 0., 1.) * 3.1416); } }
		if (art == 3) v.xz += 1.2 * zeit4(2., 6., 17., 22., t) * vec2(sin(t * 1.7 + v.y * .4), cos(t * 1.4 + v.y * .4)) * smoothstep(3., 9., v.y);
	} else if (w == 2) {                                                  // Sonne: Sie zieht sich zusammen, sprengt den Ring und nimmt die Steine mit
		vec3 c = vec3(0., 38., 0.); float zu = s01(20.4, 23.6, t), kn = t < 4.4 ? 0. : 1. - exp(-(t - 4.4) * 2.2), k = kn * (1. - zu), beb = smoothstep(.5, 4.4, t) * step(t, 4.4);
		if (gr == 3) { float s = 1. - .34 * smoothstep(0., 4.3, t) * step(t, 4.4) + .05 * beb * sin(t * 34.); if (t >= 4.4) s = mix(.66 + .80 * (1. - exp(-(t - 4.4) * 3.)) + .5 * exp(-pow((t - 5.) * 1.6, 2.)) + .05 * sin(t * 2.1), 1., s01(18.5, 23., t)); v = c + mom_o.xyz + (v - c) * s; gl += .25 * beb + .8 * exp(-max(t - 4.4, 0.) * 2.4) * step(4.4, t); }
		else if (gr == 1) {
			float i = floor(u * 56. + .5), a = -1.5708 + (i + .5) / 56. * 6.2832, h = zufall(i), h2 = zufall(i + 71.), kk = kn * (1. - s01(20.2 + 2.2 * h, 23.4 + 1.2 * h, t)); vec3 d = vec3(cos(a), sin(a), 0.), ci = c + d * 46., x_ = vec3(1., 0., 0.), z_ = vec3(0., 0., 1.);
			float dr = 6.2832 * s01(4.4, 23.6, t), ki = 1.22 * s01(4.6, 9., t) * (1. - s01(18.5, 23.4, t)), tm = 6.2832 * floor(1. + 2.99 * h2) * s01(4.4, 23.6 + h, t); vec3 ax = normalize(vec3(h - .5, h2 - .5, zufall(i + 13.) - .5));
			float r = 46. + kk * (-14. + 34. * h + 26. * exp(-pow((t - 5.6) * .9, 2.))); vec3 q = v - ci, m = d * r + vec3(0., 0., (h2 - .5) * 16. * kk);
			q = um(um(um(q, ax, tm), z_, dr), x_, ki); n = um(um(um(n, ax, tm), z_, dr), x_, ki); m = um(um(m, z_, dr), x_, ki); v = c + mom_o.xyz + m + q; v += beb * beb * .22 * sin(t * vec3(41., 37., 47.) + i * 2.1); gl += .10 * beb + kk * (.03 + .35 * exp(-max(t - 4.4, 0.) * .30));
		}
		else if (gr == 4) { float x = 6.2832 * s01(4.4, 23.4, t) * (1. + floor(u * 2.99)); vec3 a = normalize(vec3(sin(u * 40.), 2., cos(u * 40.))); v = c + mom_o.xyz + um(v - c, a, x) * (1. + (.7 + 1.2 * zufall(u * 60.)) * k - .2 * beb); n = um(n, a, x); }
		else if (gr == 5) v = piv + (v - piv) * (1. - zeit4(4.35, 4.7, 22., 24.4, t));
	} else if (w == 3) {                                                  // Schneckenhaus: Die Spirale entrollt sich zum Horn, der in den Himmel ragt
		if (gr == 1 || gr == 2) {
			const float G = .165, TE = 17.2788; float ro = 27. / exp(G * TE) * 1.03, a0 = -1.5708 - TE - .25, k = zeit4(3., 10.5, 16., 24., t), m = 1. - .80 * k, ae = a0 + TE; vec2 p = v.xy - vec2(0., 33.);
			float th = TE; if (gr == 1) { float c = u * 150. / 149. * TE + .29; th = atan(p.y, p.x) - a0; th += 6.2832 * round((c - th) / 6.2832); th = min(th, TE + .02); }
			float a = a0 + th, R = ro * exp(G * th), al = dot(p, vec2(cos(a), sin(a))) - R, qu = dot(p, vec2(-sin(a), cos(a))); vec2 mi = cmul(vec2(G, 1.), vec2(G, -m)) / (G * G + m * m);        // (G + i) / (G + i m): das Integral der gestreckten Spirale
			float a2 = ae + (th - TE) * m, de = a2 - a; vec2 f = cmul(mi, vec2(cos(a2), sin(a2))) * R - cmul(mi, vec2(cos(ae), sin(ae))) * ro * exp(G * TE) + vec2(cos(ae), sin(ae)) * ro * exp(G * TE), e = vec2(cos(a2), sin(a2));
			vec2 q = f + e * al + vec2(-e.y, e.x) * qu; vec3 nn = um(n, vec3(0., 0., 1.), de); vec2 mu = vec2(cos(ae), sin(ae)) * ro * exp(G * TE); float ki = -.95 * k + .05 * k * sin(t * .8), c_ = cos(ki), s_ = sin(ki); q -= mu; q = vec2(q.x * c_ - q.y * s_, q.x * s_ + q.y * c_) + mu; nn = um(nn, vec3(0., 0., 1.), ki);
			vec3 z = vec3(q.x, q.y + 33. + 13. * k, v.z); if (gr == 2) { float l = length(v - piv) / 16.; z += k * l * l * 5. * vec3(sin(t * 1.5 + u * 9.), .6 * sin(t * 1.9 + u * 14.), cos(t * 1.3 + u * 11.)); }
			float y = mom_p.x * k + .30 * k * sin(t * .55); v = um(z, vec3(0., 1., 0.), y); n = um(nn, vec3(0., 1., 0.), y); float lauf = th / TE, we = fract(t * .28) * 1.5 - .2; gl += zeit4(.3, 2.5, 20., 25., t) * (.14 + 1.5 * exp(-pow((lauf - we) * 7., 2.)));
		} else if (gr == 3) gl += .25 * zeit4(1., 3., 20., 24., t);
		else if (art == 0 && v.y > 0.) v.xz += .02 * v.y * zeit4(2., 5., 20., 25., t) * vec2(sin(t * 1.6 + piv.x), cos(t * 1.3 + piv.z));
	} else if (w == 4) {                                                  // Glasgarten: Die Scheiben fliegen davon, die Kraniche zeichnet shaders/momentvogel.gdshader
		if (gr == 2) { float ab = 1.8 + 3.4 * clamp(piv.y / 60., 0., 1.) + u * .8, an = 18. + u * 2.6, k = zeit4(ab, ab + .7, an, an + 1.1, t); vec3 d = normalize(piv + vec3(0., 8., 0.)); v += d * 5. * k; v = mix(v, piv * .667 + d * 5., k); gl += .9 * exp(-pow((t - ab) * 2.2, 2.)) + .9 * exp(-pow((t - an - .9) * 2.2, 2.)); }
		else if (gr == 1) { float k = zeit4(1.6, 5., 17., 21., t); v = piv + (v - piv) * (1. - .0 * k); v += normalize(vec3(v.x, max(v.y, 0.) + 6., v.z)) * k * (1.2 + .5 * sin(t * 1.4 + v.y * .15)) * step(length(v.xz), 47.); gl += .22 * k + .5 * exp(-pow((t - 1.4 - v.y / 14.) * 1.4, 2.)); }
		else if (length(v.xz) < 9. || art == 3 && length(v.xz) < 30.) gl += .10 * zeit4(3., 6., 17., 22., t);
	} else if (w == 5) {                                                  // Weltenbaum: Das Laub verglueht im Wirbel und treibt neu aus
		if (art == 3) { float h = fract(geb * 913.7), h2 = fract(geb * 377.1 + piv.x), ab = 2.6 + 3.2 * clamp(1. - piv.y / 75., 0., 1.) + 1.6 * h, an = 15.4 + 3.6 * h2, k = zeit4(ab, ab + 3.4, an, an + 3.4, t), x = 6.2832 * (1. + floor(h * 1.99)) * s01(ab, an + 3.4, t); v.xz *= 1. + k * (.25 + 1.1 * h2); v.y += k * (-14. + 62. * h * h + 5. * sin(t * .8 + h * 20.)); v = um(v, vec3(0., 1., 0.), x); n = um(n, vec3(0., 1., 0.), x); gl += .16 * k + .30 * exp(-pow((t - ab) * .8, 2.)); }
		else if (gr == 3) { float h = zufall(u * 90.), k = zeit4(3. + 3. * h, 9. + 3. * h, 15. + 2. * h, 21. + 3. * h, t), x = 6.2832 * s01(3. + 3. * h, 21. + 3. * h, t); v.y += k * (18. + 46. * h); v.xz *= 1. + k * .5; v = um(v, vec3(0., 1., 0.), x); n = um(n, vec3(0., 1., 0.), x); gl += k * .3; }
		else if (art < 2) gl += .20 * zeit4(1., 4., 12., 17., t) * exp(-pow((v.y - 90. * fract(t * .16)) * .06, 2.)) * smoothstep(-3., 6., v.y);
	} else if (w == 6) {                                                  // Leviathan: Er richtet sich auf, S-foermig wie eine Kobra, und bruellt
		if (gr >= 1) {
			float f = gr == 3 ? .325 : gr == 1 ? u : 0., k = zeit4(2.6, 8., 18.6, 25., t); vec3 C = vec3(5. * sin(5. * f), 3. + 27. * pow(max(sin(3.14159 * clamp(f * .92 + .10, 0., 1.)), 0.), .9) - 4. * smoothstep(.75, 1., f), -mix(78., -82., f));
			const float FA = 21.2, YA = 26.6, LA = 52.; vec3 q = v - C; float s = FA - C.z, kk = max(k, 1e-3), ka = kk * 1.30 / LA, kb = kk * 1.12 / 47., sa = clamp(s, 0., LA), sb = max(s - LA, 0.), pa = ka * sa, ph = pa - kb * sb; if (s < 0.) ph = 0.;
			vec2 b = s < 0. ? vec2(s, 0.) : vec2(sin(pa) / ka + (sin(pa) - sin(ph)) / kb, (1. - cos(pa)) / ka + (cos(ph) - cos(pa)) / kb);      // vorwaerts, hoch
			if (gr == 4) { float mu = zeit4(7.4, 8.6, 10.8, 12., t) * .50 + .05 * k * sin(t * 2.); vec3 j = C + vec3(0., .4, -3.); q = um(v - j, vec3(1., 0., 0.), -mu) + j - C; n = um(n, vec3(1., 0., 0.), -mu); }
			if (gr == 1) q.x *= 1. + .05 * k * sin(t * 1.7);
			if (gr == 3) q *= 1. + k * .10 * pow(.5 + .5 * sin(t * 5.), 4.);
			q.y += (C.y - YA) * (1. - .8 * k); float nick = ph + (gr == 2 || gr == 4 ? -.62 * k + .50 * zeit4(7.4, 8.6, 10.8, 12., t) : 0.); q = um(q, vec3(1., 0., 0.), nick); n = um(n, vec3(1., 0., 0.), nick);
			vec3 z = vec3(C.x * (1. - .5 * k), YA + b.y, FA - b.x) + q; float hi = smoothstep(0., -60., s), vo = clamp(s / 99., 0., 1.); z.x += k * (hi * 10. * sin(t * 1.2 - s * .07) + vo * vo * 7. * sin(t * .75 - s * .02)); z.y += k * hi * (6. + 5. * sin(t * 1.2 - s * .07 + 1.));
			float y = mom_p.x * k * smoothstep(0., 70., s); vec3 m = vec3(C.x, 0., FA); z = m + um(z - m, vec3(0., 1., 0.), y); n = um(n, vec3(0., 1., 0.), y); v = z; gl += gr == 3 ? 1.1 * zeit4(.2, 3., 20., 26., t) * pow(.5 + .5 * sin(t * 5.), 3.) : .05 * k;
			v.y += .10 * sin(t * 43. + u * 60.) * smoothstep(.3, 2.6, t) * (1. - smoothstep(2.6, 5., t));
		} else if (art == 6) v.y += 3. * zeit4(2., 6., 20., 26., t) * smoothstep(2., 9., v.y);
	} else if (w == 7) {                                                  // Dreimaster: bricht aus der Welle, faehrt eine Runde durch die Luft, kehrt in ihren Kamm zurueck
		if (gr == 1 || gr == 2) { vec3 c = vec3(0., 15., -4.); float k = zeit4(2., 6., 36., 41., t); if (gr == 2) { float bau = clamp((v.y - piv.y) * -.11, 0., 1.); v.z -= k * 2.3 * sin(3.1416 * min(bau * .9 + .06, 1.)) * (1. + .15 * sin(t * 3. + u * 20.)); gl += k * .10; } v = c + mom_o.xyz + qdreh(mom_q, v - c); n = qdreh(mom_q, n); gl += k * .02; v.y += .12 * sin(t * 38.) * smoothstep(.2, 2.4, t) * (1. - smoothstep(2.4, 3.6, t)); }
		else if (gr == 3) { float k = zeit4(4., 10., 32., 39.5, t); v.y = mix(v.y, v.y * .28 + 1.6 * sin(v.x * .16 + t * 1.6) * smoothstep(2., 12., v.y), k); v.z -= k * 9. * smoothstep(0., 30., v.y); gl += .30 * exp(-pow((t - 2.8) * 1.1, 2.)) + .30 * exp(-pow((t - 40.4) * 1.1, 2.)); }
		else if (gr == 4) { float h = zufall(piv.x * 3.1 + piv.z), k = zeit4(2.3 + h * .4, 3.6 + h, 37. + 2. * h, 41. + h, t); vec3 d = normalize(vec3(zufall(piv.x) - .5, .55 + .5 * h, zufall(piv.z + 9.) - .5)); v = piv + um(v - piv, d, 6.2832 * s01(2.3, 42., t) * 3.) * (1. - .25 * k) + d * k * (14. + 34. * h) + vec3(0., k * 2.5 * sin(t * .7 + h * 30.), 0.); gl += k * .25; }
	}
}
