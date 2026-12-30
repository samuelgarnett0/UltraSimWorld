shader_type spatial;
// UV2.x: 0 grass 1 road 2 paving 3 sand 4 junction 5 car park 6 cobbles 7 planks 8 dirt 9 plaza 10 carpet/lino 11 floorboards 12 tiles
global uniform float night;
global uniform float wet;
uniform sampler2DArray surf : filter_linear_mipmap_anisotropic, repeat_enable;
varying flat float len;
varying flat float style;
varying flat float wide;
varying flat float worn_; // roads: 0 new, 1 falling to bits
varying flat float oneway;
varying vec3 w;
varying float veil; // cloud and tree shade drifting over the town
#include "res://src/gfx/veil.gdshaderinc"
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
vec3 toned(vec3 c, float t) { return t < 0.5 ? mix(c * vec3(0.42, 0.40, 0.44), c, t * 2.0) : c * (1.0 + (t - 0.5) * 1.1); }
float tex(float l, vec2 uv) { return texture(surf, vec3(uv, l)).r; }
vec3 lay(vec2 q, vec2 sz, float vary, float joint, float a) { // courses of blocks: joint line, tone, second random
	q += (texture(surf, vec3(q * 0.31, 1.0)).gb - 0.5) * joint * 0.9; float r = floor(q.y / sz.y); float rr = h21(vec2(r, 3.7)); float wd = sz.x * (1.0 + (rr - 0.5) * vary); float x = q.x / wd + (vary > 0.0 ? h21(vec2(r, 9.1)) : 0.5 * mod(r, 2.0)); float i = floor(x);
	float s0 = vary > 0.0 ? (h21(vec2(i, r)) - 0.5) * 0.42 : 0.0; float s1 = vary > 0.0 ? (h21(vec2(i + 1.0, r)) - 0.5) * 0.42 : 0.0; float fx = x - i; float id = i; float l = s0; float h = 1.0 + s1; if (fx < s0) { id = i - 1.0; h = s0; l = -1.0 + (vary > 0.0 ? (h21(vec2(i - 1.0, r)) - 0.5) * 0.42 : 0.0); } else if (fx > h) { id = i + 1.0; l = h; h = 2.0; }
	float dx = min(fx - l, h - fx) * wd; float dy = min(q.y - r * sz.y, (r + 1.0) * sz.y - q.y); float d = min(dx, dy); float ln = 1.0 - smoothstep(joint * 0.5 - a * 0.4, joint * 0.5 + a, d); ln *= clamp(joint / max(a, 1e-4) * 1.2, 0.0, 1.0);
	return vec3(ln, h21(vec2(id, r) + 7.3), h21(vec2(id, r) * 1.7 + 31.0));
}
void vertex() { len = floor(COLOR.a * 255.0 + 0.5); style = floor(UV2.x + 0.5); wide = UV2.y; float ex = max(UV2.x - style, 0.0); oneway = step(0.24, ex); worn_ = style == 1.0 || style == 13.0 ? (ex - oneway * 0.25) * 5.0 : 0.45; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// sheets laid on sheets: the upper one is drawn a hair nearer, more so with distance, or a phone cannot tell which is on top
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); float up = style == 20.0 ? 0.0 : (style == 14.0 ? 0.0002 : (style == 0.0 ? 0.0004 : (style == 23.0 ? 0.0010 : (style == 4.0 || style == 9.0 ? 0.0006 : 0.0005)))); if (PROJECTION_MATRIX[3][3] < 0.5) v.xyz *= 1.0 - up; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	vec2 p = UV; vec3 c = COLOR.rgb;
	float a = max(fwidth(w.x), fwidth(w.z)) * 0.8 + 0.002;
	float far = smoothstep(0.02, 0.2, a);
	float gloss = 0.0;
	float big = tex(1.0, w.xz / 23.0); float mid = tex(1.0, w.zx / 7.0 + 0.3);
	if (style == 0.0) {
		float g = tex(9.0, w.xz / 2.6); float g2 = tex(9.0, w.zx / 9.0);
		c = toned(c, mix(g, 0.5, far * 0.8)); c *= 0.80 + 0.40 * smoothstep(0.35, 0.65, big); c = mix(c, c * vec3(1.22, 1.08, 0.62), smoothstep(0.54, 0.60, mid) * 0.55);
		vec2 fc = floor(w.xz * 3.0); float fh = h21(fc); vec2 fo = fract(w.xz * 3.0) - 0.5 - (vec2(h21(fc + 3.0), h21(fc + 7.0)) - 0.5) * 0.6;
		c = mix(c, fh > 0.985 ? vec3(0.95, 0.80, 0.25) : vec3(0.92, 0.92, 0.88), step(0.965, fh) * (1.0 - smoothstep(0.07, 0.10, length(fo))) * (1.0 - far) * step(0.5, big + 0.02));
	} else if (style == 1.0 || style == 4.0 || style == 13.0) {
		float t = tex(5.0, w.xz / 3.6); c = toned(c, t); c *= 0.86 + 0.28 * big; c = mix(c * vec3(0.70, 0.71, 0.76), c, smoothstep(0.0, 0.40, worn_)); c *= 1.0 + 0.10 * smoothstep(0.6, 1.0, worn_);
		vec2 pc = floor(w.xz / vec2(5.5, 7.0)); vec2 pf = fract(w.xz / vec2(5.5, 7.0)) * vec2(5.5, 7.0); float ph = h21(pc); // tarmac repairs
		vec2 pd = abs(pf - vec2(2.6, 3.4)) - vec2(0.5 + ph * 1.2, 0.6 + fract(ph * 7.0) * 1.6); float pm = max(pd.x, pd.y);
		float pt = step(1.0 - 0.42 * worn_, ph) * step(0.12, worn_); c = mix(c, c * mix(0.72, 1.14, step(0.93, ph)), pt * step(pm, 0.0)); c = mix(c, c * 0.55, pt * (1.0 - smoothstep(0.03, 0.03 + a, abs(pm))));
		gloss = smoothstep(0.50, 0.545, tex(1.0, w.xz / vec2(9.0, 12.0) + 0.7));
		if (worn_ > 0.5) { // cracks wander across it, and here and there the top has gone
			float near = 1.0 - smoothstep(0.02, 0.09, a); vec2 cw = w.xz + (vec2(ns(w.xz * 1.9), ns(w.xz * 1.9 + 8.0)) - 0.5) * 0.7; float na = ns(cw * 0.42), nb = ns(cw * 0.30 + 21.0); float mp = max(length(fwidth(cw)), 0.0005); float r1 = min(abs(na - 0.5) / max(fwidth(na) / mp, 0.10), abs(nb - 0.5) / max(fwidth(nb) / mp, 0.08)); float cr = (1.0 - smoothstep(0.012, 0.020 + mp * 0.7, r1)) * smoothstep(0.42, 0.50, ns(w.xz * 0.16 + 5.0)); c = mix(c, c * 0.42, cr * near * smoothstep(0.5, 0.75, worn_));
			vec2 hc = floor(w.xz / 6.5); float hh = h21(hc + 11.0); vec2 hf = (fract(w.xz / 6.5) - 0.3 - vec2(h21(hc + 3.0), h21(hc + 5.0)) * 0.4) * 6.5; float hr = length(hf * vec2(1.0, 0.8 + hh * 0.5)) + (tex(1.0, w.xz / 1.7) - 0.5) * 0.9; float R = 0.26 + 0.34 * h21(hc + 17.0); float on = step(1.0 - 0.46 * smoothstep(0.6, 1.0, worn_), hh);
			float pit = on * (1.0 - smoothstep(R - a, R + a, hr)); c = mix(c, vec3(0.20, 0.185, 0.18) * (0.75 + 0.5 * tex(5.0, w.xz / 0.9)), pit); c = mix(c, c * 0.45, on * (1.0 - smoothstep(0.025, 0.035 + a, abs(hr - R)))); c = mix(c, c * 1.16, on * step(R, hr) * (1.0 - smoothstep(0.0, 0.10, hr - R - 0.03))); gloss = max(gloss, pit);
		}
		if (style != 4.0) {
			float ax = abs(p.x); float e = len > 0.5 && len < 254.5 ? min(p.y, len - p.y) : 99.0;
			float worn = mix(1.0, 0.62 + 0.38 * step(0.44, tex(5.0, w.xz / 1.1)), smoothstep(0.05, 0.3, worn_)); worn *= 1.0 - smoothstep(0.55, 1.0, worn_) * (0.30 + 0.60 * step(0.50, tex(5.0, w.zx / 2.3)));
			float z = style == 13.0 ? 4.2 : 0.0;
			float dash = (1.0 - smoothstep(0.06, 0.06 + a, ax)) * step(fract(p.y / 6.0), 0.5) * step(z + 1.4, e) * (1.0 - oneway);
			if (oneway > 0.5) { vec2 ar = vec2(p.x - 1.15, (fract(p.y / 19.0) - 0.5) * 19.0); float sh = step(abs(ar.x), 0.075) * step(abs(ar.y + 0.6), 1.3); float hd = step(0.5, ar.y) * step(ar.y, 1.9) * step(abs(ar.x), (1.9 - ar.y) * 0.30); dash = max(sh, hd) * step(z + 2.0, e); }
			float yl = ((1.0 - smoothstep(0.045, 0.045 + a, abs(ax - (wide - 0.36)))) + (1.0 - smoothstep(0.045, 0.045 + a, abs(ax - (wide - 0.58))))) * step(z + 0.2, e) * step(e, 14.0);
			float bay = wide < 4.0 ? 0.0 : (1.0 - smoothstep(0.04, 0.04 + a, abs(ax - (wide - 1.92)))) * step(fract(p.y / 1.3), 0.55) * step(14.6, e) + step(abs(e - 14.6), 0.05 + a) * step(wide - 1.92, ax); // parking down the kerb
			float stop = style == 13.0 ? 0.0 : step(abs(e - 0.45), 0.10 + a) * step(fract(p.x / 0.9), 0.62) + step(abs(e - 0.85), 0.10 + a) * step(fract(p.x / 0.9), 0.62) * 0.0;
			float zeb = style == 13.0 ? step(abs(e - 2.2), 1.35) * step(fract(p.x / 1.05 + 0.25), 0.5) * step(ax, wide - 0.15) : 0.0;
			float zg = style == 13.0 ? step(abs(abs(e - 2.2) - 1.75), 0.06 + a) * step(fract(p.x / 0.5), 0.5) : 0.0;
			c = mix(c, vec3(0.80, 0.80, 0.78), clamp(dash + stop + zeb + zg + bay, 0.0, 1.0) * worn);
			c = mix(c, vec3(0.88, 0.60, 0.06), clamp(yl, 0.0, 1.0) * worn);
			c = mix(c, c * vec3(0.55, 0.50, 0.60), smoothstep(0.32, 0.0, wide - ax)); // gutter
			float mc = floor(p.y / 17.0); vec2 mp = vec2(p.x - (h21(vec2(mc, floor(w.x / 50.0))) - 0.5) * 3.4, (fract(p.y / 17.0) - 0.5) * 17.0); float md = length(mp); // manholes
			c = mix(c, vec3(0.11, 0.115, 0.14), step(md, 0.36)); c = mix(c, vec3(0.24, 0.25, 0.29), step(md, 0.31) * step(0.5, fract((mp.x + mp.y) * 9.0)) * step(0.5, fract((mp.x - mp.y) * 9.0)) * (1.0 - far)); c = mix(c, vec3(0.05, 0.05, 0.08), 1.0 - smoothstep(0.02, 0.02 + a, abs(md - 0.37)));
			vec2 dp = vec2(ax - wide + 0.20, (fract(p.y / 21.0) - 0.5) * 21.0); vec2 dd = abs(dp) - vec2(0.16, 0.27); float dm = max(dd.x, dd.y); // drains
			c = mix(c, vec3(0.05, 0.05, 0.08), step(dm, 0.0)); c = mix(c, vec3(0.26, 0.27, 0.31), step(dm, -0.03) * step(0.45, fract(dp.y * 11.0)));
		}
	} else if (style == 2.0 || style == 9.0) {
		float t = style == 2.0 ? tex(6.0, w.xz / 3.2) : tex(15.0, w.xz / 2.4); c = toned(c, t); c *= 0.86 + 0.28 * big; c = mix(c, c * vec3(0.80, 0.78, 0.86), smoothstep(0.55, 0.58, mid) * 0.7);
		vec2 gc = floor(w.xz * 1.7); vec2 gf = fract(w.xz * 1.7) - 0.5 - (vec2(h21(gc + 5.0), h21(gc + 9.0)) - 0.5) * 0.8; float gh = h21(gc); c = mix(c, c * (gh > 0.95 ? 1.25 : 0.62), step(0.88, gh) * (1.0 - smoothstep(0.028, 0.034, length(gf * vec2(1.0, 0.8)))) * (1.0 - far)); // chewing gum
		gloss = smoothstep(0.50, 0.55, tex(1.0, w.xz / 6.0 + 0.2));
	} else if (style == 20.0) { // big warm stone slabs, laid in courses across the walk
		vec3 b = lay(vec2(w.x, w.z), vec2(0.86, 0.46), 0.5, 0.016, a); float near = 1.0 - smoothstep(0.05, 0.22, a);
		vec3 k = c * (0.91 + 0.18 * b.y); k = mix(k, c * vec3(1.00, 0.95, 0.90), step(0.80, b.z) * 0.7); k = mix(k, c * vec3(0.86, 0.87, 0.88), step(b.z, 0.13) * 0.8); c = mix(c, k, near);
		c *= 1.0 + (tex(1.0, w.xz / 2.3) - 0.5) * 0.22 + (big - 0.5) * 0.30; float st = tex(1.0, w.xz / 4.7 + 0.21); c = mix(c, c * vec3(0.84, 0.81, 0.79), smoothstep(0.545, 0.56, st) * 0.55);
		float tired = max(smoothstep(0.52, 0.68, ns(w.xz / 70.0 + 4.0)), 1.0 - smoothstep(50.0, 95.0, length(w.xz - vec2(-190.0, -290.0)))); // cracked slabs, odd replacements, green in the joints
		float bk = step(0.80, b.y) * near * tired; float ck = abs(ns(w.xz * 2.3 + b.z * 40.0) - 0.5); c = mix(c, c * 0.40, bk * (1.0 - smoothstep(0.015, 0.040, ck))); c = mix(c, c * vec3(0.80, 0.80, 0.82), step(b.z, 0.10) * near * tired); c = mix(c, c * vec3(0.46, 0.41, 0.38), b.x * 0.85); c = mix(c, vec3(0.13, 0.21, 0.07), b.x * near * tired * step(0.52, tex(9.0, w.xz / 1.9))); gloss = smoothstep(0.50, 0.55, tex(1.0, w.xz / 6.0 + 0.2));
	} else if (style == 21.0) { // small brick blocks
		vec3 b = lay(vec2(w.x, w.z), vec2(0.31, 0.135), 0.0, 0.012, a); float near = 1.0 - smoothstep(0.03, 0.12, a);
		vec3 k = c * (0.88 + 0.22 * b.y); k = mix(k, c * vec3(1.02, 0.95, 0.90), step(0.84, b.z) * 0.7); k = mix(k, c * vec3(0.80, 0.81, 0.84), step(b.z, 0.12) * 0.8); c = mix(c, k, near);
		c *= 1.0 + (tex(1.0, w.xz / 2.9) - 0.5) * 0.20 + (big - 0.5) * 0.34; float st = tex(1.0, w.xz / 5.3 + 0.61); c = mix(c, c * vec3(0.84, 0.82, 0.82), smoothstep(0.545, 0.56, st) * 0.6);
		c = mix(c, c * vec3(0.48, 0.44, 0.43), b.x * 0.80); gloss = smoothstep(0.49, 0.54, tex(1.0, w.xz / vec2(7.0, 11.0) + 0.7));
	} else if (style == 23.0) { c = mix(c, vec3(0.30, 0.27, 0.25), step(tex(5.0, w.xz / 1.1), 0.43) * 0.6);
	} else if (style == 14.0) { // kerb stones
		c = toned(c, tex(1.0, w.xz / 2.0)); float j = abs(fract(p.y / 0.92) - 0.5) * 0.92; c *= mix(0.88 + 0.22 * h21(vec2(floor(p.y / 0.92), 3.0)), 0.99, smoothstep(0.12, 0.5, a));
		c = mix(c, c * 0.42, (1.0 - smoothstep(0.012, 0.012 + a, abs(j - 0.46))) * (1.0 - far)); c = mix(c, c * 0.55, 1.0 - smoothstep(0.05, 0.05 + a * 4.0, 1.0 - p.x)); c = mix(c, c * 1.12, 1.0 - smoothstep(0.10, 0.14, p.x));
	} else if (style == 8.0) { c = toned(c, tex(11.0, w.xz / 1.1));
	} else if (style == 3.0) {
		float d = smoothstep(-0.9, -1.7, w.y); c = mix(c, c * vec3(0.62, 0.55, 0.5), d);
		c = toned(c, mix(tex(10.0, w.zx / 5.2), 0.5, far * 0.6)); c *= 0.90 + 0.20 * big;
		vec2 gc = floor(w.xz * 2.3); vec2 gf = fract(w.xz * 2.3) - 0.5 - (vec2(h21(gc + 5.0), h21(gc + 9.0)) - 0.5) * 0.7; float gh = h21(gc); c = mix(c, mix(vec3(0.85, 0.78, 0.68), vec3(0.42, 0.40, 0.42), step(0.96, gh)), step(0.91, gh) * (1.0 - smoothstep(0.05, 0.06, length(gf * vec2(1.0, 1.5)))) * (1.0 - far)); // shells and pebbles
		gloss = d * 0.8;
	} else if (style == 5.0) {
		c = toned(c, tex(5.0, w.xz / 3.6)); c *= 0.86 + 0.28 * big;
		c = mix(c, vec3(0.8), (1.0 - smoothstep(0.05, 0.05 + a, abs(fract(p.x / 2.7) - 0.5) * 2.7)) * step(abs(abs(p.y) - 5.6), 2.4) * (0.62 + 0.38 * step(0.44, tex(5.0, w.xz / 1.1))));
		c = mix(c, c * 0.62, smoothstep(0.56, 0.60, tex(1.0, w.xz / 5.0 + 0.6)) * 0.6); gloss = smoothstep(0.50, 0.545, tex(1.0, w.xz / 10.0 + 0.7));
	} else if (style == 6.0) { c = toned(c, tex(7.0, w.xz / 1.9)); c *= 0.86 + 0.28 * big; gloss = 0.5 * smoothstep(0.45, 0.55, mid) + 0.2;
	} else if (style == 7.0) { c = toned(c, tex(8.0, vec2(p.x, p.y) / vec2(1.7, 2.6))); c *= 0.86 + 0.28 * big; gloss = 0.4;
	} else if (style == 10.0) { c = toned(c, tex(13.0, w.xz / 1.6));
		vec2 dq = abs(fract(vec2(w.x + w.z, w.x - w.z) * 0.42) - 0.5); float dm = max(dq.x, dq.y);
		c = mix(c, c * 1.55 + vec3(0.03, 0.02, 0.0), smoothstep(0.42, 0.44, dm) * 0.55); c = mix(c, c * 0.62, 1.0 - smoothstep(0.13, 0.15, dq.x + dq.y));
	} else if (style == 11.0) { c = toned(c, tex(8.0, w.xz / vec2(1.5, 2.6))); gloss = 0.0;
	} else if (style == 12.0) { vec2 q = floor(w.xz / 0.4); c = toned(c, tex(14.0, w.xz / 1.6)); c *= mix(0.78, 1.0, mod(q.x + q.y, 2.0));
	}
	c *= 1.0 - wet * 0.35 * (style < 9.5 || style > 13.5 ? 1.0 : 0.0);
	float pud = gloss * wet;
	vec3 r = reflect(-VIEW, NORMAL); vec3 wr = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
	vec3 sky = mix(vec3(0.55, 0.68, 0.82), vec3(0.10, 0.09, 0.26), night);
	c = mix(c, sky, pud * 0.42 * (style < 9.5 || style > 13.5 ? 1.0 : 0.0));
	veil = style < 9.5 || style > 13.5 ? veil_at(surf, w) : 1.0; ALBEDO = c; ROUGHNESS = mix(1.0, 0.12, pud); SPECULAR = 0.4 * pud;
}
void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * veil * smoothstep(0.02, 0.1, dot(NORMAL, LIGHT));
	if (ROUGHNESS < 0.6) SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * smoothstep(0.96, 0.985, dot(NORMAL, normalize(LIGHT + VIEW))) * (1.0 - ROUGHNESS) * 0.7;
}
