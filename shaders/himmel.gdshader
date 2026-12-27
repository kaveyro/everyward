shader_type sky;
render_mode use_debanding;
#include "welt.gdshaderinc"
#include "himmel.gdshaderinc"
uniform bool kodiert = false;
void sky() { vec3 c = ganzer_himmel(EYEDIR, AT_CUBEMAP_PASS); COLOR = kodiert ? AT_CUBEMAP_PASS ? zurueck(c) : aus(c, true) : c; }
