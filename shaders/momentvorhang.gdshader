shader_type spatial;
// Lichtvorhaenge und Druckwellen der grossen Momente. Zwei Mantelflaechen: VERTEX.x Umlauf, .y Hoehe, .z Lage.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, blend_add, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
#include "moment.gdshaderinc"
varying vec4 c_; varying vec3 q_; varying flat int art_;     // art: 0 Nordlicht, 1 Saeule, 2 Druckwelle
void vertex() {
	int w = int(mom.w + .5); float t = mom.z, l = VERTEX.z, h = VERTEX.y, a = VERTEX.x * 6.2832, k = 0., R = 0., y = 0.; vec3 c = FARBE[clamp(w, 0, 7)]; bool land = false; float um_ = VERTEX.x; art_ = 1;
	vec2 m = mom.xy;
	if (w == 0) { art_ = 0; k = zeit4(1.6 + l, 7. + l, 16., 21.5, t); R = mix(74., 40., k) - 13. * l + 7. * sin(a * 3. + t * .35 + l * 2.) + 3.5 * sin(a * 7. - t * .6) + 8. * h; y = mix(190., 30. + 24. * l, k) + 9. * sin(a * 2. + t * .3 + l) + h * (120. + 30. * sin(a * 4. + t * .2)); }
	else if (w == 1) { k = zeit4(3., 7., 16., 20.5, t) * (l < .5 ? .8 : .5); R = (l < .5 ? 7.5 : 13.) * (1. + .5 * h * h); y = 4. + h * 190.; c = vec3(1., .66, .24); }
	else if (w == 2) { art_ = 2; land = true; float q = t - 4.4 - l * .45; k = step(0., q) * exp(-q * .62) * (l < .5 ? 1.3 : .8); R = 6. + q * (l < .5 ? 62. : 44.); y = h * (6. + 20. * exp(-q * .5)); c = vec3(1., .30, .05); }
	else if (w == 3) { art_ = 2; land = true; float q = mod(t - 2.6 - l * 2.2, 4.4); k = .55 * smoothstep(0., .5, q) * smoothstep(4.4, 1.5, q) * zeit4(2.4, 5., 18., 23., t); R = 8. + q * 21.; y = h * 5.; }
	else if (w == 4) { float q = clamp((t - 1.4 - l * .7) / 4.2, 0., 1.) * 1.45, z2 = t < 14. ? q : clamp((t - 17.6 - l * .7) / 4.4, 0., 1.) * 1.45; q = t < 14. ? q : 1.45 - z2; k = .9 * smoothstep(0., .12, q) * smoothstep(1.45, 1.2, q) * (l < .5 ? 1. : .6); R = 46.5 * cos(q); y = 46.5 * sin(q) + (h - .5) * 5.; c = vec3(.8); art_ = 3; }
	else if (w == 5) { k = zeit4(2.6 + l * .6, 6., 9.5, 15.5, t) * (l < .5 ? .9 : .6); R = (l < .5 ? 10. : 24.) * (1. + 1.1 * h * h) + 2. * sin(a * 3. + t * 2. + h * 6.); y = 2. + h * 118.; c = vec3(1., .42, .06); art_ = 4; }
	else if (w == 6) { art_ = 2; land = true; float q = t < 20. ? t - 7.8 - l * .7 : t - 24.6 - l * .4; k = step(0., q) * exp(-q * .8) * .9; R = 8. + q * 48.; y = h * (4. + 9. * exp(-q * .7)); c = vec3(1., .10, .08); }
	else if (w == 7) { art_ = 2; land = true; float q = t < 20. ? t - 2.6 - l * .5 : t - 40.6 - l * .4; k = step(0., q) * exp(-q * .75) * .8; R = 14. + q * 46.; y = h * (5. + 12. * exp(-q * .7)); c = vec3(.55, .65, 1.); }
	if (mom.w < -.5) k = 0.;
	vec2 p = m + vec2(cos(a), sin(a)) * R; if (w == 6) p += vec2(24., -24.); float bo = land ? max(hoehe(p, wahrheit(p)), 0.) - .6 : hoehe(m, wahrheit(m)); float a_; vec2 r_; vec3 v = biege(vec3(p.x, bo + y, p.y), a_, r_);
	c_ = vec4(c, k); q_ = vec3(um_, h, l); VERTEX = k > .002 ? (VIEW_MATRIX * vec4(v, 1.)).xyz : vec3(0., 0., 1e5);
}
void fragment() {
	float u = q_.x, h = clamp(q_.y, 0., 1.), T = TIME, k = c_.a; vec3 c = c_.rgb; float r;
	if (art_ == 0) { r = texture(rausch_tex, vec2(u * 6. + q_.z * .3, h * .05 + T * .010)).r * .65 + texture(rausch_tex, vec2(u * 17. - T * .02, .3 + h * .04)).r * .45; float un = smoothstep(0., .05, h); c = mix(vec3(.10, 1., .42), vec3(.55, .16, 1.), smoothstep(.10, .80, h)); c = c * smoothstep(.34, .85, r) * un * pow(1. - h, 1.7) * 1.15 + vec3(1., .25, .55) * exp(-h * 40.) * un * r * .5; }
	else if (art_ == 1) { r = texture(rausch_tex, vec2(u * 3., h * .12 - T * .03)).r * .6 + texture(rausch_tex, vec2(u * 9., h * .3 - T * .07)).r * .4; c *= (.10 + .55 * smoothstep(.4, .8, r)) * pow(1. - h, 1.5) * smoothstep(0., .03, h) * .55; }
	else if (art_ == 2) { r = texture(rausch_tex, vec2(u * 24., h * .4 - T * .22)).r * .6 + texture(rausch_tex, vec2(u * 61., h * .7 - T * .4)).r * .4; c *= smoothstep(h * .9 + .12, h * .5 + .75, r + .18) * pow(1. - h, 1.3) * 1.5; }
	else if (art_ == 3) { c = (.55 + .5 * cos(6.2832 * (u * 4. + h * .6 + vec3(0., .33, .67)) + T)) * pow(sin(h * 3.1416), 3.) * .9; }
	else { r = texture(rausch_tex, vec2(u * 4. - T * .10 + h * .5, h * .8 - T * .34)).r * .6 + texture(rausch_tex, vec2(u * 11. - T * .2 + h, h * 2.1 - T * .8)).r * .45; float g = smoothstep(.30 + .45 * h, .85, r); c = lava(clamp(g * 1.1, 0., 1.)) * smoothstep(0., .05, h) * (1. - h) * .8; }
	c *= k; if (OUTPUT_IS_SRGB) { c *= art_ == 0 ? .22 : art_ == 1 ? .30 : art_ == 3 ? .30 : .45; c /= 1. + .8 * max(c.r, max(c.g, c.b)); }      // im Browser wird in sRGB addiert, da ist Licht viel lauter
	ALBEDO = aus(c, OUTPUT_IS_SRGB); ALPHA = 1.;
}
