shader_type spatial;
// Funkenwand auf der Wellenfront.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, blend_add, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
uniform vec4 front = vec4(0., 0., -1000., 4.);
varying vec3 f_;
void vertex() {
	vec4 z = INSTANCE_CUSTOM; float T = TIME * (.4 + z.w * .5) + z.x * 7., l = fract(T); float w = z.y * 6.2832; vec2 r = vec2(cos(w), sin(w)); float rd = front.z - 6. - 26. * z.z * z.z; vec2 p = front.xy + r * rd; p += r * -zappel(p) * min(rd / 60., 1.);
	Ort o = wahrheit(p); float h = max(hoehe(p, o), 0.); vec3 v = vec3(p.x, h + l * (5. + 26. * z.w * z.w), p.y); float a; vec2 rr; v = biege(v, a, rr); vec3 vp = (VIEW_MATRIX * vec4(v, 1.)).xyz; float d = length(vp);
	float gr = (.05 + .0016 * d) * (.5 + z.w) * sin(l * PI) * step(3., front.z) * smoothstep(1100., 700., front.z); vp.xy += VERTEX.xy * vec2(1., 2.4) * gr; f_ = mix(FARBE[int(front.w + .5)], vec3(1.), .25) * 2.6; VERTEX = vp;
}
void fragment() { float r = length(UV * 2. - 1.); ALBEDO = aus(f_ * pow(max(1. - r, 0.), 2.), OUTPUT_IS_SRGB); ALPHA = 1.; }
