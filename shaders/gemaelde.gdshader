shader_type spatial;
// Ein Bild der Galerie. gemalt 0: nur die Vorzeichnung auf Leinwand, dazwischen malt es sich, 1: fertig.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "saal.gdshaderinc"
uniform sampler2D bild : repeat_disable, filter_linear_mipmap_anisotropic; uniform float gemalt = 0.; uniform int form = 0; uniform float leer = 0.; uniform float leucht = 1.;      // form 1: Deckenbild, 2: Glasfenster im Boden
varying vec3 wo;
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
float hl(vec2 u) { return dot(texture(bild, u).rgb, vec3(.3, .6, .1)); }
void vertex() { wo = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	vec2 u = UV, q = u * 2. - 1.; if (form > 0) { if (length(q) > 1.) discard; u = vec2(.5) + q * vec2(.5 / 1.5, .5); }
	vec2 e = vec2(.0016, .0024); float gx = hl(u + vec2(e.x, 0.)) - hl(u - vec2(e.x, 0.)), gy = hl(u + vec2(0., e.y)) - hl(u - vec2(0., e.y)); vec3 v = normalize(CAMERA_POSITION_WORLD - wo);
	float korn = texture(rausch, u * vec2(9., 6.)).b; vec3 lw = vec3(.78, .72, .60) * (.90 + .10 * sin(u.x * 1500.) * sin(u.y * 1000.) * smoothstep(.0012, .0003, fwidth(u.x)) + .10 * korn);      // Leinwand
	float strich = smoothstep(.05, .26, length(vec2(gx, gy)) + (korn - .5) * .05); lw = mix(lw, vec3(.20, .19, .20), strich * .55 * (1. - leer));
	vec3 c = lin(texture(bild, u).rgb); float n = texture(rausch, u * vec2(.9, .6) + .3).r * .55 + texture(rausch, u * vec2(5., .8) + .1).b * .25 + (u.x + 1. - u.y) * .16; float g = smoothstep(.0, .035, gemalt * 1.25 - n); float nass = g * (1. - smoothstep(.0, .22, gemalt * 1.25 - n)) * step(gemalt, .999);
	c = mix(lin(lw), c * 1.12, g) + nass * .10;
	vec2 vi = q; c *= form == 2 ? 1. : 1.06 - .16 * dot(vi, vi); if (form == 0) c *= 1. + clamp(gx * v.x * 1.5 + gy * 1.2, -.12, .16) * g; if (wo.y < -.01) c *= exp(wo.y * .22);
	if (form == 2) c *= .8 + .35 * leucht; float s = OUTPUT_IS_SRGB ? 1. : 0.; ALBEDO = s > .5 ? pow(clamp(c, 0., 1.), vec3(1. / 2.2)) : clamp(c, 0., 1.);
}
