shader_type canvas_item;
// Vorschaubild im Atlas. da 1: das Gemaelde, 0: nur die Vorzeichnung auf Leinwand, wie in shaders/gemaelde.gdshader
uniform float da = 1.; uniform float hell_ = 0.;
uniform sampler2D bild : repeat_disable, filter_linear_mipmap;      // dasselbe Bild mit Mipstufen: die Vorzeichnung soll Umrisse zeigen, keine Pinselstriche
float hl(vec2 u) { return dot(textureLod(bild, u, 1.7).rgb, vec3(.3, .6, .1)); }
void fragment() {
	vec2 e = vec2(.0030, .0045), u = UV; float gx = hl(u + vec2(e.x, 0.)) - hl(u - vec2(e.x, 0.)), gy = hl(u + vec2(0., e.y)) - hl(u - vec2(0., e.y));
	vec3 lw = mix(vec3(.60, .56, .48), vec3(.20, .19, .20), smoothstep(.045, .20, length(vec2(gx, gy))) * .6); vec3 c = mix(lw * .62, texture(TEXTURE, u).rgb * (.86 + .22 * hell_), da);
	vec2 r = min(u, 1. - u) * vec2(3., 2.); COLOR = vec4(c * (.72 + .28 * smoothstep(.0, .25, min(r.x, r.y))), COLOR.a);
}
