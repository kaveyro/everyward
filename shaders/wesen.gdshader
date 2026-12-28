shader_type spatial;
// Alles, was auf dem Boden waechst, gebaut ist oder schwebt.
render_mode skip_vertex_transform, cull_disabled, diffuse_burley;
#include "welt.gdshaderinc"
#include "moment.gdshaderinc"
uniform int wahr = 0;            // zu welcher Wahrheit es gehoert
uniform int klasse = 0;          // 0 Boden, 1 Bauwerk, 2 schwebend
uniform float dauer = 2.4;
uniform sampler2D karten : filter_linear_mipmap_anisotropic;
varying vec3 nf; varying vec3 lf; varying float glut; varying float same; varying float a_; varying vec2 r_; varying flat int art;
varying vec2 pw;

void vertex() { float la = 0.; vec2 lr = vec2(1., 0.);
	vec3 o = MODEL_MATRIX[3].xyz; mat3 B = mat3(MODEL_MATRIX); vec2 p = o.xz; pw = p;
	same = hash1(floor(mod(p + .5, L_WELT)));
	float g = wuchs(p, wahr, dauer * (.8 + .5 * same)); vec3 v = VERTEX, n = NORMAL; float ar = UV2.y; art = ar > 1.5 ? int(ar + .5) : 0;
	float s0 = clamp((g * 1.3 - CUSTOM0.w) / .3, 0., 1.), u = s0 - 1.; float s = klasse == 1 ? 1. + u * u * u : 1. + 2.7 * u * u * u + 1.7 * u * u;
	v = CUSTOM0.xyz + (v - CUSTOM0.xyz) * s; glut = s0 * (1. - s0) * 4.;
	if (klasse == 1 && int(mom.w + .5) == wahr && mom.w > -.5 && distance(p, mom.xy) < 60.) moment(wahr, mom.z, UV, art, CUSTOM0.xyz, CUSTOM0.w, v, n, glut);
	if (g <= .001) v = vec3(0.);
	float wi = ar < 1.01 ? ar : (art == 3 ? .18 : 0.); float ph = same * 6.28;
	vec3 wl = B * v;
	if (wi > 0.) { float l = TIME * (wahr == 3 || wahr > 5 ? .7 : 1.5) + p.x * .05 + p.y * .04; float st = length(B[0]); wl.xz += wi * st * (wahr == 3 ? .55 : wahr == 6 ? .42 : .3) * vec2(sin(l + ph + v.y * .35), cos(l * .83 + ph + v.x * .4)); if (art == 3) wl += wi * .35 * st * sin(TIME * 3.1 + v.x * 7. + v.z * 5.); }
	if (art == 4) { float pu = sin(TIME * 1.15 + ph), y = clamp(-VERTEX.y / 34., 0., 1.), r = 1. + (VERTEX.y > -9. ? .10 * pu * (1. - clamp(VERTEX.y / 9., -.6, 1.)) : .06 * pu); wl.xz *= r; wl.y += pu * 1.1; wl.xz += 3.4 * y * y * vec2(sin(TIME * .8 + VERTEX.y * .16 + ph), cos(TIME * .66 + VERTEX.y * .14 + ph)); }
	if (art == 6) { float hh = max(VERTEX.y - CUSTOM0.y, 0.); wl.xz += length(B[0]) * .10 * hh * vec2(sin(TIME * .6 - hh * .5 + ph), cos(TIME * .47 - hh * .43 + ph)); }   // Rauch
	lf = wl; nf = B * n; nf = dot(nf, nf) > 1e-12 ? normalize(nf) : vec3(0., 1., 0.); float yo;
	if (klasse == 2) yo = o.y + (wahr == 1 || wahr == 4 ? 0. : 3.5 * sin(TIME * .35 + ph));
	else { Ort w = wahrheit(p); yo = hoehe(p, w) + o.y; }
	vec3 welt; vec3 nw;
	if (klasse == 1) { welt = biege(vec3(o.x, yo, o.z) + wl, la, lr); nw = drehe(nf, la, lr); }
	else { welt = biege(vec3(o.x, yo, o.z), la, lr) + drehe(wl, la, lr); nw = drehe(nf, la, lr); }
	float lo_ = distance(p, spieler.xz) * abs(kruemm); if (lo_ > (klasse == 1 ? 2.85 : 3.1) || (abs(kruemm) * FERN < PI && distance(p, spieler.xz) > FERN - 25.)) welt = vec3(spieler.x, -1e5, spieler.z);
	VERTEX = (VIEW_MATRIX * vec4(welt, 1.)).xyz; NORMAL = normalize(mat3(VIEW_MATRIX) * nw);
	a_ = la; r_ = lr;
}
void fragment() {
	if (klasse == 0) { float na = length(VERTEX); if (na < 2.4 && na < .7 + 1.7 * hash1(floor(FRAGCOORD.xy))) discard; }   // was am Auge klebt, loest sich auf
	vec4 cl = clamp(COLOR, 0., 1.); vec3 c = cl.rgb * cl.rgb; float ao = cl.a, e = max(UV2.x, 0.);      // Kantenglaettung rechnet ueber den Dreiecksrand hinaus, unter null gaebe das schwarze Punkte
	 vec3 em = vec3(0.); float ro = .8; vec3 N = dot(NORMAL, NORMAL) > 1e-6 ? NORMAL : VIEW;      // gegenlaeufige Normalen heben sich auf, das gaebe schwarze Punkte
	if (art == 6) {                                                       // Rauch aus den Schloten
		float f = texture(rausch_tex, UV * .42 + vec2(same * 3. + c.r * 7., TIME * .045)).r * .65 + texture(rausch_tex, UV * 1.3 + vec2(same, TIME * .10)).r * .45, l = length(UV * 2. - 1.); if (f + (1. - l) * .9 < .62 || l > 1.) discard;
		c *= .6 + 1.4 * f; ro = 1.; em = lava(clamp(e * f * 1.2, 0., 1.)) * .9 + vec3(.20, .030, .022) * f * f * .45; e = 0.; N = normalize(N + vec3(UV * 2. - 1., .6).xyz * vec3(1., -1., 1.));
	}
	if (art == 3) {                                                       // Karten: Bluete, Laub
		vec2 k = clamp(UV, .01, .99) * .5 + (wahr == 1 ? (c.g > c.r ? vec2(.5, 0.) : vec2(0.)) : wahr == 4 ? (c.b > c.g * .97 || c.r > c.g ? vec2(0.) : vec2(.5, 0.)) : wahr == 5 ? (fract(c.r * 53. + c.g * 91.) < .55 ? vec2(.5, .5) : vec2(0., .5)) : vec2(0., .5)); vec4 t = texture(karten, k);
		if (t.a < .45) discard;
		if (wahr == 1 && c.g < c.r) { float q = fract(same * 7.31); vec3 ton = q < .45 ? vec3(1.) : q < .7 ? vec3(1.02, 1.5, 1.35) : q < .88 ? vec3(.72, .62, 1.75) : vec3(1.15, 1.35, .35); c = min(c * ton, vec3(1.)); }
		c *= t.rgb * 1.15; if (!FRONT_FACING) N = -N; BACKLIGHT = c * .75; ro = .9;
	}
	if (art == 2) {                                                       // Wasser- oder Lavafall
		float f = texture(rausch_tex, vec2(UV.x * .22 + same, UV.y * 1.3 - TIME * .16)).r * .7 + texture(rausch_tex, vec2(UV.x * .6, UV.y * 3. - TIME * .4)).b * .5; float rd = 1. - abs(UV.x * 2. - 1.);
		if (f * (.35 + rd) * (1.25 - UV.y) < .33 * smoothstep(-.2, 1., UV.y) + .1) discard;
		if (wahr == 2) { em = lava(clamp(f * 1.3 - UV.y * .35, 0., 1.)) * 2.2; c = vec3(.02); } else { c = vec3(.75, .9, .95); em = vec3(.25, .4, .45) * f * .5; ro = .3; }
		e = 0.;
	}
	float rim = pow(clamp(1. - abs(dot(normalize(N), VIEW)), 0., 1.), 3.);
	if (wahr == 0 && art != 5) {
		float ho = nf.y * (FRONT_FACING ? 1. : -1.); float blau = smoothstep(.06, .3, c.b - c.r); float r = texture(rausch_tex, (lf.xz + lf.y * .4) / 5.).r;
		if (art == 0) c = mix(c, vec3(.8, .88, .97), smoothstep(.42, .62, ho + (r - .5) * .5) * (klasse == 2 ? .3 : .8) * (1. - blau * .45));
		ro = mix(.85, .16, blau); em += vec3(.12, .5, .85) * blau * (rim * .55 + .10 * (1. - ao) + .05 + .16 * smoothstep(.56, .6, r) * (1. - rim)); SPECULAR = .6; BACKLIGHT = vec3(.05, .2, .3) * blau;
	}
	if (wahr == 1 && art == 0) { float r = texture(rausch_tex, (lf.xz + lf.y) / 3.).r; c *= .75 + .5 * r; ro = .75; if (klasse != 1) c = mix(c, vec3(.09, .16, .025), smoothstep(.45, .8, nf.y + r * .4 - .2) * step(c.r, .3) * .75); BACKLIGHT = c * .3 * step(.01, UV2.y); }
	if (wahr == 2) {
		float r = texture(rausch_tex, vec2(lf.x + lf.z, lf.y) / 6. + same).g, k = 1. - smoothstep(.0, .055, r); float pu = .6 + .4 * sin(TIME * 1.4 + lf.y * .5 + same * 20.);
		if (e < .02 && art == 0) em += lava(k * pu * (klasse == 1 ? .35 : .75) * smoothstep(9., 0., lf.y * (klasse == 1 ? .3 : 1.))) * 1.3; ro = klasse == 1 ? .6 : .42; if (art == 0 && e > .0) { em += lava(clamp(e * .55 * (klasse == 0 ? exp(-lf.y * 1.1) : 1.), 0., 1.)) * 1.5; e = 0.; } em += vec3(.5, .06, .01) * rim * .18;
	}
	if (wahr == 3) {
		float pu = .55 + .45 * sin(TIME * 1.3 - lf.y * .55 + same * 12.); ro = .38; em += c * rim * 1.1 + c * .07; em += c * e * pu * 1.2; e *= .55; BACKLIGHT = c * .5;
		float q = fract(same * 5.77); if (klasse == 0) { vec3 k = q < .4 ? vec3(1.) : q < .7 ? vec3(.5, .8, 1.6) : vec3(1.5, .55, .9); c *= k; em *= k; }
	}
	if (wahr == 4 && art != 5) {                                          // Glas und Tau: schillernder Rand
		float blau = smoothstep(.05, .22, c.b - c.r) * float(art == 0 || UV2.y < 1.01) * step(float(art), 1.); vec3 sch = .5 + .5 * cos(6.28 * (dot(normalize(N), VIEW) * 1.3 + vec3(.0, .33, .67)) + lf.y * .4); em += (sch * rim * .55 + vec3(.25, .8, .75) * (.04 + .08 * (1. - ao))) * blau; ro = mix(ro, .10, blau); SPECULAR = .6; if (art != 3) { BACKLIGHT = c * .55; em += vec3(.6, .8, .8) * rim * .10; }
	}
	if (wahr == 5 && klasse == 1 && art == 3 && mom.w > 4.5 && mom.w < 5.5) { float neu = smoothstep(13., 16., mom.z) * (1. - smoothstep(20.5, 24.6, mom.z)); c = mix(c, vec3(.10, .42, .05) * (.35 + 1.6 * dot(c, vec3(.4))), neu); }      // junges Laub nach dem Feuer
	if (wahr == 5) { if (art == 3) BACKLIGHT = c * 1.15; else if (art == 0) { float r = texture(rausch_tex, vec2(lf.x + lf.z, lf.y * .22) / 2.6).r; c *= .55 + .9 * r; ro = .82; BACKLIGHT = c * .5 * step(.01, e + UV2.y); } }
	if (wahr == 6 && art != 6) {
		float dk = smoothstep(.12, .04, max(c.r, max(c.g, c.b))), r = texture(rausch_tex, vec2(lf.x + lf.z, lf.y) / 5. + same).g, pu = .55 + .45 * sin(TIME * 1.1 - lf.y * .6 + same * 15.); if (art == 0) em += lava((1. - smoothstep(0., .045, r)) * dk * pu * .7 * smoothstep(7., 0., lf.y)); ro = mix(.55, .32, dk);
		if (klasse == 1 && dk < .5 && c.g > .1) { c *= .65 + .6 * texture(rausch_tex, (lf.xz + lf.y) / 7.).r; em += vec3(1., .07, .06) * (rim * .16 + smoothstep(12., 0., lf.y) * .025); } if (e > 0.) { float hb = klasse == 1 && UV2.y < 1.5 && c.r > .5 && c.g < .2 ? (.10 + .55 * pow(.5 + .5 * sin(TIME * 2.3), 4.) + .25 * pow(.5 + .5 * sin(TIME * 2.3 - .8), 6.)) * (.25 + 1.5 * smoothstep(.10, .0, texture(rausch_tex, vec2(lf.x + lf.z, lf.y) / 13.).g) + .5 * r) : .7 + .3 * pu; em += c * e * hb * 1.4; e = 0.; } em += vec3(.7, .05, .10) * rim * .12; BACKLIGHT = c * .4;
	}
	if (wahr == 7) {
		float blau = smoothstep(.10, .35, c.b - c.r), gl = hash1(floor(lf.xz * 5. + lf.y * 3.7)); em += c * (rim * .8 + .06) * blau + vec3(.30, .30, 1.) * rim * .18; em += vec3(.7, .75, 1.) * step(.996, gl) * blau * (.5 + .5 * sin(TIME * 2. + gl * 9e3)) * 1.6; ro = mix(.65, .14, blau); SPECULAR = .6; BACKLIGHT = c * .5 * blau; e *= .75 + .25 * sin(TIME * .9 + same * 11. + lf.x * .7);
	}
	if (art == 5) { float r = texture(rausch_tex, (lf.yz + lf.xy) / 9.).g; float bl = smoothstep(.0, .05, r); em += c * e * (.35 + 1.1 * bl) * (wahr == 0 ? .62 : wahr == 4 ? .75 : 1.2); if (wahr == 0) em *= vec3(.55, .8, 1.) + .5 * (c - .5); c *= .3; e = 0.; ro = .1; }
	em += c * e * 1.7; em += FARBE[wahr] * max(glut, 0.) * (.5 + rim) * 1.6;
	ALBEDO = c; AO = ao; AO_LIGHT_AFFECT = .45; ROUGHNESS = ro; EMISSION = schub(max(em, vec3(0.)), OUTPUT_IS_SRGB); NORMAL = normalize(N);
}
