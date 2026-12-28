shader_type spatial;
// Glasgarten: Aus jeder Scheibe wird ein Kranich. Im Instanzmass steckt kein Mass, sondern Farbe, Ort der Scheibe und Zufall (scripts/momente.gd).
render_mode skip_vertex_transform, cull_disabled;
#include "welt.gdshaderinc"
#include "moment.gdshaderinc"
varying vec3 f_; varying vec3 wo_; varying float gl_;
void vertex() {
	vec3 fa = MODEL_MATRIX[0].xyz, piv = MODEL_MATRIX[1].xyz, P0 = MODEL_MATRIX[3].xyz; float u = MODEL_MATRIX[2].x, t = mom.z, h = zufall(u * 91. + P0.x), h2 = zufall(P0.z * 3. + u), h3 = zufall(P0.y * 7. + P0.x * 1.3);
	float ab = 1.8 + 3.4 * clamp(piv.y / 60., 0., 1.) + u * .8 + .35, an = 18. + u * 2.6 + .3, k = zeit4(ab, ab + 5., an - 4.2, an + .4, t), gr = zeit4(ab, ab + .8, an, an + .8, t) * (.55 + .30 * h);
	float x = t * (.40 + .10 * h) ; vec3 kr[2]; for (int i = 0; i < 2; i++) { float tt = t + float(i) * .12, kk = zeit4(ab, ab + 5., an - 4.2, an + .4, tt), a0 = atan(P0.z, P0.x), a = a0 + (6.2832 * (1. + floor(h2 * 1.99))) * s01(ab, an + .4, tt), r = mix(length(P0.xz), 22. + 58. * h, kk) + kk * 5. * sin(tt * .7 + h3 * 20.), y = mix(P0.y, 14. + 92. * h3 * h3 + 30. * h2, kk) + kk * 3. * sin(tt * .9 + h * 30.); kr[i] = vec3(cos(a) * r, y, sin(a) * r); }
	vec3 vo = kr[1] - kr[0]; vo = length(vo) > 1e-3 ? normalize(vo) : normalize(vec3(P0.x, 5., P0.z)); vec3 re = normalize(cross(vo, vec3(0., 1., 0.))), ob = cross(re, vo);
	vec3 v = VERTEX, n = NORMAL; float w = t * (5.2 + 1.5 * h) + h2 * 6.28, xx = abs(v.x), si = sign(v.x), a = .12 + .55 * sin(w), b = .55 * sin(w - 1.); v.y += xx * a + max(xx - 2.7, 0.) * b * .8 - .3 * sin(w); v.x *= 1. - .1 * abs(a); n = normalize(n + vec3(-si * (a + step(2.7, xx) * b * .8), 0., 0.) * step(.06, xx));
	vec3 p = kr[0] + (re * v.x + ob * v.y - vo * v.z) * gr; n = re * n.x + ob * n.y - vo * n.z;
	float dr = .7853982; p.xz = vec2(p.x * cos(dr) - p.z * sin(dr), p.x * sin(dr) + p.z * cos(dr)); n.xz = vec2(n.x * cos(dr) - n.z * sin(dr), n.x * sin(dr) + n.z * cos(dr));
	float la; vec2 lr; vec3 welt = biege(vec3(mom.x, hoehe(mom.xy, wahrheit(mom.xy)), mom.y) + p, la, lr); if (gr < .002 || mom.w < -.5) welt = vec3(spieler.x, -1e5, spieler.z);
	f_ = fa * fa; gl_ = exp(-pow((t - ab - .3) * 1.6, 2.)) + exp(-pow((t - an - .3) * 1.6, 2.)); VERTEX = (VIEW_MATRIX * vec4(welt, 1.)).xyz; NORMAL = normalize(mat3(VIEW_MATRIX) * drehe(normalize(n), la, lr));
}
void fragment() {
	vec3 N = dot(NORMAL, NORMAL) > 1e-6 ? normalize(NORMAL) : VIEW; if (!FRONT_FACING) N = -N; float rim = pow(clamp(1. - abs(dot(N, VIEW)), 0., 1.), 2.); vec3 sch = .5 + .5 * cos(6.2832 * (dot(N, VIEW) * 1.2 + vec3(0., .33, .67)));
	vec3 c = f_ * f_ * 1.1; ALBEDO = c * .7; ROUGHNESS = .15; SPECULAR = .6; BACKLIGHT = c * .7; EMISSION = schub(c * .30 + sch * rim * .45 + FARBE[4] * gl_ * 1.4, OUTPUT_IS_SRGB); NORMAL = N;
}
