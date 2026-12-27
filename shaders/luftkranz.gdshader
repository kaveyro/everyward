shader_type spatial;
// Atmosphaere um den kleinen Planeten.
render_mode unshaded, cull_front, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
uniform vec3 sonne = vec3(0., 1., 0.); uniform vec3 mitte; uniform float ra = 380.; uniform float ri = 306.;
uniform sampler2D tiefe : hint_depth_texture, filter_nearest;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	vec3 o = CAMERA_POSITION_WORLD, d = normalize(wp - o), m = o - mitte; float b = dot(m, d), h2 = dot(m, m) - b * b, w = sqrt(max(ra * ra - h2, 0.)); float n = max(-b - w, 0.), f = -b + w;
	float z = texture(tiefe, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2. - 1., OUTPUT_IS_SRGB ? z * 2. - 1. : z, 1.); if (z > 0.) f = min(f, length(v.xyz / v.w));
	float s = 0., st = max(f - n, 0.) / 10.; vec3 c = vec3(0.); vec3 fa = stimm.x * vec3(.25, .65, 1.) + stimm.y * vec3(.45, .6, 1.) + stimm.z * vec3(1., .28, .08) + stimm.w * vec3(.15, .55, .95) + stimm2.x * vec3(.45, .95, .85) + stimm2.y * vec3(1., .6, .25) + stimm2.z * vec3(1., .12, .15) + stimm2.w * vec3(.45, .35, 1.) + leere(stimm, stimm2) * vec3(.6);
	for (int i = 0; i < 10; i++) { vec3 p = o + d * (n + st * (float(i) + .5)) - mitte; float h = max(length(p) - ri, 0.) / (ra - ri); float di = exp(-h * 5.) * (1. - h) * st; float l = smoothstep(-.25, .5, dot(normalize(p), sonne)); c += mix(fa, vec3(1., .5, .3), smoothstep(.55, .0, l) * .6) * di * (l + .06); }
	ALBEDO = aus(c * .006 * smoothstep(.45, 1., kosmos) * (1. - innen), OUTPUT_IS_SRGB);
}
