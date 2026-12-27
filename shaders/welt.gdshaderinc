// Die Regeln der Welt. scripts/welt.gd rechnet dasselbe fuer die Fuesse des Spielers nach.
global uniform vec4 w0; global uniform vec4 w1; global uniform vec4 w2;
global uniform vec4 w3; global uniform vec4 w4; global uniform vec4 w5;   // Wellen: x, z, Radius, Wahrheit
global uniform float w_basis;
global uniform vec3 spieler;
global uniform float kruemm;                                              // 1/Radius: >0 Planet, <0 Hohlwelt
global uniform vec4 stimm;                                               // Nord, Ost, Sued, West
global uniform vec4 stimm2;                                              // Nordost, Suedost, Suedwest, Nordwest
global uniform float kosmos;
global uniform float innen;
global uniform sampler2D hoehe_tex : repeat_enable, filter_linear;
global uniform sampler2D maske_tex : repeat_enable, filter_linear;
global uniform sampler2D hoehe2_tex : repeat_enable, filter_linear;
global uniform sampler2D maske2_tex : repeat_enable, filter_linear;
global uniform sampler2D rausch_tex : repeat_enable, filter_linear_mipmap;
#define L_WELT 2048.0
#define FERN 985.0

const vec3 FARBE[9] = vec3[](vec3(.35, .8, 1.), vec3(1., .45, .55), vec3(1., .3, .04), vec3(.15, .9, .85), vec3(.45, 1., .8), vec3(1., .6, .12), vec3(1., .10, .16), vec3(.55, .40, 1.), vec3(1.));

struct Ort { vec4 W; vec4 V; float rand; float hebung; int neu; };

float zappel(vec2 p) { return 9. * sin(p.x * .031 + 1.7 * sin(p.y * .017)) + 7. * sin(p.y * .043 + p.x * .011); }
vec4 eins(float r) { return vec4(float(r > -.5 && r < .5), float(r > .5 && r < 1.5), float(r > 1.5 && r < 2.5), float(r > 2.5 && r < 3.5)); }

void welle(inout Ort o, vec4 w, vec2 p, float z) {
	float e = distance(p, w.xy), d = w.z - e - z * min(e / 60., 1.);
	if (d <= 0.) return;
	float t = clamp(d / (34. + .1 * e), 0., 1.);
	float g = smoothstep(0., 1., t); o.W = mix(o.W, eins(w.w), g); o.V = mix(o.V, eins(w.w - 4.), g);
	float r = 4. * t * (1. - t);
	o.rand = max(o.rand * (1. - t), r); o.hebung = o.hebung * (1. - t) + r * 6. * min(e / 50., 1.);
	if (t > 0.) o.neu = int(w.w + .5);
}
Ort wahrheit(vec2 p) {
	Ort o; o.W = eins(w_basis); o.V = eins(w_basis - 4.); o.rand = 0.; o.hebung = 0.; o.neu = 8; float z = zappel(p);
	welle(o, w0, p, z); welle(o, w1, p, z); welle(o, w2, p, z); welle(o, w3, p, z); welle(o, w4, p, z); welle(o, w5, p, z);
	return o;
}
// Wachstum einer Wahrheit an einem Ort. k: wie viel laenger als die Welle selbst es dauert.
void wuchs1(inout float g, vec4 w, vec2 p, float z, float ich, float k) {
	float e = distance(p, w.xy), d = w.z - e - z * min(e / 60., 1.);
	if (d <= 0.) return;
	float b = 34. + .1 * e;
	g = abs(w.w - ich) < .5 ? max(g, clamp(d / (b * k), 0., 1.)) : g * (1. - clamp(d / b * 1.5, 0., 1.));
}
float wuchs(vec2 p, int ich, float k) {
	float i = float(ich), g = abs(w_basis - i) < .5 ? 1. : 0., z = zappel(p);
	wuchs1(g, w0, p, z, i, k); wuchs1(g, w1, p, z, i, k); wuchs1(g, w2, p, z, i, k); wuchs1(g, w3, p, z, i, k); wuchs1(g, w4, p, z, i, k); wuchs1(g, w5, p, z, i, k);
	return g;
}
float leere(vec4 W, vec4 V) { return max(1. - dot(W, vec4(1.)) - dot(V, vec4(1.)), 0.); }
float misch(vec2 p, vec4 W, vec4 V) {
	vec2 q = (p + .5) / L_WELT; float s = dot(V, vec4(1.)), h = 0.;
	if (s < .9999) { vec4 a = textureLod(hoehe_tex, q, 0.); h = dot(a, W) + leere(W, V) * (dot(a, vec4(.25)) * .32 + 3.); }
	if (s > .0001) h += dot(textureLod(hoehe2_tex, q, 0.), V);
	return h;
}
float hoehe(vec2 p, Ort o) { return misch(p, o.W, o.V) + o.hebung; }

// Kruemmung: flache Weltlage -> Lage auf (oder in) der Kugel. a: Winkel, r: Richtung.
vec3 biege(vec3 v, out float a, out vec2 r) {
	vec2 d = v.xz - spieler.xz; float l = length(d); r = l > .001 ? d / l : vec2(1., 0.);
	a = clamp(l * kruemm, -PI, PI);
	if (abs(kruemm) < 1e-7) return v;
	float s = sin(a * .5);
	return vec3(spieler.x + r.x * (v.y * sin(a) + sin(a) / kruemm), v.y * cos(a) - 2. * s * s / kruemm, spieler.z + r.y * (v.y * sin(a) + sin(a) / kruemm));
}
vec3 drehe(vec3 v, float a, vec2 r) {
	float d = dot(v.xz, r), c = cos(a), s = sin(a); float nd = d * c + v.y * s;
	return vec3(v.x + r.x * (nd - d), -d * s + v.y * c, v.z + r.y * (nd - d));
}
float hash1(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// Lava vor den Fuessen: Kruste, die langsam reisst, und weniger Leuchten, sonst waere das ganze Bild weiss
float kruste(vec2 p, float sicht) { float a = texture(rausch_tex, p / 9. + vec2(TIME * .003, -TIME * .002)).r * .6 + texture(rausch_tex, p / 3.1 - TIME * .002).g * .4, n = smoothstep(120., 15., sicht); return mix(1., .30 + .55 * smoothstep(.56, .34, a), n); }
vec3 lava(float x) { return mix(mix(vec3(.25, .008, .0), vec3(1., .13, .01), smoothstep(.0, .5, x)), vec3(1., .62, .16), smoothstep(.45, 1., x)) * (x * 1.2 + x * x * 2.2); }
bool jenseits(vec2 p) { float l = distance(p, spieler.xz); return abs(kruemm) * FERN < PI && l > FERN - 30. * texture(rausch_tex, p * .01).r; }

float r3(vec2 p) { return textureLod(rausch_tex, p, 0.).r; }
vec3 sterne(vec3 d, float dichte) { vec3 s = vec3(0.); for (int i = 0; i < 2; i++) { vec3 q = d * (90. + 90. * float(i)); vec3 c = floor(q), f = fract(q) - .5; float h = hash1(c.xy + c.z * 37.1); if (h > dichte) { float t = .6 + .4 * sin(TIME * (1. + 3. * fract(h * 77.)) + h * 900.); s += mix(vec3(.6, .75, 1.), vec3(1., .8, .6), fract(h * 331.)) * smoothstep(.34, .0, length(f)) * t * (h - dichte) / (1. - dichte) * 2.; } } return s; }
vec3 milch(vec3 d) { float b = exp(-pow(dot(d, normalize(vec3(.5, .55, .67))) * 3.2, 2.)); float n = r3(d.xy * .5 + d.z * .3) * r3(d.yz * 1.1 + .2) * 2.2; return (mix(vec3(.10, .14, .35), vec3(.55, .28, .5), r3(d.zx * .6)) * n) * b * .9; }
// Himmel des Traums: auch das Wasser rechnet ihn, damit sich die Sterne scharf spiegeln.
vec3 traum(vec3 d, bool grob) {
	float y = max(d.y, 0.); vec3 c = mix(vec3(.085, .050, .20), vec3(.004, .005, .030), pow(y, .40)); c += vec3(.03, .13, .26) * exp(-y * 10.) * .32;
	vec3 gz = normalize(vec3(-.52, .60, -.60)), gu = normalize(cross(gz, vec3(0., 1., 0.))), gv = cross(gu, gz);          // Spiralgalaxie
	float gd = dot(d, gz); if (gd > .2) { vec2 q = vec2(dot(d, gu), dot(d, gv)) / gd; q = mat2(vec2(.88, .47), vec2(-.47, .88)) * q; q.y *= 1.9; float l = length(q), a = atan(q.y, q.x) - TIME * .006;
		float arm = pow(.5 + .5 * cos(2. * a + 5.2 * log(l + .03)), 2.2), st = .45 + 1.1 * r3(q * 1.7 + vec2(cos(a), sin(a)) * .03); float hell = exp(-l * 3.4);
		c += (mix(vec3(1., .78, .55), vec3(.42, .42, 1.), smoothstep(.03, .34, l)) * hell * (.25 + 1.5 * arm * st) + vec3(1., .25, .55) * hell * arm * smoothstep(.60, .78, r3(q * 4.3)) * 1.6 + vec3(1., .85, .65) * exp(-l * 22.) * 1.1) * .62 * smoothstep(1.05, .35, l); }
	c += milch(d.zxy) * .75 * smoothstep(0., .3, y);
	for (int k = 0; k < 3; k++) { float f = float(k); vec2 q = d.xz / (y + .16) * (.5 + f * .16); float w = r3(q * .05 + f * .3 + vec2(TIME * .002, 0.)), b = abs(r3(q * .034 + w * .25 + f * .17) - .5); c += mix(vec3(.10, .75, 1.), vec3(.75, .18, 1.), f * .5) * smoothstep(.05, 0., b) * (.3 + r3(q * .5 + w)) * .115 * smoothstep(.03, .22, y) * smoothstep(1., .5, y); }
	for (int k = 0; k < 3; k++) { vec3 m = normalize(vec3[](vec3(.62, .30, -.72), vec3(.74, .47, -.48), vec3(.44, .55, -.70))[k]); float ra = float[](.085, .038, .022)[k]; vec3 u = normalize(cross(m, vec3(0., 1., 0.))), v = cross(u, m); vec2 q = vec2(dot(d, u), dot(d, v)) / ra; float l = length(q);
		if (dot(d, m) > 0.) { if (l < 1.) { vec3 n = vec3(q, sqrt(1. - l * l)); float li = clamp(dot(n, normalize(vec3(-.75, .35, .35))), 0., 1.); c = mix(vec3(.62, .66, 1.), vec3(.95, .72, .85), r3(q * .16 + float(k) * .3)) * (li * 1.7 + .02) + c * .3; } else c += vec3(.4, .4, .9) * exp(-(l - 1.) * 3.) * .22; } }
	if (!grob) c += sterne(d, .982) * smoothstep(.0, .25, y) * 1.25;
	return c;
}
vec3 aus(vec3 c, bool srgb) { if (!srgb) return c; c = max(c, vec3(0.)); return mix(1.055 * pow(c, vec3(1. / 2.4)) - .055, c * 12.92, lessThan(c, vec3(.0031308))); }      // Browser-Renderer, siehe ausgabe.gdshader
// Derselbe Renderer drueckt beim Schreiben alles unter .03 auf null (Naeherungsformel). Beleuchtetes wird deshalb um SCHUB angehoben, ausgabe.gdshader zieht ihn wieder ab.
const float SCHUB = .035;
vec3 schub(vec3 em, bool srgb) { return srgb ? em + SCHUB : em; }
vec3 zurueck(vec3 s) {        // Umkehrung von Godots Naeherung (linear -> sRGB nach sRGB -> linear) beim Schreiben
	vec3 l = pow((s + .055) / 1.055, vec3(2.4)), v = s + .02;
	for (int i = 0; i < 3; i++) v -= (v * (v * (v * .305306011 + .682171111) + .012522878) - l) / (v * (v * .915918033 + 1.364342222) + .012522878);
	return max(v, vec3(0.));
}
