shader_type spatial;
// Die acht Wunder: Mantas, Gartenwal, Glutdrache, Mutterqualle, Papierkraniche, Phoenix, Laternenfisch, Narwale. Bewegung entsteht hier.
render_mode skip_vertex_transform, cull_disabled;
#include "welt.gdshaderinc"
uniform int wahr = 0; uniform sampler2D karten : filter_linear_mipmap_anisotropic;
uniform vec3 mitte = vec3(0.); uniform float bahn = 0.;                  // Drache: Mitte und Lauf seiner Bahn
uniform float da = 1.;
instance uniform float ph = 0.;
varying vec3 lf; varying float a_; varying vec2 r_; varying flat int art;
vec3 pfad(float u) { return mitte + vec3(cos(u) * (165. + 40. * sin(u * 3.)), 92. + 30. * sin(u * 2. + .7) + 9. * sin(u * 7.), sin(u) * (165. + 40. * sin(u * 3.)) + 20. * sin(u * 5.)); }
void vertex() { float la = 0.; vec2 lr = vec2(1., 0.);
	vec3 v = VERTEX, n = NORMAL, o = MODEL_MATRIX[3].xyz; mat3 B = mat3(MODEL_MATRIX); lf = v; art = UV2.y > 1.5 ? int(UV2.y + .5) : 0; vec3 f;
	if (wahr == 0) { float x = v.x / 7.5, t = TIME * 1.5 + ph; float y = sin(t - abs(x) * 1.5) * 2.5 * pow(abs(x), 1.5); v.x *= 1. - .07 * abs(y); v.y += y; n = normalize(n + vec3(-sign(x) * cos(t - abs(x) * 1.5) * .5 * abs(x), 0., 0.)); v.y += .3 * sin(t + v.z * .35) * smoothstep(1., 12., v.z); f = o + B * v; n = B * n; }
	if (wahr == 1) { float z = v.z, t = TIME * .75; float k = smoothstep(-6., 38., z); v.y += sin(t - z * .055) * (1. + 5.5 * k * k); n.z += cos(t - z * .055) * .25 * k; float x = max(abs(v.x) - 7., 0.); v.y += sin(t * .9 + .6) * x * .28 * step(z, 10.) * step(v.y, 3.); if (art == 3) v += .12 * sin(TIME * 2. + v.zxy); f = o + B * v; n = B * n; }
	if (wahr == 2) {                                                      // Koerper auf die Bahn legen
		float u = bahn - v.z / 128.; vec3 c = pfad(u), t = normalize(pfad(u + .01) - pfad(u - .01)), s = normalize(cross(t, vec3(0., 1., 0.))), h = cross(s, t); f = c + (s * v.x + h * v.y) * 1.75; n = s * n.x + h * n.y - t * n.z;
	}
	if (wahr == 3) { float pu = sin(TIME * .7 + ph); float y = -min(v.y, 0.) / 4.; float r = 1. + .11 * pu * (1. - clamp(v.y, 0., 1.)); v.xz *= r; v.y += .1 * pu; v.xz += .34 * y * y * vec2(sin(TIME * .5 + v.y * 1.5), cos(TIME * .43 + v.y * 1.3)); f = o + B * v; n = B * n; }
	if (wahr == 4) { float t = TIME * 2.1 + ph * 2.3, x = abs(v.x), si = sign(v.x), a = .10 + .50 * sin(t), b = .55 * sin(t - 1.0); v.y += x * a + max(x - 2.7, 0.) * b * .8 - .35 * sin(t); v.x *= 1. - .10 * abs(a); n = normalize(n + vec3(-si * (a + step(2.7, x) * b * .8), 0., 0.) * step(.06, x)); f = o + B * v; n = B * n; }
	if (wahr == 5) { float t = TIME * 1.45, x = max(abs(v.x) - 1.5, 0.) * smoothstep(9., 1., v.z - abs(v.x)), si = sign(v.x), y = sin(t - x * .07); v.y += y * x * (.12 + .008 * x) + x * .06 - 1.6 * sin(t); n = normalize(n + vec3(-si * y * .3 * min(x, 1.), 0., 0.)); float k = max(v.z - 5., 0.); v.xy += k * vec2(.10 * sin(TIME * .9 - v.z * .16 + VERTEX.x), .13 * sin(TIME * 1.1 - v.z * .19)); f = o + B * v; n = B * n; }
	if (wahr == 6) { float t = TIME * .9, k = smoothstep(-4., 30., v.z); v.x += sin(t - v.z * .10) * (.5 + 5. * k * k); n.x += cos(t - v.z * .10) * .3 * k; if (v.z < -8. && v.y > 9.) v.xy += (v.y - 9.) * .08 * vec2(sin(TIME * .7), cos(TIME * .9)); f = o + B * v; n = B * n; }
	if (wahr == 7) { float t = TIME * 2.2 + ph * 2., k = smoothstep(-2., 9.5, v.z); v.y += sin(t - v.z * .33) * 1.7 * k; n.z += cos(t - v.z * .33) * .4 * k; f = o + B * v; n = B * n; }
	vec3 w = biege(f, la, lr); if (da < .01) w = vec3(spieler.x, -1e5, spieler.z);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.)).xyz; NORMAL = normalize(mat3(VIEW_MATRIX) * drehe(normalize(n), la, lr));
	a_ = la; r_ = lr;
}
void fragment() {
	float r = texture(rausch_tex, (lf.xz + lf.y * .7) / (wahr == 3 ? 1.3 : 17.)).r; if (r > da * 1.3 - .15) discard; float ks = smoothstep(.09, .0, da * 1.3 - .15 - r) * step(da, .99);
	vec3 c = COLOR.rgb * COLOR.rgb, em = vec3(0.); float e = UV2.x; vec3 N = NORMAL; ROUGHNESS = .5;
	if (art == 3) { vec2 k = clamp(UV, .01, .99) * .5 + (c.g > c.r ? vec2(.5, 0.) : vec2(0.)); vec4 t = texture(karten, k); if (t.a < .45) discard; c *= t.rgb * 1.15; if (!FRONT_FACING) N = -N; BACKLIGHT = c * .7; ROUGHNESS = .9; }
	float rim = pow(clamp(1. - abs(dot(normalize(N), VIEW)), 0., 1.), 3.);
	if (wahr == 0) { em = vec3(.2, .8, 1.) * (e * 1.1 + rim * .7); ROUGHNESS = .25; }
	if (wahr == 1) { em = c * e * 2. + vec3(1., .6, .5) * rim * .06; ROUGHNESS = art == 3 ? .9 : .45; }
	if (wahr == 2) { em = lava(clamp(e * (.55 + .3 * sin(TIME * 3. + lf.z * .3)), 0., 1.)) * 2.2 + vec3(1., .2, .02) * rim * .5; ROUGHNESS = .35; }
	if (wahr == 3) { float pu = .6 + .4 * sin(TIME * .7 + 1.2 + ph + lf.y * 1.5); em = c * (e * 1.8 * pu + rim * 1.6 + .12); ROUGHNESS = .2; BACKLIGHT = c; }
	if (wahr == 4) { em = c * e * 1.2 + (.5 + .5 * cos(6.28 * (dot(normalize(N), VIEW) + vec3(0., .33, .67)))) * rim * .3; ROUGHNESS = .7; BACKLIGHT = c * .8; }
	if (wahr == 5) { float fl = texture(rausch_tex, vec2(lf.x * .09, lf.z * .06 - TIME * .35)).r; em = c * e * (.35 + 1.5 * fl) + vec3(1., .35, .05) * rim * .5; BACKLIGHT = c; }
	if (wahr == 6) { em = c * e * (e > 4. ? .8 + .35 * sin(TIME * 1.7) + .2 * sin(TIME * 4.1) : 1.3) + vec3(1., .12, .16) * rim * .16; ROUGHNESS = .28; }
	if (wahr == 7) { em = c * e * 1.6 + vec3(.45, .45, 1.) * rim * .7 + c * .05; ROUGHNESS = .2; }
	ALBEDO = c; EMISSION = schub(em + FARBE[wahr] * ks * 4., OUTPUT_IS_SRGB); AO = COLOR.a; AO_LIGHT_AFFECT = .3; NORMAL = N;
}
