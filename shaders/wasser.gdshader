shader_type spatial;
// Der Spiegel auf Hoehe null: Eis, Wasser, Lava oder leuchtende Milch.
render_mode skip_vertex_transform, cull_disabled;
#include "welt.gdshaderinc"
global uniform sampler2DArray boden_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 tritt = vec4(0., 0., -100., 0.);                            // letzter Schritt: x, z, Zeit
varying vec2 p_; varying float a_; varying vec2 r_;
void vertex() { float la = 0.; vec2 lr = vec2(1., 0.);
	vec3 v = vec3(VERTEX.x + spieler.x, 0., VERTEX.z + spieler.z); p_ = v.xz;
	VERTEX = (VIEW_MATRIX * vec4(biege(v, la, lr), 1.)).xyz; NORMAL = vec3(0., 1., 0.);
	a_ = la; r_ = lr;
}
vec2 wn(vec2 p, float s, float v) { vec2 e = vec2(.35, 0.); vec2 q = p / s + vec2(TIME * v, TIME * v * .6); vec2 k = p / (s * 1.7) - vec2(TIME * v * .8, -TIME * v * .3); e /= s;
	return vec2(texture(rausch_tex, q + e.xy).r - texture(rausch_tex, q - e.xy).r + texture(rausch_tex, k + e.xy).r - texture(rausch_tex, k - e.xy).r, texture(rausch_tex, q + e.yx).r - texture(rausch_tex, q - e.yx).r + texture(rausch_tex, k + e.yx).r - texture(rausch_tex, k - e.yx).r); }
void fragment() {
	if (jenseits(p_)) discard;
	Ort o = wahrheit(p_); vec4 W = o.W; vec4 V = o.V; float leer = leere(W, V); float t = -misch(p_, W, V); float gesp = 0.;
	float sicht = length(VERTEX), ruhig = smoothstep(700., 40., sicht); vec3 alb = vec3(0.), em = vec3(0.); vec2 dn = vec2(0.); float ro = 0., me = 0.;
	float dt = TIME - tritt.z, dl = distance(p_, tritt.xy), ring = sin((dl - dt * 3.2) * 7.) * exp(-abs(dl - dt * 3.2) * 1.6) * exp(-dt * 1.5) * step(0., dt);
	if (W.x > .002) {
		vec4 i = texture(boden_tex, vec3(p_ / 19., 1.)), j = texture(boden_tex, vec3(p_ / 71. + .2, 1.)), s = texture(boden_tex, vec3(p_ / 13., 0.)); float sch = smoothstep(.5, .66, texture(rausch_tex, p_ / 143.).r * .45 + texture(rausch_tex, p_.yx / 610. + .2).r * .6 + (s.g - .5) * .14);
		float riss = 1. - min(i.g, j.g) * 1.6; vec3 c = mix(vec3(.01, .075, .13), vec3(.12, .42, .55), clamp(riss, 0., 1.)); c = mix(c, vec3(.75, .85, .95), sch); alb += c * W.x; ro += mix(.07, .7, sch) * W.x; dn += (i.ba - .5) * .16 * W.x; em += vec3(.02, .16, .24) * clamp(riss, 0., 1.) * (1. - sch) * .7 * W.x;
	}
	if (W.y > .002) {
		vec3 c = mix(vec3(.06, .36, .32), vec3(.002, .045, .075), smoothstep(.0, 5., t)); float sch = smoothstep(.75, .3, t + .5 * sin(TIME * .9 + texture(rausch_tex, p_ / 25.).r * 12.) - .1) * smoothstep(.35, .6, texture(rausch_tex, p_ / 5. + TIME * .02).b);
		alb += mix(c, vec3(.9), sch) * W.y; ro += mix(.06, .8, sch) * W.y; em += c * .5 * kosmos * W.y; dn += (wn(p_, 14., .03) * .34 + wn(p_, 61., .012) * .6) * ruhig * W.y;
	}
	if (W.z > .002) {
		vec2 q = p_ / 34. + vec2(TIME * .006, TIME * .004); vec2 d = vec2(texture(rausch_tex, q * .7).r, texture(rausch_tex, q * .7 + .4).r) - .5; float z = texture(rausch_tex, q + d * .5 + TIME * .004).g, f = texture(rausch_tex, q * 2.7 - d).r;
		float gl = 1. - smoothstep(.02, .3, z - f * .09); em += lava(clamp((gl * .66 + .12 * f) * mix(1., kruste(p_, sicht), .75), 0., 1.)) * W.z; alb += vec3(.03, .02, .02) * W.z; ro += .75 * W.z;
	}
	if (W.w > .002) {
		vec2 d = vec2(texture(rausch_tex, p_ / 160. + TIME * .004).r, texture(rausch_tex, p_ / 160. - TIME * .003 + .5).r) - .5; float f = texture(rausch_tex, p_ / 90. + d * .55 + TIME * .003).r, g = texture(rausch_tex, p_ / 38. - d * .9).a;
		vec3 c = mix(vec3(.01, .05, .12), vec3(.05, .5, .55), smoothstep(.35, .8, f)); c = mix(c, vec3(.4, .12, .75), smoothstep(.45, .85, g) * .6); em += c * (.35 + 1.1 * smoothstep(.5, .85, f)) * W.w; alb += vec3(.02, .05, .09) * W.w; ro += .22 * W.w; dn += wn(p_, 31., .015) * 1.2 * ruhig * W.w;
	}
	if (V.x > .002) {                                                     // Schmelzwasser mit letzten Schollen
		vec3 c = mix(vec3(.16, .62, .56), vec3(.006, .13, .22), smoothstep(0., 6., t)); float g = texture(rausch_tex, p_ / 74. + TIME * .0006).g, z = smoothstep(.50, .66, texture(rausch_tex, p_ / 230.).r + (texture(rausch_tex, p_ / 19.).b - .5) * .12), sch = smoothstep(.055, .085, g) * z; float ra = smoothstep(.03, .06, g) * z * (1. - sch);
		alb += mix(c * .7, vec3(.60, .70, .76), sch) * V.x; ro += mix(.05, .6, sch) * V.x; em += (c * .10 * (1. - sch) + vec3(.1, .6, .6) * ra * .5) * V.x; dn += wn(p_, 17., .02) * .34 * ruhig * (1. - sch) * V.x;
	}
	if (V.y > .002) {                                                     // stiller Goldsee, Laub treibt darauf
		vec3 c = mix(vec3(.34, .17, .04), vec3(.035, .022, .030), smoothstep(0., 4., t)); vec2 q = p_ * 1.3 + vec2(TIME * .05, 0.); vec2 k = fract(q) - .5; float h = hash1(floor(q)); k = mat2(vec2(cos(h * 40.), sin(h * 40.)), vec2(-sin(h * 40.), cos(h * 40.))) * (k + (vec2(fract(h * 7.), fract(h * 13.)) - .5) * .4); float la = step(length(k * vec2(1., 2.1)), .22) * step(.80 - .5 * smoothstep(.45, .7, texture(rausch_tex, p_ / 60.).r), h) * smoothstep(160., 60., sicht);
		alb += mix(c, mix(vec3(.75, .08, .01), vec3(.95, .48, .05), fract(h * 57.)), la) * V.y; ro += mix(.05, .8, la) * V.y; em += c * .15 * V.y; dn += wn(p_, 22., .012) * .42 * ruhig * (1. - la) * V.y;
	}
	if (V.z > .002) {                                                     // Glut tief unter schwarzer Haut
		vec2 q = p_ / 27. + vec2(TIME * .004, -TIME * .006), d = vec2(texture(rausch_tex, q * .6).r, texture(rausch_tex, q * .6 + .4).r) - .5; float z = texture(rausch_tex, q + d * .6).g, f = texture(rausch_tex, q * 2.3 - d).r; float gl = 1. - smoothstep(.01, .22, z - f * .10);
		em += lava(clamp(gl * .64 + .13 * f, 0., 1.)) * vec3(1., .66, .85) * V.z; alb += vec3(.02, .013, .02) * V.z; ro += mix(.28, .7, gl) * V.z; dn += d * .25 * V.z;
	}
	if (V.w > .002) { alb += vec3(.004, .006, .022) * V.w; ro += .04 * V.w; dn += wn(p_, 47., .008) * .10 * ruhig * V.w; gesp = V.w; }
	if (leer > .002) { alb += vec3(.62, .63, .64) * leer; ro += .5 * leer; }
	dn += (p_ - tritt.xy) / max(dl, .01) * ring * .35; em += FARBE[o.neu] * max(ring, 0.) * .5;
	em += FARBE[o.neu] * pow(o.rand, 3.) * 1.6;
	if (gesp > .002) {                                                    // Sternenspiegel
		vec3 di = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.)).xyz), n = drehe(normalize(vec3(-dn.x, 1., -dn.y)), a_, r_), r = reflect(di, n); float F = .04 + .96 * pow(1. - clamp(dot(-di, n), 0., 1.), 5.);
		em += traum(vec3(r.x, abs(r.y), r.z), sicht > 260.) * (.62 * (1. - F)) * gesp * (1. - kosmos * .6) * (1. - innen);
	}
	ALBEDO = alb; ROUGHNESS = ro; EMISSION = schub(em, OUTPUT_IS_SRGB); SPECULAR = .5; NORMAL = normalize(mat3(VIEW_MATRIX) * drehe(normalize(vec3(-dn.x, 1., -dn.y)), a_, r_));
}
