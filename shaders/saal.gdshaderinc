uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
const vec3 WANDFARBE[9] = vec3[](vec3(.115, .175, .235), vec3(.36, .19, .20), vec3(.24, .045, .035), vec3(.035, .155, .165), vec3(.20, .27, .22), vec3(.40, .235, .075), vec3(.085, .05, .075), vec3(.055, .075, .21), vec3(.3));      // wie WF in blender/galerie.py
global uniform vec4 tor_p; global uniform vec4 tor_n; global uniform vec4 tor_m;      // Rahmen, der in der Welt steht (scripts/durchgang.gd): Mitte und Blick (0 Saal, 1 von hinten hinein, 2 von vorn), Richtung und Form, halbe Masse und Rahmenbreite
vec2 am_tor(vec3 x) { vec3 n = tor_n.xyz, o = tor_n.w < .5 ? normalize(vec3(0., 1., 0.) - n * n.y) : vec3(0., 0., -1.), d = x - tor_p.xyz; return vec2(dot(d, cross(o, n)), dot(d, o)); }
bool im_tor(vec2 q, float rand) { return tor_n.w < .5 ? all(lessThan(abs(q), tor_m.xy + rand)) : length(q) < tor_m.y + rand; }
bool am_rahmen(vec3 x, bool holz) {      // die Staffelei gibt von hinten den Blick frei
	vec2 q = am_tor(x); return holz && abs(dot(x - tor_p.xyz, tor_n.xyz)) < .4 && im_tor(q, tor_m.z) && !(tor_p.w < 1.5 && tor_m.z < .1 && im_tor(q, -.02));
}
bool weg(vec3 x, vec3 ka, bool holz) {      // was man durch den Rahmen nicht sieht
	if (tor_p.w < .5) return false;
	float z = dot(x - tor_p.xyz, tor_n.xyz), zk = dot(ka - tor_p.xyz, tor_n.xyz); if (am_rahmen(x, holz)) return false;
	return tor_p.w > 1.5 || z < .03 || !im_tor(am_tor(mix(ka, x, -zk / (z - zk))), 0.);
}
varying vec3 ort; varying vec3 nor; varying vec3 licht_; varying vec2 stoff;      // Stoff, Welt
const float HELL = 2.3;
vec3 heraus(vec3 c, bool srgb) { c = clamp((c * (2.51 * c + .03)) / (c * (2.43 * c + .59) + .14), 0., 1.); return srgb ? mix(1.055 * pow(c, vec3(1. / 2.4)) - .055, c * 12.92, lessThan(c, vec3(.0031308))) : c; }
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec3 parkett(vec2 uv, out float glanz) {
	const float B = .11, N = 6.; vec2 p = mat2(vec2(.70711, .70711), vec2(-.70711, .70711)) * uv / B; vec2 z = floor(p), f = p - z; float k = mod(z.x - z.y, 2. * N), l, q; vec2 id;
	if (k < N) { id = vec2(z.x - k, z.y); l = k + f.x; q = f.y; } else { float a = 2. * N - 1. - k; id = vec2(z.x, z.y - a) + 311.; l = a + f.y; q = f.x; }
	float h = hash(id), w = fwidth(p.x) + fwidth(p.y); float fern = smoothstep(.25, 1.2, w); float mas = texture(rausch, vec2(l * .02 + h * 7., q * .22 + h * 3.)).b * .6 + texture(rausch, vec2(l * .006 + h, q * .05 + h * 5.)).r * .7;
	float fuge = min(min(q, 1. - q), min(l, N - l)); float r = mix(smoothstep(.0, .045 + w * .6, fuge), .93, fern); glanz = mix(.75 + .5 * mas, 1., fern);
	return mix(vec3(.17, .085, .04), vec3(.30, .175, .09), mix(h, .5, fern * .6)) * (.55 + .8 * mas) * mix(.35, 1., r);
}
vec3 gold(vec3 n, vec3 v, float dunkel) { vec3 r = reflect(-v, n); float h = r.y * .55 + .45 * dot(r, normalize(vec3(-ort.x, 5., -ort.z))); float e = smoothstep(-.6, .95, h); return mix(vec3(.10, .045, .012), vec3(1.05, .70, .27), e * e) * dunkel + vec3(1., .85, .5) * pow(max(h, 0.), 18.) * .9; }
vec3 saal(vec2 uv, vec3 v) {
	int s = int(stoff.x + .5), w = int(stoff.y + .5); vec3 n = normalize(nor); vec3 c; vec3 L = licht_ * HELL;
	if (s == 0) {                                      // Damast, Ton in Ton
		vec2 q = vec2(uv.x / .66, uv.y / .98); vec2 a = (fract(q) - .5) * 2., b = (fract(q + .5) - .5) * 2.; float m = 0.;
		for (int i = 0; i < 2; i++) { vec2 e = i == 0 ? a : b; float r = length(e * vec2(1., .72)), wi = atan(e.x, e.y); float blatt = .46 + .13 * cos(wi * 6.) + .08 * cos(wi * 2.) - .05 * cos(wi * 12.); m = max(m, smoothstep(.02, -.02, r - blatt) - smoothstep(.02, -.02, abs(r - blatt * .62) - .035) - smoothstep(.02, -.02, r - .12)); }
		m = max(m, smoothstep(.05, .02, abs(abs(a.x) + abs(a.y) * 1.02 - 1.) - .02)); float fern = smoothstep(.02, .12, fwidth(uv.x)); m = mix(clamp(m, 0., 1.), .4, fern); float faden = (sin(uv.y * 1400.) * .5 + .5) * smoothstep(.002, .0005, fwidth(uv.y));
		float gl = pow(max(1. - abs(dot(n, v)), 0.), 2.); c = WANDFARBE[w] * (.84 + m * (.36 + .5 * gl) + .08 * faden) * (.94 + .12 * texture(rausch, uv * .13).r); return c * L;
	}
	if (s == 1) {                                      // Taefelung
		float g = texture(rausch, vec2(uv.x * .9, uv.y * .07)).b * .7 + texture(rausch, vec2(uv.x * .25, uv.y * .03)).r * .5; c = vec3(.060, .034, .022) * (.55 + g);
		if (nor.y < .3 && uv.y > .25 && uv.y < .9) { vec2 q = vec2(abs(fract(uv.x / 1.036 + .5) - .5) * 1.036, uv.y); float d = min(.518 - .09 - q.x, min(q.y - .29, .81 - q.y)); float k = smoothstep(-.012, .0, d) - smoothstep(.03, .045, d); c *= 1. + k * (q.y > .55 ? -.5 : .9); c += vec3(.75, .5, .2) * .35 * (smoothstep(.006, .0, abs(d + .012))); }
		return c * L * 1.5 + pow(max(1. - abs(dot(n, v)), 0.), 4.) * L * .05;
	}
	if (s == 2) {                                      // Vergoldung: Perlstab innen, Blattwerk auf dem Wulst
		float a = 1.; if (uv.y > .001) { float p = uv.x / .045, bl = uv.x / .16; float fern = smoothstep(.02, .09, fwidth(uv.x)); float perle = abs(sin(p * 3.1416)) * step(abs(uv.y - .20), .05), blatt = abs(sin(bl * 3.1416 + sin(uv.y * 30.) * .5)) * smoothstep(.17, .05, abs(uv.y - .56)); a = 1. - mix(.45 * (1. - perle) * step(abs(uv.y - .20), .05) + .42 * (1. - blatt) * smoothstep(.17, .10, abs(uv.y - .56)), .2, fern); n = normalize(n + .30 * vec3(sin(bl * 6.283), cos(bl * 6.283), sin(bl * 6.283)) * smoothstep(.17, .05, abs(uv.y - .56)) * (1. - fern)); }
		a *= .82 + .36 * texture(rausch, ort.xy * .9 + ort.z).r; return gold(n, v, a) * (L * .9 + .05);
	}
	if (s == 4) {                                      // Kuppel mit Rippen
		c = vec3(.80, .765, .69); float r = abs(fract(uv.x) - .5), br = .5 * (1. - .45 * uv.y); float w1 = fwidth(uv.x) + .002; float d = r * br; vec2 feld = vec2(fract(uv.x * 2.), fract(uv.y * 3.)); float k = min(min(feld.x, 1. - feld.x) * .5 * (1. - .45 * uv.y) * 4., min(feld.y, 1. - feld.y) * 1.1); c *= 1. - .22 * smoothstep(.34, .42, k) + .10 * (smoothstep(.27, .31, k) - smoothstep(.34, .36, k)); c = mix(c, vec3(1.15, .80, .30), .9 * (smoothstep(.22, .24, k) - smoothstep(.27, .29, k))); return c * L;
	}
	if (s == 5) { c = vec3(.78, .74, .66) * (.92 + .16 * texture(rausch, ort.xy * .4 + ort.z * .3).r); return c * L * 1.15; }
	if (s == 6) { c = vec3(.15, .078, .040) * (.6 + .9 * texture(rausch, vec2(uv.x * .35, uv.y * 3. + ort.x)).b); return c * L * 1.3 + pow(max(1. - abs(dot(n, v)), 0.), 4.) * L * .06; }
	if (s == 7) { vec2 q = fract(uv / vec2(.25, .19)) - .5; c = vec3(.20, .030, .036) * (.75 + .5 * texture(rausch, uv * 3.).b) * (1. - .55 * exp(-dot(q, q) * 90.)); return c * L * 1.3 + pow(max(dot(reflect(-v, n), vec3(0., 1., 0.)), 0.), 12.) * L * .10; }
	return vec3(.62, .57, .47) * (.85 + .3 * texture(rausch, uv * 6.).b) * L;
}
