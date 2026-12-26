shader_type spatial;
// Feathered hair: deep navy masses, a few pen strokes, pointed cool highlights.
render_mode cull_disabled, specular_disabled;
stencil_mode write, compare_always, 2;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base : source_color = vec4(0.205, 0.230, 0.315, 1.0);
uniform vec4 sheen : source_color = vec4(0.42, 0.53, 0.70, 1.0);
uniform vec4 skin : source_color = vec4(0.905, 0.735, 0.615, 1.0); // what shows through clippered hair
uniform vec3 sh3 = vec3(0.0);
uniform vec4 flash : source_color = vec4(0.0);
varying vec4 vc; // depth under the hair above, strand, along, outline
varying flat float sid;
varying float far;
void vertex() { vc = CUSTOM0; if (UV.y > 6.0) VERTEX += normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX) * 0.0045;  sid = floor(CUSTOM0.g * 997.0 + 0.5) / 997.0; far = smoothstep(1.2, 5.0, -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z); }
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
// short pointed streaks lying in a ring round the head, several to a lock, each its own length
float streaks(float x, float el, float id, float at_, float len) {
	float s = 0.0;
	for (int i = 0; i < 2; i++) { float q = x * (1.6 + float(i) * 0.9) + id * (5.0 + float(i) * 7.0); float n = floor(q); float r = h1(n * 1.31 + id * 17.0 + float(i) * 3.7); float l = 1.0 - abs(fract(q) * 2.0 - 1.0); float a = len * (0.25 + r) * l; float d = abs(el - at_ - (r - 0.5) * 9.0 - x * 2.0) - a; float e = fwidth(el) * 0.9 + 0.15; s = max(s, smoothstep(e, -e, d) * step(0.52, h1(n * 2.7 + id * 29.0 + float(i))) * smoothstep(0.30, 0.42, l)); }
	return s;
}
void fragment() {
	bool mould = UV.y > 2.0 && UV.y < 6.0, pen = UV.y > 6.0; // big smooth pieces shaded as one, and the few lines drawn on them (tools/art/hero/mould.py)
	if (fwidth(UV.x) > 1.1 && vc.a > 0.01 && !mould) discard; // a strand thinner than a pixel only sparkles
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec3 c = base.rgb * mix(0.95 + 0.10 * sid, 1.0, far); ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float x = UV.x, t = vc.b, el = (UV.y - (mould ? 4.0 : 0.0)) * 90.0;
	float depth = smoothstep(0.34, 0.80, vc.r); // how far under the locks above
	float k = dot(wn, K) * 0.5 + 0.5; c *= mix(vec3(0.46, 0.46, 0.60), vec3(1.0), depth) * mix(vec3(0.66, 0.66, 0.80), vec3(1.14, 1.13, 1.10), smoothstep(0.30, 0.85, k));
	float edge = fwidth(x) * 0.8 + 0.015, fine = 1.0 - smoothstep(0.10, 0.45, fwidth(x)); float ax = abs(x);
	if (!mould) c *= 1.0 - 0.34 * smoothstep(0.80 - edge, 0.80 + edge, ax) * fine; // each lock darkens to its edges
	float x0 = (h1(sid * 7.0) - 0.5) * 0.8, x1 = x0 + (sid < 0.5 ? 0.55 : -0.55); float w = 0.022 + fwidth(x) * 0.6; float ln = max((1.0 - smoothstep(w, w * 2.0, abs(x - x0 * (1.0 - t * 0.5)))) * smoothstep(0.40, 0.52, t + h1(sid * 5.0) * 0.2) * step(0.45, h1(sid * 37.0)), (1.0 - smoothstep(w, w * 2.0, abs(x - x1))) * smoothstep(0.55, 0.65, t) * step(0.5, h1(sid * 13.0))); if (!mould && !pen) c *= 1.0 - 0.55 * ln * fine * step(t, 0.97) * step(0.01, vc.a);
	float turn = dot(normalize(wn.xz + 1e-4), normalize(vw.xz + 1e-4)); float st = streaks(x, el, sid, 38.0 + (h1(sid * 3.0) - 0.5) * 12.0, 11.0) * step(0.34, h1(sid * 61.0)) * smoothstep(0.10, 0.65, turn) * smoothstep(0.62, 0.80, vc.r) * step(0.01, vc.a);
	if (mould) { // one soft ring of shine, its lower edge falling in points
		float a = x * 60.0 + 4.0, n = floor(a / 11.0), f = abs(fract(a / 11.0) * 2.0 - 1.0), r1 = h1(n * 0.37 + 2.0), r2 = h1(n * 1.7 + 9.0); float lo = 29.0 - (1.0 - f) * (3.0 + 13.0 * r1 * r1), hi = 39.0 + 4.0 * r2 + (1.0 - f) * 3.0; float band = smoothstep(hi + 5.0, hi - 4.0, el) * smoothstep(lo - 1.5, lo + 3.0, el) * smoothstep(0.15, 0.60, r1 + 0.35 * (1.0 - f)) * (0.55 + 0.45 * r2);
		c = mix(c, sheen.rgb, band * 0.26 * smoothstep(0.35, 0.85, turn) * smoothstep(0.80, 0.90, vc.r)); c *= mix(1.10, 0.92, smoothstep(50.0, -20.0, el));
	} else if (pen) c = base.rgb * mix(0.34, 0.72, far);
	else c = mix(c, sheen.rgb * (0.72 + 0.28 * k), st * mix(0.80, 0.45, far));
	if (UV.x > 2.5 && !mould) c = mix(skin.rgb * mix(0.62, 1.0, smoothstep(0.42, 0.50, k)), base.rgb * mix(0.62, 1.05, smoothstep(0.42, 0.50, k)), mix(0.42, 0.80, smoothstep(0.02, 0.34, vc.b))); // clippers: a fade from the hairline up
	ALBEDO = c; vec3 e = rim(c, wn, K, nv, depth) * 0.9;
	EMISSION = mix(e * mix(1.0, 0.35, night), flash.rgb, flash.a);
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - sh3.z : ATTENUATION; float nl = dot(NORMAL, LIGHT); float l = smoothstep(-0.25, 0.75, nl) * mix(0.55, 1.0, smoothstep(0.34, 0.80, vc.r));
	DIFFUSE_LIGHT += vec3(l) * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
