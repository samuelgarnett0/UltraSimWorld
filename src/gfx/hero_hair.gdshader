shader_type spatial;
// Feathered hair: deep navy masses, a few pen strokes, pointed cool highlights.
render_mode cull_disabled, specular_disabled;
stencil_mode write, compare_always, 2;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base : source_color = vec4(0.205, 0.230, 0.315, 1.0);
uniform vec4 sheen : source_color = vec4(0.42, 0.55, 0.70, 1.0);
uniform vec3 sh3 = vec3(0.0);
uniform vec4 flash : source_color = vec4(0.0);
varying vec4 vc; // depth under the hair above, strand, along, outline
varying flat float sid;
varying float far;
void vertex() { vc = CUSTOM0; sid = floor(CUSTOM0.g * 997.0 + 0.5) / 997.0; far = smoothstep(1.2, 5.0, -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z); }
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec3 c = base.rgb * mix(0.86 + 0.30 * sid, 1.0, far * 0.5); ROUGHNESS = 1.0; AO = mix(0.50, 1.0, smoothstep(0.3, 0.92, vc.r)); AO_LIGHT_AFFECT = 0.0;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float x = UV.x;
	float k = dot(wn, K) + (vc.r - 1.0) * 1.1 + (fract(sid * 7.31) - 0.5) * 0.30; float f = form(k, 0.10, 0.55); c *= mix(vec3(0.52, 0.52, 0.68), vec3(1.26, 1.24, 1.20), f) * mix(1.0, 1.10, vc.b);
	float el = UV.y * 90.0; float saw = pow(1.0 - abs(fract(x * 0.9 + sid * 5.0) * 2.0 - 1.0), 1.5); float turn = dot(normalize(wn.xz + 1e-4), normalize(K.xz + vw.xz + 1e-4)); // the ring runs round the crown, brightest between eye and sun
	float c1 = 52.0 + (fract(sid * 11.3) - 0.5) * 10.0, a1 = (2.5 + 8.0 * fract(sid * 19.7)) * saw; float st = smoothstep(1.6, -1.6, abs(el - c1 - x * 3.0) - a1) * step(0.24, fract(sid * 23.1)) * smoothstep(0.25, 0.80, turn) * smoothstep(0.55, 0.8, vc.r);
	ALBEDO = c + sheen.rgb * st * 0.30 * mix(1.0, 0.7, far); vec3 e = rim(c, wn, K, nv, vc.r) * 0.8;
	EMISSION = mix(e * mix(1.0, 0.35, night), flash.rgb, flash.a);
}
void light() {
	float id = sid, x = UV.x, el = UV.y * 90.0, t = vc.b;
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - sh3.z : ATTENUATION;
	float nl = dot(NORMAL, LIGHT) + (vc.r - 1.0) * 1.1 + (h1(id * 3.0) - 0.5) * 0.14;
	float aa = fwidth(nl) + 0.02;
	float l = smoothstep(0.04 - aa, 0.04 + aa, nl) * 0.72 + smoothstep(0.35, 0.95, nl) * 0.40;
	float wx = fwidth(x) * 0.7 + 0.02;
	float x0 = (h1(id * 7.0) - 0.5) * 0.9;
	float ink = smoothstep(0.90 - wx, 0.90 + wx, abs(x)) * 0.75;
	ink = max(ink, (1.0 - smoothstep(0.04, 0.04 + wx, abs(x - x0))) * step(0.25 + 0.3 * h1(id * 5.0), t) * step(t, 0.95) * step(0.62, h1(id * 43.0)));
	ink *= 1.0 - smoothstep(0.10, 0.45, wx);
	float saw = 1.0 - abs(fract(x * 0.9 + id * 5.0) * 2.0 - 1.0); saw = pow(saw, 1.5);
	float c1 = 50.0 + (h1(id * 11.0) - 0.5) * 11.0, a1 = (4.0 + 10.0 * h1(id * 19.0)) * saw;
	float st = smoothstep(1.5, -1.5, abs(el - c1 - x * 3.0) - a1) * step(0.30, h1(id * 23.0));
	float c3 = 14.0 + (h1(id * 29.0) - 0.5) * 20.0, a3 = (3.0 + 6.0 * h1(id * 31.0)) * saw;
	st = max(st, smoothstep(1.0, -1.0, abs(el - c3 + x * 2.0) - a3) * step(0.66, h1(id * 37.0)) * 0.5);
	vec3 col = vec3(l) * (1.0 - ink * 0.9);
	col += sheen.rgb / max(ALBEDO, vec3(0.02)) * st * 0.36 * smoothstep(0.02, 0.30, nl) * smoothstep(0.55, 0.75, vc.r) * (1.0 - ink) * mix(1.0, 0.5, far);
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
