// Die acht Himmel, benutzt von himmel.gdshader und (als Nebelfarbe im Browser) von ausgabe.gdshader
// Rauschen ueber atan(): Faktoren sind n / TAU, sonst laeuft eine Naht durch den Himmel
uniform vec4 alt_ = vec4(0.); uniform vec4 neu_ = vec4(0.); uniform vec4 alt2_ = vec4(0.); uniform vec4 neu2_ = vec4(0.); uniform float lauf = 1.; uniform vec3 wohin = vec3(0., 0., -1.);
uniform vec3 sonne = vec3(0., .4, -1.);
vec3 himmel(int i, vec3 d, bool grob) {
	float y = max(d.y, 0.), sd = dot(d, sonne), s = max(sd, 0.); vec3 c; vec2 pl = d.xz / (y + .12);
	if (i == 0) {
		c = mix(vec3(.17, .34, .50), vec3(.006, .022, .075), pow(y, .36)); c += vec3(1., .72, .5) * (pow(s, 6.) * .20 + (grob ? 0. : pow(s, 1400.) * 14.)) ;
		vec3 au = vec3(0.); int n = grob ? 5 : 16; float st = float(n);                                       // Nordlicht
		for (int k = 0; k < n; k++) { float h = (float(k) + (grob ? .5 : hash1(d.xy * 900.) * .8)) / st; vec2 q = d.xz / (y + .06) * (.55 + h * .4); float w = r3(q * .06 + vec2(TIME * .0025, 0.)); float b = abs(r3(q * .045 + w * .22 + vec2(0., TIME * .0018)) - .5); float v = smoothstep(.05, .0, b) * (.35 + r3(vec2(q.x * .5 + w, q.y * .5)) * 1.1); au += mix(vec3(.05, 1., .45), vec3(.5, .15, 1.), h * 1.1) * v * exp(-h * 1.6); }
		c += au / st * 2.6 * smoothstep(.05, .3, y); if (!grob) c += sterne(d, .992) * smoothstep(.15, .6, y) * .9;
	} else if (i == 1) {
		c = mix(vec3(.92, .52, .33), vec3(.07, .24, .62), pow(y, .42)); c = mix(c, vec3(1., .5, .42), exp(-y * 7.) * .45); c += vec3(1., .72, .4) * (pow(s, 6.) * .26 + pow(s, 90.) * .35 + (grob ? 0. : pow(s, 2600.) * 22.));
		float f = r3(pl * .045 + TIME * .0012) * .65 + r3(pl * .13 - TIME * .001) * .28 + r3(pl * .37) * .12, f2 = r3((pl + sonne.xz * .8) * .045 + TIME * .0012) * .65 + r3((pl + sonne.xz * .5) * .13 - TIME * .001) * .28 + .06; float w = smoothstep(.5, .72, f) * smoothstep(.02, .2, d.y);
		vec3 wc = mix(vec3(.42, .36, .55), vec3(1.05, .80, .66), clamp(.55 + (f - f2) * 5., 0., 1.)) + vec3(1., .6, .3) * pow(s, 8.) * .8; c = mix(c, wc, w * .92);
	} else if (i == 2) {
		c = mix(vec3(.36, .062, .018), vec3(.022, .009, .014), pow(y, .34)); float ra = acos(clamp(sd, -1., 1.)); 
		float f = r3(pl * .04 + vec2(TIME * .002, 0.)) * .65 + r3(pl * .11 + TIME * .003) * .4; float w = smoothstep(.42, .75, f); c = mix(c, mix(vec3(.05, .025, .025), vec3(.42, .085, .02), smoothstep(.62, .42, f) + pow(s, 4.) * .5), w * .85 * smoothstep(0., .15, d.y));
		float kr = .5 + .5 * r3(vec2(atan(d.y - sonne.y, d.x - sonne.x + d.z - sonne.z) * .477465, TIME * .004)); c += vec3(1., .38, .1) * exp(-max(ra - .115, 0.) * 11.) * kr * 1.6 * step(.112, ra) + vec3(1., .75, .4) * smoothstep(.009, .0, abs(ra - .115)) * (grob ? .5 : 5.); c = mix(vec3(.006, .003, .004), c, smoothstep(.108, .113, ra));
	} else if (i == 4) {                                                  // Tauen: Halo, Nebensonnen, Eiswolken
		c = mix(vec3(.52, .66, .68), vec3(.045, .22, .44), pow(y, .40)); c = mix(c, vec3(.95, .46, .54), exp(-y * 4.5) * .75 * (.6 - .4 * sd)); float ra = acos(clamp(sd, -1., 1.));
		float z = r3(vec2(pl.x * .018 + pl.y * .010, pl.y * .11 - pl.x * .05) + TIME * .0006) * .7 + r3(pl * .07) * .3; c = mix(c, vec3(.92, .84, .86), smoothstep(.48, .78, z) * .50 * smoothstep(.02, .25, d.y));
		vec3 h = (ra - vec3(.376, .388, .402)) / .015; c += exp(-h * h) * vec3(.50, .40, .42) * (.55 + .6 * z) + exp(-pow(max(ra - .39, 0.) * 7., 1.)) * step(.39, ra) * .06; h = (ra - vec3(.795, .81, .83)) / .026; c += exp(-h * h) * .13;
		for (int k = -1; k < 2; k += 2) { float w = .425 * float(k) / max(.75, sqrt(1. - sonne.y * sonne.y)); vec3 m = vec3(sonne.x * cos(w) - sonne.z * sin(w), sonne.y, sonne.x * sin(w) + sonne.z * cos(w)); float n = max(dot(d, m), 0.); c += vec3(1., .82, .62) * pow(n, 1100.) * .9 + vec3(.5, .8, 1.) * pow(n, 200.) * .10; }
		c += vec3(1., .88, .74) * (pow(s, 9.) * .06 + pow(s, 400.) * .35 + (grob ? 0. : pow(s, 3200.) * 20.));
	} else if (i == 5) {                                                  // Vergluehen: riesige tiefe Sonne, Strahlen, Wolkenbaenke von unten beleuchtet
		c = mix(vec3(.92, .38, .08), vec3(.06, .07, .24), pow(y, .42)); c = mix(c, vec3(.85, .20, .16), exp(-pow((y - .16) * 7., 2.)) * .35); float ra = acos(clamp(sd, -1., 1.));
		vec3 u = normalize(cross(sonne, vec3(0., 1., 0.))), v = cross(u, sonne); float wi = atan(dot(d, v), dot(d, u)); float st = r3(vec2(wi * .477465, TIME * .003)) * .7 + r3(vec2(wi * 1.750704, .4 - TIME * .004)) * .4; c += vec3(1., .48, .12) * smoothstep(.42, .85, st) * exp(-ra * 1.9) * .50;
		float ba = r3(vec2(atan(d.x, d.z) * .477465 + TIME * .0006, d.y * 2.6)) * .62 + r3(vec2(atan(d.x, d.z) * 1.750704, d.y * 8.)) * .38, ob = r3(vec2(atan(d.x, d.z) * .477465 + TIME * .0006, d.y * 2.6 + .10)) * .62 + r3(vec2(atan(d.x, d.z) * 1.750704, d.y * 8. + .25)) * .38;
		float w = smoothstep(.50, .66, ba) * smoothstep(.01, .10, d.y) * smoothstep(.75, .35, d.y); c = mix(c, mix(vec3(.24, .10, .20), vec3(1.25, .52, .16), clamp(.5 + (ob - ba) * 5. + s * s * .3, 0., 1.)), w * .85);
		float r = ra / .088; vec3 sc = mix(vec3(1., .30, .04), vec3(1., .78, .34), clamp(dot(d, v) / .088 * .5 + .5, 0., 1.)) * 1.7; c = mix(c, sc, smoothstep(1., .96, r) * (grob ? .5 : 1.) * (1. - w * .6)); c += vec3(1., .5, .16) * (exp(-max(r - 1., 0.) * .9) * .40 + pow(s, 5.) * .12);
		if (!grob) c += sterne(d, .994) * smoothstep(.45, .9, y) * .5;
	} else if (i == 6) {                                                  // Abgrund: weit oben das letzte Licht, ringsum Glut
		c = mix(vec3(.21, .026, .022), vec3(.004, .006, .018), pow(y, .30)); float ob = acos(clamp(d.y, -1., 1.)); vec2 q = pl * .22;
		float ka = pow(1. - abs(texture(rausch_tex, q + TIME * .005).g - texture(rausch_tex, q * 1.3 - TIME * .006).g), 11.); c += vec3(.10, .36, .60) * (exp(-ob * 2.6) * .55 + ka * exp(-ob * 1.9) * .75);
		float ra = r3(vec2(atan(d.x, d.z) * .954930, y * .55 - TIME * .006)) * .7 + r3(vec2(atan(d.x, d.z) * 2.546479, y * 1.6 - TIME * .012)) * .35; c = mix(c, vec3(.010, .007, .012), smoothstep(.46, .72, ra) * smoothstep(1., .1, y) * .85); c += vec3(1., .13, .05) * exp(-y * 10.) * smoothstep(.62, .35, ra) * .30;
		for (int k = 0; k < 7; k++) { float f = float(k), a = f * .9 + .3 * sin(f * 5.); vec2 o = vec2(sin(a), cos(a)); float l = dot(d.xz, o), q2 = dot(d.xz, vec2(-o.y, o.x)); c += vec3(.12, .30, .55) * smoothstep(.055, .0, abs(q2 - .05 * sin(f))) * step(0., l) * smoothstep(.1, .9, y) * .14 * (.6 + .4 * sin(TIME * .3 + f * 2.)); }
		if (!grob) c += sterne(d + vec3(0., TIME * .002, 0.), .9955) * vec3(1., .35, .3) * 1.1;
	} else if (i == 7) { c = traum(d, grob);
	} else {
		c = mix(vec3(.025, .17, .25), vec3(.02, .014, .08), pow(y, .5)); c = mix(c, vec3(.28, .10, .42), exp(-y * 5.) * .5 * (.5 + .5 * dot(d.xz, vec2(-.8, .5))));
		vec2 q = pl * .16; float ka = pow(1. - abs(texture(rausch_tex, q + TIME * .004).g - texture(rausch_tex, q * 1.3 - TIME * .005).g), 14.); c += vec3(.12, .62, .66) * ka * .34 * smoothstep(.15, .9, y);     // Licht von der Oberflaeche
		vec3 mo = normalize(sonne); float ra = acos(clamp(sd, -1., 1.)); vec3 u = normalize(cross(mo, vec3(0., 1., 0.))), v = cross(u, mo); vec2 m = vec2(dot(d, u), dot(d, v)) / .17; float l = length(m);
		vec3 mc = vec3(0.); float da = 0.; if (sd > 0.) { if (l < 1.) { vec3 n = vec3(m, sqrt(1. - l * l)); float li = clamp(dot(n, normalize(vec3(-.6, .45, .5))), 0., 1.); mc = mix(vec3(.45, .75, .85), vec3(.75, .5, .85), r3(m * .18 + vec2(m.y * .4, 0.))) * (li * 1.5 + .03); da = 1.; }
			vec2 rq = vec2(m.x * .96 + m.y * .28, (m.y * .96 - m.x * .28) * 4.2); float rl = length(rq); if (rl > 1.35 && rl < 2.35 && (l > 1. || rq.y < 0.)) { float k = .35 + .65 * r3(vec2(rl * 1.7, .3)); mc = mix(mc, vec3(.6, .7, .95) * k, .75 * smoothstep(1.35, 1.45, rl) * smoothstep(2.35, 2.2, rl)); da = max(da, .75); } }
		c = mix(c, mc * .9 + c * .4, da); c += vec3(.25, .6, .8) * exp(-ra * 3.) * .35; if (!grob) c += sterne(d, .994) * smoothstep(.2, .7, y) * .6 * (1. - da);
	}
	return c;
}
vec3 papier(vec3 d) { float k = texture(rausch_tex, d.xz * 1.5 + d.y).b; vec3 c = mix(vec3(.74, .725, .69), vec3(.50, .54, .60), pow(max(d.y, 0.), .6)); return c * (.95 + .08 * k); }
vec3 ganzer_himmel(vec3 d, bool grob) {
	vec3 dd = normalize(vec3(d.x, max(d.y, -.02), d.z));
	float w = acos(clamp(dot(normalize(vec3(d.x, d.y * .7, d.z)), wohin), -1., 1.)) / PI; float n = grob ? .5 : r3(d.xz * .4 + d.y * .3); float g = lauf * 1.35 - w - n * .22 + .1 * step(.999, lauf); float m = smoothstep(0., .13, g); if (lauf >= .999) m = 1.;
	vec4 q = mix(alt_, neu_, m), q2 = mix(alt2_, neu2_, m); vec3 c = vec3(0.); float su = dot(q, vec4(1.)) + dot(q2, vec4(1.));
	if (kosmos < .995) { for (int i = 0; i < 4; i++) { if (q[i] > .003) c += himmel(i, dd, grob) * q[i]; if (q2[i] > .003) c += himmel(i + 4, dd, grob) * q2[i]; } if (su < .997) c += papier(dd) * (1. - su); }
	float ks = 1. - abs(clamp(g / .13, 0., 1.) * 2. - 1.); if (lauf < .999) c += (neu_.x * FARBE[0] + neu_.y * FARBE[1] + neu_.z * FARBE[2] + neu_.w * FARBE[3] + neu2_.x * FARBE[4] + neu2_.y * FARBE[5] + neu2_.z * FARBE[6] + neu2_.w * FARBE[7]) * pow(ks, 3.) * .8;
	vec3 k = vec3(.004, .005, .012) + milch(d) + (grob ? vec3(0.) : sterne(d, .985) * 1.3); float sd = dot(d, sonne); k += (vec3(1., .8, .55) * (pow(max(sd, 0.), 2500.) * 60. + pow(max(sd, 0.), 40.) * .22));
	float ke = smoothstep(0., 1., kosmos * 1.25 + smoothstep(.02, .3, kosmos) * smoothstep(.5, -.25, d.y)); return mix(c, k, clamp(ke, 0., 1.));
}
