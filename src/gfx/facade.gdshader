shader_type spatial;
// Walls, windows, shopfronts and roofs drawn procedurally. UV = metres along/up, UV2.x = style + seed fraction, UV2.y = wall width.
global uniform float night;
global uniform float wet;
uniform sampler2DArray surf : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 rough = vec4(-340.0, -380.0, -100.0, -140.0); // the run-down end of town: x0, z0, x1, z1
varying flat float grim;
varying flat float style;
varying flat float hgt;
varying flat float first;
varying flat float noedge;
varying float relief;
varying flat float seed;
varying flat float wide;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float bx(vec2 p, vec2 c, vec2 h, float a) { vec2 d = abs(p - c) - h; return 1.0 - smoothstep(-a, a, max(d.x, d.y)); }
// painted surface: tone in x, slopes in yz
vec3 tex(float l, vec2 uv) { return texture(surf, vec3(uv.x, -uv.y, l)).rgb; }
vec3 toned(vec3 c, float t) { return t < 0.5 ? mix(c * vec3(0.40, 0.38, 0.42), c, t * 2.0) : c * (1.0 + (t - 0.5) * 1.1); }
void vertex() {
	style = floor(UV2.x + 0.001); seed = fract(UV2.x + 0.001); wide = abs(UV2.y); noedge = step(UV2.y, 0.0);
	float k = floor(COLOR.a * 255.0 + 0.5); hgt = floor(k / 4.0) * 0.5; first = k - floor(k / 4.0) * 4.0; if (hgt > 30.9 && hgt < 40.0) hgt = 59.0; if (k > 254.0) { hgt = 99.0; first = 0.0; } // 31 m stands for any tower at all
	vec2 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; grim = step(rough.x, w.x) * step(rough.y, w.y) * step(w.x, rough.z) * step(w.y, rough.w);
}
void fragment() {
	vec2 p = UV;
	vec3 wall = COLOR.rgb;
	vec3 c = wall;
	vec3 em = vec3(0.0);
	float a = max(fwidth(p.x), fwidth(p.y)) * 0.7 + 0.002;
	float far = smoothstep(0.02, 0.12, a);
	float ink = 0.0;
	vec3 inkc = wall * 0.16;
	if (style < 9.0) {
		// wall texture
		vec2 o = vec2(seed * 7.0, seed * 3.0); vec3 t;
		bool br = style == 1.0 || style == 8.0 || (style == 3.0 && p.y < 2.75) || (style == 4.0 && wall.r - wall.b > 0.12 && wall.g < 0.36);
		if (br) { if (style == 3.0) { c = wall = mix(vec3(0.36, 0.105, 0.052), vec3(0.42, 0.15, 0.075), seed); } t = tex(0.0, p / 1.35 + o); }
		else if (style == 7.0) { float st = step(p.y, 0.95 + 0.05 * sin(p.x * 9.0)) * step(1.0, hgt); t = mix(tex(1.0, p / 4.2 + o), tex(2.0, p / 1.9 + o), max(st, step(60.0, hgt))); c = mix(c, vec3(0.33, 0.29, 0.25), st * step(hgt, 60.0)); }
		else if (style == 6.0) t = tex(12.0, p / vec2(2.4, 5.0) + o);
		else if (style == 3.0) t = tex(11.0, p / 1.5 + o);
		else if (style == 5.0) t = tex(1.0, p / 7.0 + o);
		else t = tex(1.0, p / 4.2 + o);
		c = toned(c, t.x); relief = (t.y - 0.5) * 1.3;
		float w1 = texture(surf, vec3(p / vec2(11.0, 17.0) + o, 1.0)).r;
		c *= 0.88 + 0.24 * w1;
		// rain streaks from the top and splash marks at the foot
		float drip = texture(surf, vec3(p.x / 1.9 + seed, p.y / 60.0, 12.0)).r;
		if (style != 5.0) c = mix(c, c * vec3(0.70, 0.68, 0.72), smoothstep(0.50, 0.44, drip) * smoothstep(3.0, 0.2, hgt - p.y) * 0.55);
		c = mix(c, c * vec3(0.58, 0.56, 0.60), smoothstep(0.85, 0.0, p.y + (w1 - 0.5) * 1.4) * 0.75);
		if (grim > 0.5 && style != 5.0) { // years of nobody bothering: dulled paint, long drips, rising damp, render coming away
			float n2 = texture(surf, vec3(p / 3.3 + o * 1.7, 11.0)).r; float d2 = texture(surf, vec3(p.x / 0.83 + seed * 3.0, p.y / 40.0, 12.0)).r;
			c = mix(c, dot(c, vec3(0.33)) * vec3(1.04, 0.97, 0.88), 0.30) * 0.90;
			c = mix(c, c * vec3(0.62, 0.59, 0.58), smoothstep(0.50, 0.40, d2) * smoothstep(4.2, 0.2, hgt - p.y) * 0.62);
			c = mix(c, c * vec3(0.62, 0.66, 0.50), smoothstep(1.15, 0.15, p.y + (n2 - 0.5) * 3.0) * 0.72);
			if (!br && style != 6.0) {
				float v = texture(surf, vec3(p / vec2(8.5, 7.0) + vec2(seed * 13.0, seed * 5.0), 11.0)).r + (n2 - 0.5) * 0.22; float cut = 0.345 + 0.045 * seed;
				vec3 b = toned(mix(vec3(0.24, 0.105, 0.066), vec3(0.29, 0.15, 0.10), seed), tex(0.0, p / 1.35).x); c = mix(c, c * 0.52, smoothstep(cut + 0.022, cut + 0.016, v)); c = mix(c, b, smoothstep(cut + 0.003, cut - 0.003, v));
			}
		}
		// shade under the eaves, drawn as a hard band
		c = mix(c, c * vec3(0.62, 0.60, 0.68), smoothstep(0.02 + a, -a, hgt - p.y - 0.42 - 0.02 * sin(p.x * 3.0)) * step(p.y, hgt + 0.02) * step(hgt, 60.0));
		// windows
		float fh = 3.0;
		float fl = floor(p.y / fh);
		float cw = style == 5.0 ? 2.0 : (style == 3.0 ? 3.6 : (style == 2.0 ? 2.5 : 2.9));
		float n = max(1.0, floor((wide - 0.6) / cw));
		float cell = wide / n;
		float ci = floor(p.x / cell);
		vec2 q = vec2((fract(p.x / cell) - 0.5) * cell, p.y - fl * fh);
		vec2 hs = vec2(0.52, 0.78); float cy = 1.65;
		if (style == 2.0) { hs = vec2(0.50, 0.95); cy = 1.62; if (fl > 2.0) { hs.y = 0.62; cy = 1.4; } }
		if (style == 3.0) { hs = vec2(1.05, 0.62); cy = 1.75; }
		if (style == 5.0) { hs = vec2(cell * 0.46, 1.25); cy = 1.5; }
		if (style == 7.0) { hs = vec2(0.46, 0.55); cy = 1.6; }
		hs.x = min(hs.x, cell * 0.5 - 0.15);
		bool has = fl >= first && style != 0.0 && style != 6.0 && style != 8.0;
		if (style == 6.0 && p.y > 3.6 && p.y < 4.8) { has = true; hs = vec2(cell * 0.4, 0.35); cy = 1.2; }
		if ((style == 4.0 && fl < 1.0) || (style == 7.0 && hgt > 60.0)) has = false; if (p.y > hgt - 0.5 && hgt < 60.0) has = false;
		float id = h21(vec2(ci + seed * 57.0, fl + seed * 13.0));
		if (has) {
			float frame = bx(q, vec2(0.0, cy), hs + 0.10, a);
			vec3 fc = style == 5.0 ? vec3(0.10, 0.12, 0.2) : vec3(0.86, 0.85, 0.80);
			if (style == 2.0 || style == 4.0) {
				float ped = bx(q, vec2(0.0, cy + hs.y + 0.22), vec2(hs.x + 0.22, 0.08), a);
				c = mix(c, wall * 1.15 + 0.05, ped); ink = max(ink, bx(q, vec2(0.0, cy + hs.y + 0.12), vec2(hs.x + 0.22, 0.02), a));
			}
			c = mix(c, inkc, bx(q, vec2(0.0, cy - 0.03), hs + 0.15, a) * 0.8);
			c = mix(c, fc, frame);
			c = mix(c, wall * 0.75, bx(q, vec2(0.0, cy - hs.y - 0.14), vec2(hs.x + 0.18, 0.06), a));
			float g = bx(q, vec2(0.0, cy), hs, a);
			vec3 r = reflect(-VIEW, NORMAL); vec3 wr = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
			float band = step(0.5, fract((q.x + q.y * 0.8 + wr.x * 2.0 + id) * 0.55));
			vec3 day = mix(vec3(0.10, 0.20, 0.34), vec3(0.42, 0.66, 0.82), band * 0.55 + clamp(wr.y, 0.0, 0.4));
			vec3 gl = mix(day, vec3(0.012, 0.018, 0.05), night);
			// curtains
			float cur = step(0.35, id) * step(hs.x * mix(0.95, 0.35, fract(id * 7.0)), abs(q.x));
			vec3 cc = mix(vec3(0.62, 0.34, 0.30), vec3(0.75, 0.70, 0.55), fract(id * 13.0));
			gl = mix(gl, cc * mix(0.55, 0.06, night), cur * (style == 5.0 ? 0.0 : 1.0));
			float on = step(style == 5.0 ? 0.62 : 0.52, fract(id * 31.7)) * smoothstep(0.35 + id * 0.4, 0.5 + id * 0.4, night);
			vec3 lc = mix(vec3(1.0, 0.62, 0.25), vec3(1.0, 0.82, 0.5), fract(id * 5.0));
			if (fract(id * 17.0) > 0.86) lc = mix(vec3(0.25, 0.5, 1.0), vec3(0.5, 0.3, 0.9), step(0.5, fract(TIME * 0.7 + id * 9.0)));
			float sil = 1.0 - 0.45 * cur;
			em += lc * on * g * 1.15 * sil;
			c = mix(c, gl, g);
			float bars = 0.0;
			if (style == 1.0 || style == 2.0 || style == 4.0 || style == 7.0) bars = max(1.0 - smoothstep(0.025 - a, 0.025 + a, abs(q.x)), 1.0 - smoothstep(0.035 - a, 0.035 + a, abs(q.y - cy)));
			if (style == 3.0) bars = 1.0 - smoothstep(0.03 - a, 0.03 + a, abs(q.x - 0.35));
			if (style == 5.0) bars = 1.0 - smoothstep(0.03 - a, 0.03 + a, abs(q.y - cy - 0.5));
			c = mix(c, fc, bars * g); em *= 1.0 - bars * g * 0.8;
		}
		if (style == 4.0 && p.y < 3.0) { // shop glazing
			float pane = wide / max(2.0, floor(wide / 2.2));
			vec2 s = vec2((fract(p.x / pane) - 0.5) * pane, p.y);
			float g = bx(s, vec2(0.0, 1.35), vec2(pane * 0.5 - 0.06, 0.95), a);
			c = mix(wall * 0.45, vec3(0.05, 0.10, 0.18), g);
			float item = h21(vec2(floor(p.x * 2.6), floor(p.y * 2.2) + seed * 40.0));
			vec3 ic = 0.55 + 0.45 * cos(vec3(0.0, 2.1, 4.2) + item * 6.28 + seed * 9.0);
			float it = bx(fract(vec2(p.x * 2.6, p.y * 2.2)) - 0.5, vec2(0.0, -0.05), vec2(0.34, 0.36 * item + 0.08), 0.03) * step(0.42, p.y) * step(p.y, 1.8) * g;
			c = mix(c, ic * 0.5, it * 0.8);
			em += (vec3(1.0, 0.86, 0.62) * 0.55 + ic * it * 0.5) * g * night;
			c += g * vec3(0.10, 0.16, 0.2) * step(0.55, fract((p.x + p.y) * 0.4)) * (1.0 - night);
		}
		if (style == 2.0) c = mix(c, wall * 0.82, (1.0 - smoothstep(0.05 - a, 0.05 + a, abs(p.y - 3.0))));
		float edge = min(min(p.x, wide - p.x), 9.0);
		ink = max(ink, (1.0 - noedge) * (1.0 - smoothstep(0.03, 0.03 + a, edge)));
	} else if (style < 12.0) { // roofs: 9 slate, 10 tile, 11 flat
		vec2 o = vec2(seed * 7.0, seed * 3.0); vec3 t = style == 9.0 ? tex(3.0, p / 1.7 + o) : (style == 10.0 ? tex(4.0, p / 2.3 + o) : tex(5.0, p / 4.0 + o));
		c = toned(c, t.x); relief = (t.y - 0.5) * 1.3; float w1 = texture(surf, vec3(p / 13.0 + o, 1.0)).r; c *= 0.86 + 0.28 * w1;
		if (style < 11.0) c = mix(c, vec3(0.30, 0.38, 0.16), smoothstep(0.55, 0.60, texture(surf, vec3(p / 5.0 + o, 11.0)).r) * smoothstep(0.52, 0.60, w1) * 0.55);
		if (grim > 0.5) { // slipped and missing tiles, moss
			vec2 g = p / vec2(0.34, 0.30); vec2 id = floor(vec2(g.x + 0.5 * mod(floor(g.y), 2.0), g.y)); float k = h21(id + seed * 57.0); c = mix(c, dot(c, vec3(0.33)) * vec3(1.10, 0.96, 0.88), 0.45) * 0.86;
			if (style < 11.0) { c = mix(c, c * vec3(0.42, 0.40, 0.42), step(0.975, k) * (1.0 - far)); c = mix(c, c * 1.22, step(k, 0.03) * (1.0 - far)); c = mix(c, vec3(0.20, 0.25, 0.10), smoothstep(0.50, 0.60, texture(surf, vec3(p / 2.6 + o, 11.0)).r) * 0.40); }
		}
		ink = max(ink, 1.0 - smoothstep(0.05, 0.05 + a, min(p.x, wide - p.x)));
		c *= 1.0 - wet * 0.3;
	}
	c = mix(c, inkc, clamp(ink, 0.0, 1.0));
	ALBEDO = c; EMISSION = em; ROUGHNESS = 1.0; SPECULAR = 0.0;
	if (wet > 0.0 && style > 8.5) { vec3 wr = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; ALBEDO += vec3(0.10, 0.13, 0.20) * wet * smoothstep(0.2, 0.9, wr.y) * (1.0 - night); }
}
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(0.02, 0.08, ndl) * ATTENUATION;
	float rl = 1.0 + clamp(relief * sign(LIGHT.x) * 1.1, -0.35, 0.25);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * rl * mix(0.78, 1.03, smoothstep(0.10, 0.55, ndl));
}
