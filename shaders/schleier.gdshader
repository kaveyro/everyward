shader_type canvas_item;
// Hinter dem Menue: links dunkel genug zum Lesen, rechts bleibt die Welt sichtbar.
uniform float breit = 0.;            // 1: eine Seite ist offen
void fragment() { float a = mix(mix(.86, .10, smoothstep(.16, .62, UV.x)), mix(.90, .76, smoothstep(.72, 1., UV.x)), breit); COLOR = vec4(.045, .05, .085, a * COLOR.a); }
