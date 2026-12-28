shader_type spatial;
// Uebermalt das fertige Bild im Browser-Renderer. Ersetzt dort shaders/ausgabe.gdshader, rechnet also auch Dunst und Kodierung mit.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
#include "himmel.gdshaderinc"
uniform sampler2D bild : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D tiefe : hint_depth_texture, filter_nearest, repeat_disable;
uniform float dichte = 0.; uniform float fern = 0.; uniform vec3 fernlicht = vec3(0.); uniform float luft = .85; uniform vec3 licht = vec3(1.); uniform vec3 grund = vec3(0.); uniform vec4 hw = vec4(0.); uniform vec4 hv = vec4(0.);
varying vec3 fern_; varying vec3 blick_; varying flat vec2 zt; varying flat vec2 bp;
float tiefe_bei(vec2 uv) { float z = textureLod(tiefe, uv, 0.).r; return z <= 0. ? 0. : 1. / (zt.x * (z * 2. - 1.) + zt.y); }
vec3 fertig(vec3 b, float l) {          // wie ausgabe.gdshader, l: Entfernung, 0 = Himmel
	vec3 c = zurueck(b); if (l <= 0.) return mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(.04045)));
	c = max(c - SCHUB, vec3(0.)); float g = .55, sd = dot(normalize(blick_), sonne), ph = (1. - g * g) / pow(1. + g * g - 2. * g * sd, 1.5);
	c = mix(mix(fernlicht, fern_, luft) + licht * pow(max(sd, 0.), 8.) * .8, c, exp(-fern * l)); return mix(grund + fern_ * .3 + licht * ph, c, exp(-dichte * min(l, 220.)));
}
vec3 bild_bei(vec2 uv) { return fertig(textureLod(bild, uv, 0.).rgb, tiefe_bei(uv)); }
vec3 bild_grob(vec2 uv) { vec2 e = bp * 1.5; return fertig((textureLod(bild, uv + e, 0.).rgb + textureLod(bild, uv - e, 0.).rgb + textureLod(bild, uv + vec2(e.x, -e.y), 0.).rgb + textureLod(bild, uv - vec2(e.x, -e.y), 0.).rgb) * .25, tiefe_bei(uv)); }
float weich(vec2 uv, vec2 q) { vec3 c = textureLod(bild, uv, 0.).rgb + textureLod(bild, uv + q, 0.).rgb + textureLod(bild, uv - q, 0.).rgb; return dot(c, vec3(.10, .197, .037)); }      // ohne Mipstufen: drei Stellen je Seite
vec2 gefaelle_(vec2 uv) { vec2 e = vec2(bp.x / bp.y, 1.) * .016, q = e * .8; return vec2(weich(uv + vec2(e.x, 0.), vec2(0., q.y)) - weich(uv - vec2(e.x, 0.), vec2(0., q.y)), weich(uv + vec2(0., e.y), vec2(q.x, 0.)) - weich(uv - vec2(0., e.y), vec2(q.x, 0.))) * .8; }
#define GEFAELLE(u) gefaelle_(u)
#define FEIN .04
#define BORSTE max(log2(float(textureSize(rausch_tex, 0).y) * FEIN * bp.y / (br * gr)) - .5, 0.)
#include "malen.gdshaderinc"
void vertex() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(VERTEX.xy, .5, 1.); blick_ = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 0.)).xyz; fern_ = ganzer_himmel(normalize(blick_), true); bp = 1. / VIEWPORT_SIZE;
	zt = vec2(INV_PROJECTION_MATRIX[2][3], INV_PROJECTION_MATRIX[3][3]); POSITION = vec4(VERTEX.xy, 1., 1.);
}
void fragment() {
	Kamera k; k.iv = INV_VIEW_MATRIX; k.vp = PROJECTION_MATRIX * VIEW_MATRIX; k.ort = CAMERA_POSITION_WORLD; k.eck = vec2(INV_PROJECTION_MATRIX[0][0], INV_PROJECTION_MATRIX[1][1]); k.mitte = INV_PROJECTION_MATRIX[3].xy; k.tang = abs(k.eck.y); k.asp = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec3 c = male(SCREEN_UV, FRAGCOORD.xy, VIEWPORT_SIZE, k, sonne, hw, hv); ALBEDO = aus(c * c, true);
}
