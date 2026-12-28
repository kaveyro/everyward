shader_type spatial;
// Der Rahmen in der Landschaft. Ein Kasten um das Bild zeigt an jeder Stelle, was die Kamera im Saal dort sieht (scripts/durchgang.gd).
render_mode unshaded, cull_front, shadows_disabled, fog_disabled, depth_draw_never;
#include "welt.gdshaderinc"
uniform sampler2D saalbild : filter_linear, repeat_disable; uniform float deck = 1.; uniform bool roh = false; uniform float hell = 1.;
vec3 lin_(vec3 c) { return mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(.04045))); }
vec3 vor_aces(vec3 z) {      // Umkehrung von Godots ACES samt Kontrast 1.08 und Saettigung 1.12, damit der Saal draussen dieselben Farben hat
	vec3 s = mix(1.055 * pow(z, vec3(1. / 2.4)) - .055, z * 12.92, lessThan(z, vec3(.0031308))); float m = dot(s, vec3(1. / 3.)); s = mix(vec3(m), s, 1. / 1.12); s = (s - .5) / 1.08 + .5; z = lin_(clamp(s, 0., 1.));
	const mat3 A = mat3(vec3(.59719, .35458, .04823), vec3(.07600, .90834, .01566), vec3(.02840, .13383, .83777)), B = mat3(vec3(1.60475, -.53108, -.07367), vec3(-.10208, 1.10813, -.00605), vec3(-.00327, -.07276, 1.07602));
	float w = 7. * 1.8; float wt = (w * (w + .0245786) - .000090537) / (w * (.983729 * w + .432951) + .238081); vec3 y = clamp(z * wt * inverse(B), vec3(0.), vec3(.98));
	vec3 a = 1. - .983729 * y, b = .0245786 - .432951 * y, c = -.000090537 - .238081 * y; vec3 x = (-b + sqrt(max(b * b - 4. * a * c, vec3(0.)))) / (2. * a); return max(x * inverse(A) / 1.8, vec3(0.));
}
void fragment() {
	vec4 t = texture(saalbild, SCREEN_UV); if (t.a < .02) discard;
	vec3 c = lin_(clamp(t.rgb / t.a, 0., 1.)); if (!roh) c = vor_aces(c); ALBEDO = aus(c / hell, OUTPUT_IS_SRGB); ALPHA = t.a * deck;
}
