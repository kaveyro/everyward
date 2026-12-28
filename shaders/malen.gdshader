shader_type spatial;
// Uebermalt das fertige Bild (Windows, Forward+). Im Browser macht das shaders/ausgabe_malen.gdshader.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
uniform sampler2D bild : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D tiefe : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 sonne = vec3(0., 1., 0.); uniform vec4 hw = vec4(0.); uniform vec4 hv = vec4(0.);
varying flat vec2 zt;
vec3 bild_bei(vec2 uv) { return max(textureLod(bild, uv, 0.).rgb, vec3(0.)); }
vec3 bild_grob(vec2 uv) { return max(textureLod(bild, uv, 2.2).rgb, vec3(0.)); }
float tiefe_bei(vec2 uv) { float z = textureLod(tiefe, uv, 0.).r; return z <= 0. ? 0. : 1. / (zt.x * z + zt.y); }      // Entfernung entlang der Blickachse
#define FEIN .06
#define BORSTE max(log2(float(textureSize(rausch_tex, 0).y) * FEIN / (float(textureSize(bild, 0).y) * br * gr)) - .5, 0.)
#include "malen.gdshaderinc"
void vertex() { zt = vec2(INV_PROJECTION_MATRIX[2][3], INV_PROJECTION_MATRIX[3][3]); POSITION = vec4(VERTEX.xy, 1., 1.); }
void fragment() {
	Kamera k; k.iv = INV_VIEW_MATRIX; k.vp = PROJECTION_MATRIX * VIEW_MATRIX; k.ort = CAMERA_POSITION_WORLD; k.eck = vec2(INV_PROJECTION_MATRIX[0][0], INV_PROJECTION_MATRIX[1][1]); k.mitte = INV_PROJECTION_MATRIX[3].xy; k.tang = abs(k.eck.y); k.asp = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec3 c = male(SCREEN_UV, FRAGCOORD.xy, VIEWPORT_SIZE, k, sonne, hw, hv); ALBEDO = c * c;
}
