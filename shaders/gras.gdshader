shader_type spatial;
render_mode skip_vertex_transform, cull_disabled;
#include "welt.gdshaderinc"
uniform float weite = 116.;
varying vec3 f_; varying vec3 e_;
void vertex() {
	vec2 b = MODEL_MATRIX[3].xz - spieler.xz; vec2 k = INSTANCE_CUSTOM.xy; vec2 p = MODEL_MATRIX[3].xz; p -= weite * round((p - spieler.xz) / weite); // Feld wandert mit
	Ort o = wahrheit(p); vec4 W = o.W, V = o.V; float h = misch(p, W, V), hx = misch(p + vec2(2., 0.), W, V), hz = misch(p + vec2(0., 2.), W, V); float st = length(vec2(hx - h, hz - h)) * .5; h += o.hebung;
	float z = hash1(floor(mod(p * 8. + .5, L_WELT * 8.))), z2 = fract(z * 91.7), fl = texture(rausch_tex, p / 41.).r, d = distance(p, spieler.xz);
	vec4 an = vec4(step(.86, z) * .5, smoothstep(.2, .45, fl) * (.6 + .7 * z2), step(.80, z) * .75, step(.5, z) * (.5 + .8 * fl));
	vec4 m2 = textureLod(maske2_tex, (p + .5) / L_WELT, 0.); vec4 an2 = vec4(smoothstep(.35, .55, fl) * (.6 + .5 * z2) * (1. - smoothstep(.1, .3, m2.r)), .35 + .75 * m2.g + .3 * z2, step(.84, z) * (.6 + .5 * fl), step(.66, z) * (.45 + .7 * fl));
	float gr = (dot(an, W) + dot(an2, V)) * smoothstep(weite * .5, weite * .36, d) * (1. - smoothstep(.55, .85, st)) * smoothstep(.7, 1.9, h) * (1. - .7 * o.rand);
	float t = UV.y; vec3 v = mat3(MODEL_MATRIX) * VERTEX; float duenn = W.y * 1. + W.x * .55 + W.z * .5 + W.w * 1.3 + dot(vec4(.9, .75, 1.6, .8), V); duenn *= 1. + V.y * 1.9 * smoothstep(.62, .75, t) * smoothstep(1.02, .85, t); v.xz *= duenn; v.y *= dot(vec4(.55, 1., .9, 1.5), W) + dot(vec4(.62, 1.75, 1.25, 1.3), V); v *= gr;
	float w = TIME * mix(1.9, .8, W.w); vec2 wi = vec2(sin(w + p.x * .16 + p.y * .07), cos(w * .8 + p.y * .13)) * (.10 + .16 * W.w + .2 * texture(rausch_tex, p / 60. - TIME * .03).r * (W.y + 1.7 * V.y) - .06 * V.w); v.xz += wi * t * t * gr;
	vec2 weg = p - spieler.xz; float na = smoothstep(1.3, .2, length(weg)) * smoothstep(3., 1., spieler.y - h - 1.7); v.xz += normalize(weg + .001) * na * t * .5; v.y *= 1. - .6 * na;
	float bl = step(.93, z2) * step(.55, t);                              // Bluetenspitzen
	vec3 blume = z < .4 ? vec3(.95, .3, .4) : z < .7 ? vec3(.95, .85, .8) : vec3(.95, .6, .12);
	vec3 gn = mix(vec3(.03, .075, .008), mix(vec3(.2, .3, .03), vec3(.42, .4, .09), fl), t);
	f_ = vec3(.55, .75, .95) * (.35 + .65 * t) * W.x + mix(gn, blume, bl) * W.y + vec3(.03, .025, .025) * W.z + mix(vec3(.015, .03, .1), vec3(.05, .35, .4), t) * W.w;
	f_ += mix(mix(vec3(.05, .13, .07), vec3(.42, .60, .42), t), z < .5 ? vec3(1.) : vec3(1., .62, .74), bl) * V.x + mix(vec3(.14, .11, .025), mix(vec3(.50, .33, .09), vec3(.80, .62, .28), z2), t) * V.y + mix(vec3(.10, .08, .08), vec3(.80, .03, .10), smoothstep(.5, .8, t)) * V.z + mix(vec3(.05, .07, .30), vec3(.55, .62, 1.), t) * V.w;
	e_ = vec3(1., .10, .10) * smoothstep(.7, 1., t) * 1.6 * V.z + mix(vec3(.35, .45, 1.), vec3(.9, .4, 1.), step(.82, z)) * pow(t, 5.) * (.55 + .45 * sin(TIME * .9 + z * 40.)) * 1.7 * V.w + vec3(1., .22, .03) * smoothstep(.75, 1., t) * 3.5 * W.z + mix(vec3(.05, .9, .8), vec3(.7, .15, 1.), step(.75, z)) * pow(t, 4.) * (.5 + .5 * sin(TIME * 1.2 - d * .3 + z * 3.)) * 1.5 * W.w + vec3(.1, .4, .6) * t * .15 * W.x + FARBE[o.neu] * o.rand * t;
	float a; vec2 r; vec3 wp = biege(vec3(p.x, h - .05, p.y), a, r) + drehe(v, a, r); if (gr < .03) wp = vec3(spieler.x, -1e5, spieler.z);
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.)).xyz; NORMAL = normalize(mat3(VIEW_MATRIX) * drehe(normalize(vec3(h - hx, 2., h - hz) + mat3(MODEL_MATRIX) * NORMAL * .35), a, r));
}
void fragment() { if (!FRONT_FACING) NORMAL = -NORMAL; ALBEDO = f_; EMISSION = schub(e_, OUTPUT_IS_SRGB); ROUGHNESS = .75; SPECULAR = .25; BACKLIGHT = f_ * .7; }
