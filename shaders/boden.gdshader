shader_type spatial;
render_mode skip_vertex_transform, cull_disabled;
#include "welt.gdshaderinc"
global uniform sampler2DArray boden_tex : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 p_; varying float h_; varying float a_; varying vec2 r_;

void vertex() { float la = 0.; vec2 lr = vec2(1., 0.);
	vec3 v = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; p_ = v.xz;
	h_ = hoehe(p_, wahrheit(p_)); v.y = h_ + min(VERTEX.y, 0.) * 1.;
	VERTEX = (VIEW_MATRIX * vec4(biege(v, la, lr), 1.)).xyz; NORMAL = vec3(0., 1., 0.);
	a_ = la; r_ = lr;
}
vec4 schicht(vec2 uv, float l) { return texture(boden_tex, vec3(uv, l)); }
// aw: Anteile der drei Richtungen. Am Steilhang von der Seite projiziert, sonst zoegen sich die Muster in die Laenge
vec4 doppelt(vec2 p, float s, float l, vec3 aw) { vec4 a = schicht(p / s, l), b = schicht(p.yx / (s * 5.3) + .37, l); float k = smoothstep(.93, .45, aw.y);
	if (k > 0.) { vec4 c = (schicht(vec2(p.y, -h_) / s, l) * aw.x + schicht(vec2(p.x, -h_) / s, l) * aw.z) / max(aw.x + aw.z, 1e-3); a = mix(a, c, k); }
	return vec4(a.r * (b.r * .9 + .4), mix(a.g, b.g, .35), a.ba + (b.ab - .5) * .6); }

void fragment() {
	if (jenseits(p_)) discard;
	Ort o = wahrheit(p_); vec4 W = o.W, V = o.V; float leer = leere(W, V);
	float e = 1.2; vec3 n = normalize(vec3(misch(p_ - vec2(e, 0.), W, V) - misch(p_ + vec2(e, 0.), W, V), 2. * e, misch(p_ - vec2(0., e), W, V) - misch(p_ + vec2(0., e), W, V)));
	vec3 fp = vec3(p_.x, h_, p_.y); vec3 ng = normalize(cross(dFdy(fp), dFdx(fp))); ng *= sign(ng.y + 1e-5);
	n = normalize(mix(n, ng, smoothstep(.02, .25, o.rand)));
	float steil = 1. - n.y; vec4 m = texture(maske_tex, (p_ + .5) / L_WELT), m2 = texture(maske2_tex, (p_ + .5) / L_WELT);
	float gross = texture(rausch_tex, p_ / 310.).r, mittel = texture(rausch_tex, p_ / 71. + .3).r;
	vec3 aw = pow(abs(n), vec3(4.)); aw /= aw.x + aw.y + aw.z;
	vec4 fels = schicht(vec2(p_.y, -h_) / 15., 3.) * aw.x + schicht(vec2(p_.x, -h_) / 15., 3.) * aw.z + schicht(p_ / 15., 3.) * aw.y;
	vec3 alb = vec3(0.), em = vec3(0.); vec2 dn = vec2(0.); float ro = 0., ao = 1.;
	float sicht = length(VERTEX);
	if (W.x > .002) {                                                     // Nord
		vec4 s = doppelt(p_, 11., 0., aw), i = schicht(p_ / 13., 1.); float f = smoothstep(.24, .42, steil + (fels.g - .5) * .3 - m.r * .05), eis = smoothstep(3.2, .8, h_ + s.g * 2.) * (1. - f);
		vec3 c = mix(vec3(.74, .84, .95) * (.7 + .4 * s.r), vec3(.10, .135, .19) * (fels.r * 1.7), f); c = mix(c, vec3(.12, .38, .56) * (i.r + .3), eis * .8); c = mix(c, vec3(.25, .5, .72), m.r * .35 * (1. - f));
		alb += c * W.x; ro += mix(mix(.62, .8, f), .18, eis) * W.x; dn += mix(s.ba - .5, fels.ba - .5, f) * mix(.8, 1.3, f) * W.x;
		float gl = hash1(floor(p_ * 22.)); em += vec3(.7, .9, 1.) * step(.9965, gl) * (1. - f) * smoothstep(38., 5., sicht) * (.5 + .5 * sin(TIME * 3. + gl * 9e3)) * 2.5 * W.x;
	}
	if (W.y > .002) {                                                     // Ost
		vec4 s = doppelt(p_, 7., 2., aw); float f = smoothstep(.2, .36, steil + (fels.g - .5) * .25), st = smoothstep(2.3, .9, h_ + (s.g - .5));
		vec3 c = mix(vec3(.075, .15, .02), vec3(.27, .31, .045), smoothstep(.3, .75, gross * .6 + mittel * .5)); c = mix(c, vec3(.52, .2, .22), smoothstep(.62, .78, mittel) * smoothstep(.5, .62, gross) * .55); c *= s.r * 1.5 + .3;
		c = mix(c, vec3(.34, .25, .165) * (fels.r * 1.5 + .15), f); c = mix(c, vec3(.58, .47, .3) * (.8 + .3 * s.r), st);
		alb += c * W.y; ro += .88 * W.y; dn += mix(s.ba - .5, fels.ba - .5, f) * mix(.9, 1.2, f) * W.y;
	}
	if (W.z > .002) {                                                     // Sued
		vec4 s = doppelt(p_, 9., 4., aw); float f = smoothstep(.2, .4, steil); vec3 c = mix(vec3(.052, .044, .044) * (s.r * 2.2), vec3(.085, .05, .042) * (fels.r * 1.9), f); c = mix(c, vec3(.15, .13, .125), smoothstep(.55, .8, gross) * (1. - f) * .6 * s.g);
		float hz = m.b + (1. - s.g) * .32 * step(.02, m.b) - .12; float pu = .75 + .35 * sin(TIME * .8 + gross * 14.) + .2 * sin(TIME * 2.3 + mittel * 20.);
		em += lava(clamp(smoothstep(.36, .98, hz) * (.6 + .3 * pu) * kruste(p_, sicht), 0., 1.)) * 1.1 * W.z; alb += c * W.z; ro += mix(.62, .85, f) * W.z; dn += mix(s.ba - .5, fels.ba - .5, f) * 1.4 * W.z;
	}
	if (W.w > .002) {                                                     // West
		vec4 s = doppelt(p_, 10., 5., aw); float f = smoothstep(.22, .42, steil); vec3 c = vec3(.10, .115, .22) * (s.r * 1.5 + .2); c = mix(c, mix(vec3(.22, .03, .16), vec3(.02, .2, .2), smoothstep(.45, .55, gross)) * (s.g + .4), smoothstep(.5, .62, mittel) * .8); c = mix(c, vec3(.055, .05, .13) * (fels.r * 1.9), f);
		float lauf = .5 + .5 * sin(p_.x * .05 + p_.y * .037 + gross * 12. - TIME * 1.1); float ad = smoothstep(.45, 1., m.a + (s.g - .5) * .5);
		em += mix(vec3(.02, .55, .6), vec3(.55, .12, .9), smoothstep(.35, .65, gross)) * ad * (.12 + pow(lauf, 5.) * 1.9) * W.w; em += vec3(.05, .5, .55) * smoothstep(3.5, .3, h_) * .35 * W.w;
		alb += c * W.w; ro += .7 * W.w; dn += mix(s.ba - .5, fels.ba - .5, f) * 1.1 * W.w;
	}
	if (V.x > .002) {                                                     // Nordost: Sinterterrassen, in jeder Stufe ein Becken
		vec4 s = doppelt(p_, 8., 5., aw), g = doppelt(p_, 6., 2., aw); float f = smoothstep(.05, .22, steil + (s.g - .5) * .08), be = smoothstep(.22, .55, m2.r) * smoothstep(.16, .05, steil);
		float lf = texture(rausch_tex, vec2((p_.x + p_.y) * .19, h_ * .035)).b * .6 + texture(rausch_tex, vec2((p_.x - p_.y) * .5, h_ * .06)).b * .4; vec3 si = mix(vec3(.62, .55, .47), vec3(.36, .52, .52), smoothstep(.35, .65, gross)) * (.35 + .75 * lf) * (.8 + .3 * s.r); si = mix(si, vec3(.74, .47, .34), smoothstep(.60, .75, mittel) * smoothstep(.5, .3, lf) * .55);
		vec3 c = mix(vec3(.10, .22, .09), vec3(.36, .52, .34), smoothstep(.3, .7, mittel)) * (g.r * 1.4 + .25); c = mix(c, vec3(.66, .74, .78) * (.75 + .3 * s.r), smoothstep(.56, .70, gross * .7 + g.g * .3)); c = mix(c, vec3(.78, .42, .50), smoothstep(.64, .74, texture(rausch_tex, p_ / 37.).r + (g.g - .5) * .3) * .5); c = mix(c, si, f);
		vec2 w = vec2(texture(rausch_tex, p_ / 9. + TIME * .02).r - texture(rausch_tex, p_ / 9. + .04 + TIME * .02).r, texture(rausch_tex, p_ / 7. - TIME * .017).r - texture(rausch_tex, p_ / 7. + .04 - TIME * .017).r); vec3 wa = mix(vec3(.16, .66, .60), vec3(.01, .22, .34), smoothstep(.35, 1., m2.r + (gross - .5) * .5)); c = mix(c, wa * .8, be);
		alb += c * V.x; ro += mix(mix(.85, .5, f), .05, be) * V.x; dn += mix(mix(g.ba - .5, s.ba - .5, f) * 1., w * .8, be) * V.x; em += (wa * be * .14 + vec3(.3, .6, .6) * f * lf * .05) * V.x;
	}
	if (V.y > .002) {                                                     // Suedost: Weizenland, gebaenderter Sandstein
		vec4 s = doppelt(p_, 7., 2., aw); float f = smoothstep(.22, .40, steil + (fels.g - .5) * .2); float fe = m2.g;
		float bn = texture(rausch_tex, vec2(h_ * .031 + gross * .10, .2)).r * .6 + texture(rausch_tex, vec2(h_ * .13 + mittel * .05, .7)).r * .4; vec3 st = mix(mix(vec3(.34, .085, .035), vec3(.74, .30, .10), smoothstep(.32, .52, bn)), vec3(.88, .62, .34), smoothstep(.54, .68, bn)) * (.55 + .7 * fels.r);
		vec3 c = mix(vec3(.17, .13, .03), vec3(.36, .24, .07), smoothstep(.3, .7, mittel)); c = mix(c, vec3(.52, .34, .09) * (.75 + .25 * sin(dot(p_, vec2(.8, .6)) * 2.2 + gross * 9.)), fe * .75); c = mix(c, mix(vec3(.55, .07, .015), vec3(.72, .27, .02), s.g), smoothstep(.55, .68, texture(rausch_tex, p_ / 53. + .6).r + (s.g - .5) * .35) * .85); c *= s.r * 1.3 + .3; c = mix(c, st, f); c = mix(c, vec3(.50, .33, .16) * (.7 + .4 * s.r), smoothstep(2., .7, h_ + (s.g - .5)));
		alb += c * V.y; ro += .86 * V.y; dn += mix(s.ba - .5, fels.ba - .5, f) * mix(.9, 1.2, f) * V.y;
	}
	if (V.z > .002) {                                                     // Suedwest: Kissenlava, Asche, Schwefel
		vec4 s = doppelt(p_, 6., 4., aw), a = doppelt(p_, 9., 5., aw); float f = smoothstep(.16, .4, steil); vec3 c = vec3(.026, .021, .027) * (s.r * 2.2 + .25); c = mix(c, vec3(.105, .088, .098) * (a.r * 1.3), smoothstep(.45, .65, gross + (a.g - .5) * .3) * (1. - f) * .85); c = mix(c, mix(vec3(.42, .13, .03), vec3(.55, .42, .06), s.g), smoothstep(.16, .5, m2.b + (mittel - .5) * .4) * .45); c = mix(c, vec3(.35, .02, .06) * s.r, smoothstep(.66, .76, mittel) * .8);
		float hg = smoothstep(.42, 1., m2.b), hz = hg * .80 + (1. - s.g) * .40 * smoothstep(.02, .5, hg) - .16, pu = .72 + .28 * sin(TIME * .55 + gross * 15.) + .16 * sin(TIME * 1.9 + mittel * 22.); em += lava(clamp(smoothstep(.34, 1., hz) * (.55 + .35 * pu), 0., 1.)) * vec3(1., .72, .9) * V.z;
		alb += c * V.z; ro += mix(.36, .6, f) * V.z; dn += mix(s.ba - .5, fels.ba - .5, f * .5) * 1.2 * V.z;
	}
	if (V.w > .002) {                                                     // Nordwest: gefrorene Wellen, Sternenstaub
		vec4 i = schicht(p_ / 17., 1.), s = doppelt(p_, 10., 0., aw); float ka = smoothstep(9., 34., h_ + (s.g - .5) * 9.), f = smoothstep(.16, .5, steil); vec3 c = mix(vec3(.022, .030, .125), vec3(.07, .15, .46), ka) * (.6 + .7 * i.r); c = mix(c, vec3(.55, .62, .92) * (.7 + .35 * s.r), smoothstep(.50, .66, gross * .6 + s.g * .4) * (1. - f) * .85); c = mix(c, vec3(.13, .36, .80), f * .45);
		float gl = hash1(floor(p_ * 14.)), tau = .5 + .5 * sin(TIME * (1. + 2. * fract(gl * 91.)) + gl * 9e3); em += mix(vec3(.6, .7, 1.), vec3(1., .6, .95), fract(gl * 331.)) * step(.9955, gl) * smoothstep(60., 6., sicht) * tau * 3. * V.w;
		em += vec3(.20, .24, .95) * smoothstep(.35, 1., m2.a) * (.16 + .30 * pow(.5 + .5 * sin(p_.x * .04 - p_.y * .05 + gross * 9. - TIME * .8), 3.)) * V.w + vec3(.08, .22, .75) * ka * f * .16 * V.w;
		alb += c * V.w; ro += mix(.16, .55, smoothstep(.5, .66, gross * .6 + s.g * .4)) * V.w; dn += mix(i.ba - .5, s.ba - .5, .5) * .7 * V.w;
	}
	if (leer > .002) {                                                    // noch ungeboren: Papier mit Hoehenlinien
		float q = h_ / 1.1, li = 1. - smoothstep(.5, 1.9, abs(fract(q) - .5) / max(fwidth(q), 1e-4)), k = texture(rausch_tex, p_ / 6.).b;
		vec3 c = vec3(.66, .645, .61) * (.9 + .16 * k); c = mix(c, vec3(.32, .33, .38), li * (.45 + .5 * k) * smoothstep(900., 120., sicht)); 
		float l = length(p_), an = atan(p_.y, p_.x), dicke = fwidth(l) * 1.2 + .02, ti = 0.;                    // Windrose am Geburtsort
		for (int i = 0; i < 5; i++) ti = max(ti, 1. - smoothstep(dicke, dicke * 2., abs(l - vec4(3., 9., 9.5, 13.)[min(i, 3)])));
		float se = abs(mod(an + PI / 8., PI / 4.) - PI / 8.), hz = step(.5, abs(mod(round(an / (PI / 4.)), 2.))); float sp = mix(12.6, 7.6, hz); float ra = sp * .16 / (.16 * cos(se) + (1. - .16) * sin(se) * 1.9 + .0001);
		float in_ = smoothstep(dicke, -dicke, l - ra) * step(.0, l); float halb = step(0., mod(an + PI / 8., PI / 4.) - PI / 8.); ti = max(ti, in_ * mix(.18, .85, halb)); ti = max(ti, 1. - smoothstep(dicke, dicke * 2., abs(l - ra)));
		ti = max(ti, step(abs(fract(an / TAU * 72.) - .5), .06) * step(9.5, l) * step(l, 13.) * .8);
		c = mix(c, vec3(.17, .18, .24), ti * (.75 + .25 * k) * smoothstep(60., 20., sicht));
		c *= mix(1., .72 + .28 * step(.35 + .5 * k, fract((p_.x + p_.y) * .9)), smoothstep(.12, .45, steil) * smoothstep(260., 40., sicht)); // Schraffur
		alb += c * leer; ro += .95 * leer;
	}
	vec3 nn = normalize(n + vec3(dn.x, 0., dn.y) * 1.7 * smoothstep(900., 60., sicht * .8));
	float band = pow(o.rand, 3.); em += FARBE[o.neu] * band * (.25 + 1.7 * pow(texture(rausch_tex, p_ / 23. - TIME * .03).g, .7) * step(.0, band));
	float saum = smoothstep(FERN - 140., FERN, distance(p_, spieler.xz)) * step(abs(kruemm) * FERN, PI); em += FARBE[o.neu] * saum * .6;
	em += alb * (vec3(.07, .11, .18) * W.x + vec3(.10, .16, .34) * W.w + vec3(.12, .07, .08) * V.z + vec3(.08, .09, .22) * V.w);      // Streulicht: Schattenhaenge sollen nicht ins Schwarze kippen
	ALBEDO = alb; ROUGHNESS = ro; SPECULAR = .4; EMISSION = schub(em, OUTPUT_IS_SRGB); AO = clamp(.55 + .6 * mix(1., fels.g, steil), 0., 1.);
	NORMAL = normalize(mat3(VIEW_MATRIX) * drehe(nn, a_, r_));
}
