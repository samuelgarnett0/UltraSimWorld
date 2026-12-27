shader_type spatial;
// Modelled town parts. INSTANCE_CUSTOM = tint + seed. Vertex alpha 0 = tinted.
// UV2.x: 0 matte 3 gloss 4 lamp 5 neon 6 window with a room behind it 7 leaves 8 wood 9 stone
global uniform float night;
global uniform float wet;
#include "res://src/gfx/grow.gdshaderinc"
varying flat float kind;
varying flat float seed;
varying vec3 ldir;
varying vec3 lpos;
varying float soft;
uniform sampler2D leaf : filter_linear_mipmap, repeat_enable;
varying vec3 lp;
varying vec3 ln;
varying float dab;
float h11(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex() {
	kind = floor(UV2.x + 0.5); seed = INSTANCE_CUSTOM.a;
	vec3 c = COLOR.rgb * COLOR.rgb * 1.5;
	COLOR.rgb = mix(c * INSTANCE_CUSTOM.rgb, c, step(0.5, COLOR.a));
	if (kind == 6.0) { ldir = VERTEX - (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; lpos = VERTEX; }
	lp = VERTEX; ln = NORMAL;
	if (kind == 7.0 || kind == 10.0) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float a = sin(TIME * 1.3 + w.x * 0.35 + w.z * 0.27) * 0.6 + sin(TIME * 2.9 + w.x * 1.7 + w.y * 2.1) * 0.25;
		VERTEX.xz += vec2(a, a * 0.6) * 0.012 * clamp(VERTEX.y, 0.0, 5.0);
	}
	VERTEX = grown(VERTEX, MODEL_MATRIX);
	soft = kind == 7.0 ? 1.0 : (kind == 10.0 ? 2.0 : 0.0);
}
vec3 rgb(float h) { return 0.55 + 0.45 * cos(vec3(0.0, 2.1, 4.2) + h * 6.283); }
vec3 room(vec2 uv, vec3 d, float id, bool shop, out float lum) {
	// a box behind the glass, with simple furniture drawn on card planes
	vec3 hs = shop ? vec3(3.4, 1.55, 4.2) : vec3(1.75, 1.45, 3.4);
	vec3 o = vec3(uv, 0.0); if (shop) o.y -= 1.35;
	o.x += (fract(id * 7.3) - 0.5) * 1.2;
	vec3 t = (sign(d) * hs - vec3(o.xy, 0.0)) / d; t.z = hs.z / max(d.z, 0.001);
	float k = min(min(abs(t.x), abs(t.y)), t.z);
	vec3 p = o + d * k;
	vec3 wallc = shop ? vec3(0.86, 0.80, 0.70) : mix(vec3(0.62, 0.46, 0.38), vec3(0.42, 0.52, 0.56), step(0.5, fract(id * 3.7)));
	if (!shop && fract(id * 3.7) > 0.8) wallc = vec3(0.70, 0.60, 0.40);
	vec3 c = wallc; lum = 1.0;
	bool hall = seed > 2.9; if (hall) wallc = vec3(0.74, 0.77, 0.78);
	c = wallc;
	if (k == t.z) { // back wall
		if (hall) { // a front hall: panelled wall, dark doorway, a notice board and a desk
			c = mix(wallc * 0.86, vec3(0.30, 0.42, 0.52), step(p.y, -0.55)); c = mix(c, vec3(0.20, 0.25, 0.30), step(abs(p.x - 1.1), 0.55) * step(p.y, 0.55)); c = mix(c, vec3(0.62, 0.50, 0.36), step(abs(p.x + 0.9), 0.62) * step(abs(p.y - 0.05), 0.36));
			c = mix(c, vec3(0.93, 0.91, 0.85), step(abs(fract(p.x * 3.1) - 0.5), 0.30) * step(abs(p.x + 0.9), 0.56) * step(abs(p.y - 0.06), 0.24)); c = mix(c, vec3(0.47, 0.34, 0.24), step(abs(p.x + 0.7), 1.0) * step(p.y, -0.62));
		} else if (shop) {
			vec2 g = vec2(p.x * 2.2, (p.y + 1.55) * 1.9); vec2 f = fract(g); float it = h21(floor(g) + id * 31.0);
			float shelf = step(0.86, f.y); float gd = step(abs(f.x - 0.5), 0.20 + 0.2 * it) * step(f.y, 0.35 + 0.45 * fract(it * 7.0));
			c = mix(wallc * 0.62, rgb(it * 0.8 + id) * 0.9, gd); c = mix(c, vec3(0.30, 0.18, 0.12), shelf);
		} else {
			float pic = step(abs(p.x - 0.4), 0.42) * step(abs(p.y - 0.25), 0.32); float pin = step(abs(p.x - 0.4), 0.36) * step(abs(p.y - 0.25), 0.26);
			c = mix(c, vec3(0.16, 0.10, 0.08), pic); c = mix(c, rgb(id * 5.0) * 0.8, pin);
			c = mix(c, vec3(0.30, 0.19, 0.14), step(abs(p.x + 0.95), 0.42) * step(p.y, 0.55));
			c *= mix(0.92, 1.06, step(0.5, fract(p.x * 3.0)));
		}
		lum = 0.92;
	} else if (abs(t.y) == k) { c = d.y > 0.0 ? wallc * 1.15 : mix(vec3(0.34, 0.20, 0.13), vec3(0.42, 0.26, 0.17), step(0.5, fract(p.x * 2.5))); lum = d.y > 0.0 ? 1.1 : 0.72; }
	else { c = wallc * 0.80; lum = 0.8; }
	// card at mid depth: sofa, lamp or plant / counter and displays
	float z = shop ? 0.75 : 1.35; vec2 q = (o + d * (z / max(d.z, 0.001))).xy;
	if (hall) {}
	else if (shop) {
		float cx = floor(q.x * 1.35); float r = h21(vec2(cx, id * 17.0)); vec2 f = vec2(fract(q.x * 1.35) - 0.5, q.y + 1.22);
		float plinth = step(abs(f.x), 0.36) * step(f.y, 0.30);
		float body = step(length(vec2(f.x, max(0.0, abs(f.y - 0.55 - r * 0.25) - 0.18 - r * 0.2)) * vec2(1.0, 1.0)), 0.13 + 0.10 * fract(r * 5.0));
		c = mix(c, rgb(r + id * 2.0) * (0.75 + 0.35 * step(f.x, 0.02)), body); lum = mix(lum, 1.0, body);
		c = mix(c, vec3(0.93, 0.90, 0.84) * (0.7 + 0.3 * step(f.x, 0.1)), plinth);
	} else {
		float r = fract(id * 11.0);
		if (r > 0.35) { float s = step(abs(q.x + 0.2), 0.95) * step(q.y, -0.55) + step(abs(abs(q.x + 0.2) - 0.92), 0.13) * step(q.y, -0.38); c = mix(c, rgb(id * 9.0) * 0.55, clamp(s, 0.0, 1.0)); }
		vec2 l = q - vec2(0.9, 0.10); float sh = step(abs(l.x), 0.20 - l.y * 0.35) * step(abs(l.y), 0.17); c = mix(c, vec3(1.0, 0.86, 0.55), sh); lum = mix(lum, 1.7, sh); c = mix(c, vec3(0.1), step(abs(l.x), 0.018) * step(l.y, -0.17));
	}
	return c * lum;
}
void fragment() {
	vec3 c = COLOR.rgb; vec3 em = vec3(0.0); ROUGHNESS = 1.0; SPECULAR = 0.0;
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	if (kind == 6.0) {
		bool shop = seed >= 1.0; float id = fract(seed * 0.97 + 0.013);
		vec3 d = normalize(ldir); float lum;
		vec3 rm = room(UV, d, id, shop, lum);
		float on = shop ? 1.0 : step(0.40, fract(id * 31.7)) * smoothstep(0.35 + id * 0.4, 0.5 + id * 0.4, night);
		vec3 lamp = fract(id * 17.0) > 0.88 && !shop ? mix(vec3(0.35, 0.6, 1.2), vec3(0.7, 0.4, 1.1), step(0.5, fract(TIME * 0.7 + id * 9.0))) : mix(vec3(1.25, 0.80, 0.42), vec3(1.25, 1.0, 0.68), fract(id * 5.0));
		vec3 inside = rm * mix(mix(vec3(0.20, 0.26, 0.38), vec3(0.55, 0.52, 0.55), shop ? 1.0 : 0.0), vec3(0.03, 0.04, 0.10), night);
		// curtains and blinds
		float cl = 0.0; vec3 cc = vec3(0.0);
		if (!shop) {
			float w = fract(id * 7.0); vec2 u = UV + d.xy / max(d.z, 0.001) * 0.10; float fold = 0.80 + 0.28 * step(0.5, fract(u.x * 9.0));
			cc = (fract(id * 13.0) > 0.66 ? vec3(0.78, 0.32, 0.34) : (fract(id * 13.0) > 0.33 ? vec3(0.86, 0.80, 0.68) : vec3(0.30, 0.46, 0.58))) * fold;
			cl = step(mix(0.24, 0.60, w), abs(u.x)) * step(0.18, id); if (id > 0.86) { cl = 1.0; cc *= 0.95; } if (id < 0.10) { cl = step(-0.05, u.y); cc = vec3(0.86, 0.82, 0.72) * (0.86 + 0.14 * step(0.18, fract(u.y * 14.0))); }
		}
		inside = mix(inside, cc * mix(0.62, 0.05, night), cl);
		vec3 lit = mix(rm * lamp, cc * lamp * 0.85, cl) * on;
		// what the glass mirrors: sky above, street below, drawn as clean diagonal bands
		float sky = smoothstep(-0.05, 0.10, r.y); float s = (UV.x + UV.y * 0.75 + r.x * 1.6 + id * 3.0) * 0.62; float band = step(0.62, fract(s)) * step(fract(s), 0.90) + step(0.94, fract(s));
		vec3 rf = mix(vec3(0.16, 0.20, 0.32), vec3(0.50, 0.74, 0.92), sky) + band * vec3(0.16, 0.18, 0.16) * sky;
		float k = shop ? 0.26 + 0.30 * band * sky : 0.50 + 0.25 * band * sky;
		c = mix(inside, rf * (1.0 - night), clamp(k + fres * 0.5, 0.0, 1.0) * (1.0 - night * 0.9));
		em = lit * night * (shop ? 0.95 : 1.05) + (shop ? rm * 0.10 * (1.0 - night) : vec3(0.0));
	} else if (kind == 3.0) {
		float g = smoothstep(0.12, 0.18, r.y) * 0.30 + smoothstep(0.55, 0.60, r.y) * 0.30;
		c = mix(c, vec3(0.80, 0.90, 1.0) * mix(1.0, 0.15, night), g * (0.55 + fres));
	} else if (kind == 4.0) em = c * night * 2.8;
	else if (kind == 5.0) em = c * mix(0.35, 1.9, night);
	else if (kind == 7.0) { c *= 1.0 - wet * 0.15; }
	else if (kind == 10.0) { // leaves painted over the form, thinning to a ragged edge
		vec3 an = abs(ln); vec2 q = an.x > an.y && an.x > an.z ? lp.zy : (an.y > an.z ? lp.xz : lp.xy); vec3 t = texture(leaf, vec2(q.x, -q.y) * 0.62).rgb;
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); if (nv < 0.34 * (1.0 - t.g) * (0.4 + t.r)) discard;
		dab = t.r - 0.5; c *= mix(0.80, 1.16, t.r) * mix(0.90, 1.0, t.g) + t.b * 0.05; c *= 1.0 - wet * 0.15;
	}
	else if (kind == 8.0) { c *= 1.0 - wet * 0.25; }
	else if (kind == 9.0) { c *= 1.0 - wet * 0.20; }
	ALBEDO = c; EMISSION = em + (kind == 6.0 ? vec3(0.0) : c * fres * 0.22 * (1.0 - night * 0.5));
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
void light() {
	if (kind == 6.0) { DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * 0.55; }
	else {
		float n = dot(NORMAL, LIGHT);
		if (soft > 1.5) {
			float k = n + dab * 0.62; float aa = 0.04; float a = smoothstep(0.02 - aa, 0.02 + aa, k), b = smoothstep(0.62 - aa, 0.62 + aa, k), g = smoothstep(-0.42 - aa, -0.42 + aa, k);
			DIFFUSE_LIGHT += LIGHT_COLOR / PI * (0.10 * g + 0.62 * a + 0.38 * b) * mix(0.42, 1.0, ATTENUATION);
		} else if (soft > 0.5) {
			float a = smoothstep(-0.05, 0.05, n); float b = smoothstep(0.52, 0.60, n);
			DIFFUSE_LIGHT += LIGHT_COLOR / PI * (mix(0.10, 0.80, a) + 0.34 * b) * mix(0.35, 1.0, ATTENUATION);
		} else DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * smoothstep(0.02, 0.08, n) * mix(0.80, 1.06, smoothstep(0.3, 0.75, n));
		if (kind == 3.0) SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * smoothstep(0.97, 0.98, dot(NORMAL, normalize(LIGHT + VIEW)));
	}
}
