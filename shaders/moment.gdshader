shader_type spatial;
// Teilchen der grossen Momente: Eisglitzer, Bluetenwirbel, Glut, Blasen, Samen, Funken, Staub, Kielwasser aus Sternen.
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "welt.gdshaderinc"
#include "moment.gdshaderinc"
varying vec4 f_; varying float art_;        // 0 Lichtpunkt, 1 Blatt, 2 Blase, 3 Rauch
vec3 kugel(vec4 z) { float c = z.x * 2. - 1., a = z.y * 6.2832, s = sqrt(max(1. - c * c, 0.)); return vec3(s * cos(a), c, s * sin(a)); }
void vertex() {
	vec4 z = INSTANCE_CUSTOM; int w = int(mom.w + .5); float t = mom.z, T = TIME, gr = 0.; vec3 P = vec3(0.); vec4 f = vec4(0.); art_ = 0.; float dreh = T * (1. + 3. * z.y) + z.z * 20.;
	if (w == 0) { float k = zeit4(3., 8., 16., 21.5, t), a = z.x * 6.2832 + t * (.25 + .5 * z.y), y = fract(z.w + t * (.02 + .05 * z.y)); P = vec3(cos(a), 0., sin(a)) * mix(5., 58., z.z * z.z) * (1. - .45 * y); P.y = y * 175.; gr = (.10 + .42 * pow(z.y, 6.)) * k * smoothstep(0., .08, y) * smoothstep(1., .7, y); f = vec4(mix(vec3(.35, 1., .75), vec3(.65, .45, 1.), y) * (1.2 + 2.5 * z.y) * (.4 + .6 * abs(sin(T * (1. + 2. * z.x) + z.w * 50.))), 1.); }
	else if (w == 1) { float k = zeit4(1.2 + 2. * z.y, 5. + 2. * z.y, 17. + 2. * z.x, 21. + 2.5 * z.x, t), a = z.x * 6.2832 + t * (.30 + .45 * z.y), y = fract(z.w + t * (.025 + .035 * z.x)); P = vec3(cos(a), 0., sin(a)) * (19. + 34. * z.z * z.z + 5. * sin(y * 9. + z.x * 6.)) * (.55 + .45 * k); P.y = y * 122. * mix(.3, 1., k); gr = (.30 + .42 * z.y) * k * smoothstep(0., .04, y) * smoothstep(1., .85, y); art_ = 1.; f = vec4(mix(mix(vec3(1., .13, .30), vec3(1., .55, .66), z.y), vec3(1.3, .62, .12), step(.90, z.w)) * .95, 1.); }
	else if (w == 2) {
		vec3 d = kugel(z), c = vec3(0., 38., 0.);
		if (t < 4.4) { float l = fract(z.w + t * .5), k = smoothstep(.2, 2., t); P = c + d * mix(74., 9., l * l); gr = .22 * k * smoothstep(0., .2, l) * (.4 + z.z) * step(z.y, .6); f = vec4(lava(.45 + .55 * l) * 1.6, 1.); }
		else if (z.w < .45) { float q = t - 4.4, l = q / (3. + 7. * z.z); P = c + d * (8. + (26. + 120. * z.z * z.z) * (1. - exp(-q * 1.15))); P.y -= .55 * q * q * (.3 + z.y); gr = (.12 + .55 * z.y * z.y * z.y) * smoothstep(1., .5, l); f = vec4(lava(clamp(.95 - l * .8, 0., 1.)) * 1.8, 1.); }
		else { float l = fract(z.z * 7. + t * (.16 + .12 * z.y)), k = zeit4(5., 7.5, 18.5, 23., t); vec3 a = normalize(cross(d, vec3(.3, 1., .2))); P = c + mom_o.xyz + um(d, a, l * 1.1) * (15. + 24. * sin(l * 3.1416) * (.35 + z.z)); gr = .24 * k * sin(l * 3.1416) * (.4 + z.y); f = vec4(lava(.85 - .5 * l) * 1.7, 1.); }
	}
	else if (w == 3) { float a = z.x * 6.2832 + .6 * sin(t * .3 + z.y * 9.), k = zeit4(1.5 + 3. * z.y, 4. + 3. * z.y, 19., 25., t), y = fract(z.w + t * (.025 + .06 * z.y)); P = vec3(cos(a), 0., sin(a)) * (4. + 74. * z.z) + vec3(sin(T + z.x * 30.), 0., cos(T * .9 + z.y * 30.)) * .9; P.y = y * 150.; if (z.y > .35) { art_ = 2.; gr = (.25 + 1.1 * pow(z.y - .35, 2.5) * 2.4) * (.6 + .6 * y); } else gr = .22; gr *= k * smoothstep(0., .03, y) * smoothstep(1., .9, y); f = vec4(mix(vec3(.15, 1., .9), vec3(.7, .35, 1.), step(.72, fract(z.x * 9.))) * (z.y > .35 ? 1. : 2.2), 1.); }
	else if (w == 4) { float k = zeit4(1.6 + 2. * z.y, 5. + 2. * z.y, 18., 23., t), a = z.x * 6.2832 + t * .12 * (z.y - .3), y = fract(z.w + t * (.02 + .03 * z.y)); P = vec3(cos(a), 0., sin(a)) * (6. + 66. * sqrt(z.z)); P.y = y * 95.; gr = (.08 + .22 * z.y * z.y) * k * smoothstep(0., .05, y) * smoothstep(1., .7, y) * step(z.w, .55); f = vec4((.6 + .5 * cos(6.2832 * (z.x + vec3(0., .33, .67)) + y * 5.)) * (1.2 + 1.8 * z.y), 1.); }
	else if (w == 5) { float k = zeit4(2.8 + 2. * z.y, 5.5 + 2. * z.y, 14., 21., t), y = fract(z.w + t * (.05 + .09 * z.y)), a = z.x * 6.2832 + t * (.5 + .5 * z.y) + y * 2.; P = vec3(cos(a), 0., sin(a)) * (9. + 46. * z.z) * (.75 + .5 * y); P.y = 6. + y * 128.; gr = (.06 + .36 * z.y * z.y * z.y) * k * smoothstep(0., .25, y) * smoothstep(1., .5, y) * step(z.x, .6); f = vec4(lava(.35 + .75 * z.x) * (.9 + 1.4 * z.y) * vec3(1., 1.1, 1.), 1.); }
	else if (w == 6) {
		if (z.w < .45) { float q = mod(t - 8.3 * z.x * 1.2, 6.5), l = q / 6.5, k = zeit4(.2, 2., 21., 26.5, t); art_ = 3.; float a = z.y * 6.2832; P = vec3(cos(a) * 26. * z.z, 1. + 15. * l * (.4 + z.x), -30. + sin(a) * 74. * sqrt(z.z)); gr = (2.2 + 5. * z.x) * (.4 + .6 * l) * k; f = vec4(vec3(.034, .010, .012) * (1. + z.y), .20 * smoothstep(0., .15, l) * smoothstep(1., .4, l)); }
		else { float k = zeit4(1., 4., 20., 26., t), y = fract(z.x * 5. + t * (.03 + .07 * z.y)), a = z.y * 6.2832 + y * 3.; P = vec3(cos(a) * (12. + 34. * z.z), y * 105., -34. + sin(a) * (20. + 62. * z.z)); gr = (.10 + .34 * pow(z.z, 3.)) * k * smoothstep(0., .05, y) * smoothstep(1., .6, y); f = vec4(vec3(1., .13, .08) * (2. + 4. * z.x), 1.); }
	}
	else if (w == 7) {
		if (z.w < .2) { float q = max(t - 2.4 - .3 * z.x, 0.), l = q / (3. + 4. * z.y); vec3 d = kugel(z); d.y = abs(d.y); P = vec3(d.x * 30., 26., d.z * 14.) + d * (6. + 46. * z.z) * (1. - exp(-q * 1.3)); P.y -= .5 * q * q; gr = (.14 + .5 * z.z * z.z) * step(.001, q) * smoothstep(1., .6, l); f = vec4(vec3(.75, .85, 1.) * 2., 1.); }
		else { float q = mod(t - z.x * 9., 9.), tb = t - q, l = q / 9.; vec3 k_ = kurs(tb), d = kugel(z.yzwx); float a = 6.2832 * fahrt(tb) * mom_p.x, br = (z.z - .5); vec3 hin = vec3(sin(a), 0., -cos(a)), se = vec3(cos(a), 0., sin(a)); P = vec3(0., 17., -4.) + k_ - hin * (4. + 26. * z.y) + se * br * (16. + 40. * l) + d * (3. + 9. * l); P.y -= 5. * l + 3.; gr = (.05 + .42 * pow(z.w, 7.)) * smoothstep(4., 7., tb) * smoothstep(38., 34., tb) * smoothstep(1., .35, l); f = vec4(mix(mix(vec3(.45, .6, 1.), vec3(1., .55, .95), z.z), vec3(1., .95, .8), step(.8, z.y)) * (.5 + 1.7 * abs(sin(T * (1. + 2. * z.y) + z.x * 60.))), 1.); }
	}
	float dr = w == 4 || w == 6 ? .7853982 : w == 7 ? -.7853982 : 0.; P.xz = vec2(P.x * cos(dr) + P.z * -sin(dr), P.x * sin(dr) + P.z * cos(dr)); vec3 v = vec3(mom.x, hoehe(mom.xy, wahrheit(mom.xy)), mom.y) + P; float a_; vec2 r_; v = biege(v, a_, r_);
	vec3 vp = (VIEW_MATRIX * vec4(v, 1.)).xyz; float d = length(vp); if (mom.w < -.5) gr = 0.; if (art_ < .5) gr = gr * 1.6 + .0011 * d * step(.001, gr); gr *= smoothstep(1.5, 5., d) * (art_ > 2.5 ? smoothstep(6., 22., d) : 1.);
	vec2 u = VERTEX.xy; if (art_ > .5 && art_ < 1.5 || art_ > 2.5) u = mat2(vec2(cos(dreh * (art_ > 2. ? .05 : 1.)), sin(dreh * (art_ > 2. ? .05 : 1.))), vec2(-sin(dreh * (art_ > 2. ? .05 : 1.)), cos(dreh * (art_ > 2. ? .05 : 1.)))) * u; if (art_ > .5 && art_ < 1.5) u.y *= .35 + .65 * abs(sin(dreh * 1.7));
	vp.xy += u * gr * 2.; f_ = f; VERTEX = vp;
}
void fragment() {
	vec2 u = UV * 2. - 1.; float r = length(u), a; vec3 c = f_.rgb;
	if (art_ < .5) { a = pow(max(1. - r, 0.), 1.7); c *= 1. + 1.5 * smoothstep(.35, 0., r); }
	else if (art_ < 1.5) a = step(abs(u.x), .75 * (1. - u.y * u.y) * (.7 + .3 * u.y));
	else if (art_ < 2.5) { a = smoothstep(1., .93, r) * (.10 + .75 * smoothstep(.62, .95, r)) + .9 * smoothstep(.22, .08, length(u - vec2(-.35, .4))); c = mix(c, vec3(1.2), smoothstep(.22, .08, length(u - vec2(-.35, .4)))); }
	else a = smoothstep(1., .1, r) * (.35 + .9 * texture(rausch_tex, UV * .5 + f_.rg * 3.).r);
	a *= f_.a; if (a < .012) discard; ALBEDO = aus(c, OUTPUT_IS_SRGB); ALPHA = clamp(a, 0., 1.);
}
