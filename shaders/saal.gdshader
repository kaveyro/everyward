shader_type spatial;
// Der Saal der Galerie. Das Licht ist in Cycles gebacken (blender/galerie.py), hier kommen nur die Stoffe dazu.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "saal.gdshaderinc"
void vertex() { ort = VERTEX; nor = NORMAL; licht_ = COLOR.rgb * COLOR.rgb * 4.; stoff = UV2; }
void fragment() { vec3 v = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(ort, 1.)).xyz); v.y *= sign(MODEL_MATRIX[1][1]); vec3 c = saal(UV, v); if (MODEL_MATRIX[1][1] < 0.) c *= exp(-ort.y * .22); ALBEDO = heraus(c, OUTPUT_IS_SRGB); }
