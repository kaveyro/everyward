shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
void fragment() { vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.)).xyz; float f = texture(rausch_tex, n.xz * .7 + n.y * .3 + TIME * .01).r + texture(rausch_tex, n.xy * 1.3 - TIME * .013).a * .5; float r = dot(NORMAL, VIEW);
	vec3 c = mix(vec3(1., .55, .2), vec3(1., .95, .8), smoothstep(.4, 1., f)); ALBEDO = c * (2.5 + 4. * f) * (.5 + r) * innen; if (innen < .02) discard; }
