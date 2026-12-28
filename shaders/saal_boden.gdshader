shader_type spatial;
// Fischgraet im Saal. Darunter steht der Saal noch einmal auf dem Kopf und scheint als Spiegelung durch.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix, depth_draw_always;
#include "saal.gdshaderinc"
void vertex() { ort = VERTEX; nor = NORMAL; licht_ = COLOR.rgb * COLOR.rgb * 4.; stoff = UV2; }
void fragment() { if (weg(ort, CAMERA_POSITION_WORLD, false)) discard;
	vec3 v = normalize(CAMERA_POSITION_WORLD - ort); float g = 1.; vec3 c = parkett(UV, g); ALBEDO = heraus(c * licht_ * HELL, OUTPUT_IS_SRGB); ALPHA = 1. - g * (.05 + .55 * pow(1. - max(v.y, 0.), 4.)); }
