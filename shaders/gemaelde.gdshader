shader_type spatial;
// Ein Bild der Galerie. gemalt 0: nur die Vorzeichnung auf Leinwand, dazwischen malt es sich, 1: fertig.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "saal.gdshaderinc"
uniform sampler2D bild : repeat_disable, filter_linear_mipmap_anisotropic; uniform float gemalt = 0.; uniform int form = 0; uniform float leer = 0.; uniform float leucht = 1.;      // form 1: Deckenbild, 2: Glasfenster im Boden
uniform sampler2D weltbild : repeat_disable, filter_linear; uniform mat4 auf_bild; uniform float lebt = 0.; uniform float nah = 0.; uniform bool ist_tor = false;      // das lebende Bild, scripts/durchgang.gd
varying vec3 wo; varying vec2 eben;
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
vec3 genau(vec3 c, bool srgb) { return srgb ? lin(c) : mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(.04045))); }
float hl(vec2 u) { return dot(texture(bild, u).rgb, vec3(.3, .6, .1)); }
float hs(vec2 u, float l) { return dot(textureLod(bild, u, l).rgb, vec3(.3, .6, .1)); }      // geglaettet: die Vorzeichnung zeigt Umrisse, keine Pinselstriche
void vertex() { eben = VERTEX.xy; wo = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	if (!(ist_tor && tor_p.w > 1.5) && weg(wo, CAMERA_POSITION_WORLD, false)) discard;
	vec2 u = UV, q = u * 2. - 1.; if (form > 0) { if (length(q) > 1.) discard; u = vec2(.5) + q * vec2(.5 / 1.5, .5); }
	vec2 e = vec2(.0016, .0024); float gx = hl(u + vec2(e.x, 0.)) - hl(u - vec2(e.x, 0.)), gy = hl(u + vec2(0., e.y)) - hl(u - vec2(0., e.y)); vec3 v = normalize(CAMERA_POSITION_WORLD - wo);
	float korn = texture(rausch, u * vec2(9., 6.)).b; vec3 lw = vec3(.78, .72, .60) * (.90 + .10 * sin(u.x * 1500.) * sin(u.y * 1000.) * smoothstep(.0012, .0003, fwidth(u.x)) + .10 * korn);      // Leinwand
	float l = max(1.7, log2(max(fwidth(u.x) * 1620., 1.)) + 1.); vec2 es = vec2(.0028, .0042); float strich = smoothstep(.045, .20, length(vec2(hs(u + vec2(es.x, 0.), l) - hs(u - vec2(es.x, 0.), l), hs(u + vec2(0., es.y), l) - hs(u - vec2(0., es.y), l))) + (korn - .5) * .05); lw = mix(lw, vec3(.20, .19, .20), strich * .55 * (1. - leer));
	vec3 c = lin(texture(bild, u).rgb); float n = texture(rausch, u * vec2(.9, .6) + .3).r * .55 + texture(rausch, u * vec2(5., .8) + .1).b * .25 + (u.x + 1. - u.y) * .16; float g = smoothstep(.0, .035, gemalt * 1.25 - n); float nass = g * (1. - smoothstep(.0, .22, gemalt * 1.25 - n)) * step(gemalt, .999);
	c = mix(lin(lw), c * 1.12, g) + nass * .10;
	vec2 vi = q; c *= form == 2 ? 1. : 1.06 - .16 * dot(vi, vi); if (form == 0) c *= 1. + clamp(gx * v.x * 1.5 + gy * 1.2, -.12, .16) * g; if (form == 2) c *= .8 + .35 * leucht;
	if (lebt > 0.) { vec4 p = auf_bild * vec4(eben, 0., 1.); vec2 w = p.xy / p.w * vec2(.5, -.5) + .5; vec2 r = min(w, 1. - w); float da = p.w > 0. ? smoothstep(.0, .14, lebt * 1.3 - n) * smoothstep(-.002, .0, min(r.x, r.y)) : 0.; c = mix(c, genau(texture(weltbild, w).rgb, OUTPUT_IS_SRGB) * mix(1.12 * (form == 2 ? .8 + .35 * leucht : 1.06 - .16 * dot(vi, vi)), 1., nah), da); }
	if (wo.y < -.01) c *= exp(wo.y * .22); float s = OUTPUT_IS_SRGB ? 1. : 0.; ALBEDO = s > .5 ? pow(clamp(c, 0., 1.), vec3(1. / 2.2)) : clamp(c, 0., 1.);
}
