shader_type spatial;
// Nur im Browser-Renderer (gl_compatibility): Der liest Shaderfarben als schon sRGB-kodiert, unsere Welt rechnet aber linear.
// Darum wird das fertige Bild hier einmal kodiert. Dazu Fernnebel in Himmelsfarbe und der Dunst, den sonst der Volumennebel liefert.
// Alles Durchsichtige kommt danach und kodiert selbst (aus() in welt.gdshaderinc).
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
#include "himmel.gdshaderinc"
uniform sampler2D bild : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D tiefe : hint_depth_texture, filter_nearest, repeat_disable;
uniform float dichte = 0.; uniform float fern = 0.; uniform vec3 fernlicht = vec3(0.); uniform float luft = .85; uniform vec3 licht = vec3(1.); uniform vec3 grund = vec3(0.);
varying vec3 fern_;
void vertex() {          // Himmelsfarbe nur je Gitterpunkt
	vec4 v = INV_PROJECTION_MATRIX * vec4(VERTEX.xy, .5, 1.); fern_ = ganzer_himmel(normalize((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 0.)).xyz), true); POSITION = vec4(VERTEX.xy, 1., 1.);
}
void fragment() {
	vec3 c = zurueck(texture(bild, SCREEN_UV).rgb); float z = texture(tiefe, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2. - 1., z * 2. - 1., 1.); vec3 p = v.xyz / v.w;
	if (z > 0.) c = max(c - SCHUB, vec3(0.));
	if (z > 0.) {
		float l = length(p); vec3 d = normalize((INV_VIEW_MATRIX * vec4(p, 0.)).xyz); float g = .55, sd = dot(d, sonne), ph = (1. - g * g) / pow(1. + g * g - 2. * g * sd, 1.5);
		c = mix(mix(fernlicht, fern_, luft) + licht * pow(max(sd, 0.), 8.) * .8, c, exp(-fern * l)); c = mix(grund + fern_ * .3 + licht * ph, c, exp(-dichte * min(l, 220.)));
	}
	ALBEDO = aus(c, z > 0.);      // der Himmel hat sich schon selbst kodiert: dunkle Werte ueberleben den Zwischenspeicher sonst nicht
}
