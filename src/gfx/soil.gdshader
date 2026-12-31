shader_type spatial;
// The county close to: which field you are in comes from the field plan, so edges stay crisp however coarse the ground is.
global uniform float wet;
uniform sampler2DArray surf : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fields : filter_nearest, repeat_disable;
uniform vec4 area;
uniform vec3 pal[15];
varying vec3 w;
varying float veil;
#include "res://src/gfx/veil.gdshaderinc"
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 toned(vec3 c, float t) { return t < 0.5 ? mix(c * vec3(0.42, 0.40, 0.44), c, t * 2.0) : c * (1.0 + (t - 0.5) * 1.1); }
float tex(float l, vec2 uv) { return texture(surf, vec3(uv, l)).r; }
int pl(ivec2 i) { return int(texelFetch(fields, clamp(i, ivec2(0), textureSize(fields, 0) - 1), 0).r * 255.0 + 0.5); }
int plan_at(vec2 q) { // the four nearest squares of the plan take a vote, so no edge runs in steps
	vec2 g = (q - area.xy) / 5.0; ivec2 i = ivec2(floor(g)); vec2 f = g - vec2(i); int a = pl(i); int b = pl(i + ivec2(1, 0)); int c = pl(i + ivec2(0, 1)); int d = pl(i + ivec2(1, 1)); if (a == b && c == d && a == c) return a;
	float wa = (1.0 - f.x) * (1.0 - f.y); float wb = f.x * (1.0 - f.y); float wc = (1.0 - f.x) * f.y; float wd = f.x * f.y; float sa = wa + (a == b ? wb : 0.0) + (a == c ? wc : 0.0) + (a == d ? wd : 0.0); float sb = wb + (b == a ? wa : 0.0) + (b == c ? wc : 0.0) + (b == d ? wd : 0.0); float sc = wc + (c == a ? wa : 0.0) + (c == b ? wb : 0.0) + (c == d ? wd : 0.0); float sd = wd + (d == a ? wa : 0.0) + (d == b ? wb : 0.0) + (d == c ? wc : 0.0);
	return sa >= sb && sa >= sc && sa >= sd ? a : (sb >= sc && sb >= sd ? b : (sc >= sd ? c : d)); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = max(fwidth(w.x), fwidth(w.z)) * 0.8 + 0.002; float far = smoothstep(0.02, 0.2, a); float big = tex(1.0, w.xz / 23.0); float mid = tex(1.0, w.zx / 7.0 + 0.3);
	vec2 q = w.xz + (vec2(tex(1.0, w.xz / 31.0), tex(1.0, w.zx / 31.0 + 0.4)) - 0.5) * 13.0 + (vec2(tex(9.0, w.xz / 2.6), tex(9.0, w.zx / 2.6)) - 0.5) * 0.7;
	int k = plan_at(q); vec3 c = pow(pal[k], vec3(2.2)); float g = tex(9.0, w.xz / 2.6);
	float turn = h21(floor(w.xz / 300.0)) * 3.14; float r = dot(w.xz, vec2(cos(turn), sin(turn))); float near = 1.0 - smoothstep(0.10, 0.45, a);
	if (k == 6) { float f = abs(fract(r / 0.75) - 0.5) * 2.0; c = toned(c, mix(tex(5.0, w.xz / 1.7), 0.5, far)); c *= mix(0.94, mix(0.66, 1.16, smoothstep(0.2, 0.8, f)), near); c *= 0.86 + 0.28 * big; } // furrows
	else if (k == 4 || k == 5 || k == 7) { // rows of a crop, with the wheel marks left through it
		float f = abs(fract(r / 0.36) - 0.5) * 2.0; c = toned(c, mix(g, 0.5, far * 0.8)); c *= mix(0.97, mix(0.80, 1.08, f), near * 0.9); c *= 0.88 + 0.24 * big; float tl = abs(fract(r / 24.0) - 0.5) * 24.0; tl = min(abs(tl - 0.9), 9.0); c = mix(c, c * vec3(0.62, 0.62, 0.50), 1.0 - smoothstep(0.16, 0.24 + a, tl)); }
	else if (k == 11) { c = toned(c, mix(g, 0.5, 0.6)); c *= 0.92 + 0.16 * big; }
	else if (k == 12) { c = toned(c, tex(6.0, w.xz / 5.2)); c *= 0.86 + 0.28 * big; }
	else { c = toned(c, mix(g, 0.5, far * 0.8)); c *= 0.80 + 0.40 * smoothstep(0.35, 0.65, big); c = mix(c, c * vec3(1.22, 1.08, 0.62), smoothstep(0.54, 0.60, mid) * (k == 8 ? 0.2 : 0.55));
		if (k == 8) c = mix(c, vec3(0.16, 0.10, 0.05), smoothstep(0.45, 0.6, tex(1.0, w.xz / 3.1)) * 0.6);
		vec2 fc = floor(w.xz * 3.0); float fh = h21(fc); vec2 fo = fract(w.xz * 3.0) - 0.5 - (vec2(h21(fc + 3.0), h21(fc + 7.0)) - 0.5) * 0.6; c = mix(c, fh > 0.985 ? vec3(0.95, 0.80, 0.25) : vec3(0.92, 0.92, 0.88), step(0.965, fh) * (1.0 - smoothstep(0.07, 0.10, length(fo))) * (1.0 - far) * step(0.5, big + 0.02)); }
	c *= 1.0 - wet * 0.35; veil = veil_at(surf, w); ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * veil * smoothstep(0.02, 0.1, dot(NORMAL, LIGHT)); }
