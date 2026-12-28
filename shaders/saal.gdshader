shader_type spatial;
// Der Saal der Galerie. Das Licht ist in Cycles gebacken (blender/galerie.py), hier kommen nur die Stoffe dazu.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "saal.gdshaderinc"
void vertex() { ort = VERTEX; nor = NORMAL; licht_ = COLOR.rgb * COLOR.rgb * 4.; stoff = UV2; }
uniform bool rueck = false;      // die am Bild gespiegelte Zweitfassung zeigt nur den Rahmen
void fragment() { vec3 wo = (MODEL_MATRIX * vec4(ort, 1.)).xyz; int st = int(stoff.x + .5); bool holz = st == 2 || tor_m.z < .1 && (st == 6 || st == 8); if (weg(wo, CAMERA_POSITION_WORLD, holz) || rueck && !am_rahmen(wo, holz)) discard;
	vec3 v = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(ort, 1.)).xyz); v.y *= sign(MODEL_MATRIX[1][1]); vec3 c = saal(UV, v); if (MODEL_MATRIX[1][1] < 0.) c *= exp(-ort.y * .22); ALBEDO = heraus(c, OUTPUT_IS_SRGB); }
