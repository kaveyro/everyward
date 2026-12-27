shader_type spatial;
// Was in der Luft liegt: Schnee, Bluetenblaetter, Funken, Plankton.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
uniform float weite = 64.; uniform vec3 drift = vec3(0.);
varying vec4 f_; varying float bl;
void vertex() {
	vec4 z = INSTANCE_CUSTOM; vec3 b = MODEL_MATRIX[3].xyz; Ort o = wahrheit(spieler.xz + (b.xz - .5 * weite)); vec4 W = o.W; vec4 V = o.V; float le = leere(W, V), T = TIME;
	vec3 q = b + drift * (.6 + .8 * z.x) + vec3(sin(T * (.4 + z.y) + z.z * 30.), .5 * sin(T * .7 + z.x * 40.), cos(T * (.5 + z.x) + z.y * 30.)) * (1. + W.w);
	q = mod(q - spieler + .5 * weite, weite) - .5 * weite; float d = length(q);
	float gr = .035 * W.x + .085 * W.y + (.02 + .02 * z.x) * W.z + (.02 + .05 * z.x * z.x) * W.w + .02 * le + (z.x < .45 ? .075 : .022) * V.x + .095 * V.y + (.018 + .035 * z.x * z.x) * V.z + (.016 + .04 * z.x * z.x * z.x) * V.w; gr *= smoothstep(weite * .5, weite * .3, d) * smoothstep(.6, 2., d) * (1. - innen * .3);
	bl = W.y + V.x * step(z.x, .45) + V.y; float dr = T * (1. + 3. * z.y) + z.z * 20.; vec2 u = VERTEX.xy; u = mat2(vec2(cos(dr), sin(dr)), vec2(-sin(dr), cos(dr))) * u; u.y *= mix(1., .3 + .7 * abs(sin(dr * 1.7)), bl);
	f_ = vec4(vec3(.9, .95, 1.) * 1.1, .8) * W.x + vec4(mix(vec3(1., .5, .6), vec3(1., .85, .85), z.y), .95) * W.y + vec4(vec3(1., .3, .05) * (2. + 5. * z.y), 1.) * W.z + vec4(mix(vec3(.1, .9, .9), vec3(.6, .3, 1.), step(.7, z.y)) * (1. + 2. * z.x), .4 + .5 * sin(T + z.z * 40.)) * W.w + vec4(.5, .5, .55, .35) * le;
	f_ += (z.x < .45 ? vec4(mix(vec3(1., .72, .80), vec3(1.), z.y), .9) : vec4(vec3(.75, 1., .95) * 1.6, .55)) * V.x + vec4(mix(mix(vec3(.75, .06, .01), vec3(1., .30, .03), z.y), vec3(1., .72, .12), step(.7, z.z)) * 1.1, 1.) * V.y + (z.w < .22 ? vec4(vec3(1., .16, .07) * 5., 1.) : vec4(vec3(.50, .47, .52) * .7, .6)) * V.z + vec4(mix(vec3(.6, .72, 1.), vec3(1., .62, .95), step(.7, z.y)) * (1.3 + 3. * z.x), .35 + .65 * pow(abs(sin(T * (.5 + z.y) + z.z * 40.)), 3.)) * V.w;
	vec3 vp = (VIEW_MATRIX * vec4(spieler + q, 1.)).xyz; vp.xy += u * gr * 2.; VERTEX = vp;
}
void fragment() { vec2 u = UV * 2. - 1.; float r = length(u); float a = mix(smoothstep(1., .2, r), step(abs(u.x), .75 * (1. - u.y * u.y) * (.7 + .3 * u.y)), bl); if (a < .02) discard; ALBEDO = aus(f_.rgb, OUTPUT_IS_SRGB); ALPHA = clamp(f_.a * a, 0., 1.); }
