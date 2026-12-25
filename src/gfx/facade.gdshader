shader_type spatial;
// Walls, windows, shopfronts and roofs drawn procedurally. UV = metres along/up, UV2.x = style + seed fraction, UV2.y = wall width.
global uniform float night;
global uniform float wet;
varying flat float style;
varying flat float seed;
varying flat float wide;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float bx(vec2 p, vec2 c, vec2 h, float a) { vec2 d = abs(p - c) - h; return 1.0 - smoothstep(-a, a, max(d.x, d.y)); }
void vertex() { style = floor(UV2.x + 0.001); seed = fract(UV2.x + 0.001); wide = UV2.y; }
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
		if (style == 1.0 || style == 8.0) {
			vec2 b = vec2(p.x / 0.44, p.y / 0.15); b.x += 0.5 * mod(floor(b.y), 2.0);
			vec2 f = fract(b);
			float r = h21(floor(b) + seed);
			c *= mix(0.84 + r * 0.3, 1.0, far);
			c = mix(c, wall * 1.5 + 0.04, (1.0 - step(0.06, f.x) * step(0.12, f.y)) * 0.35 * (1.0 - far));
		} else if (style == 7.0) {
			vec2 b = vec2(p.x / 0.7, p.y / 0.32); b.x += 0.37 * floor(b.y) + 0.2 * sin(floor(b.y) * 7.0);
			c *= mix(0.78 + h21(floor(b) + seed) * 0.42, 1.0, far);
		} else if (style == 6.0) {
			c *= 0.86 + 0.2 * step(0.5, fract(p.x / 0.36));
		} else {
			float stain = h21(vec2(floor(p.x * 1.6), seed * 91.0));
			c *= 1.0 - 0.10 * step(0.72, stain) * smoothstep(3.5, 0.0, mod(p.y, 6.0));
			c *= 0.97 + 0.05 * h21(floor(p * 9.0)) * (1.0 - far);
		}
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
		bool has = style != 0.0 && style != 6.0 && style != 8.0;
		if (style == 6.0 && p.y > 3.6 && p.y < 4.8) { has = true; hs = vec2(cell * 0.4, 0.35); cy = 1.2; }
		if (style == 4.0 && fl < 1.0) has = false;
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
		if (style == 0.0 || style == 3.0) c = mix(c, wall * 0.8, 1.0 - smoothstep(0.03, 0.03 + a, abs(fract(p.y / 3.0) * 3.0)));
		c *= mix(0.72, 1.0, smoothstep(0.0, 0.5, p.y));
		float edge = min(min(p.x, wide - p.x), 9.0);
		ink = max(ink, 1.0 - smoothstep(0.045, 0.045 + a, edge));
	} else if (style < 12.0) { // roofs: 9 slate, 10 tile, 11 flat
		if (style < 11.0) {
			vec2 b = vec2(p.x / 0.42, p.y / 0.30); b.x += 0.5 * mod(floor(b.y), 2.0);
			c *= mix(0.80 + 0.35 * h21(floor(b) + seed), 1.0, far * 0.8);
			c = mix(c, wall * 0.5, (1.0 - step(0.14, fract(b.y))) * 0.6 * (1.0 - far));
			c = mix(c, vec3(0.45, 0.62, 0.3) * 0.5, step(0.94, h21(floor(b * 0.5) + seed * 3.0)) * 0.5);
		} else { c *= 0.9 + 0.12 * h21(floor(p * 5.0)); }
		ink = max(ink, 1.0 - smoothstep(0.05, 0.05 + a, min(p.x, wide - p.x)));
		c *= 1.0 - wet * 0.3;
	}
	c = mix(c, inkc, clamp(ink, 0.0, 1.0));
	ALBEDO = c; EMISSION = em; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float px = max(3.5, VIEWPORT_SIZE.y / 200.0);
	vec2 g = fract(mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * FRAGCOORD.xy / px) - 0.5;
	float lit = smoothstep(0.02, 0.08, ndl);
	float tone = clamp(1.0 - ndl / 0.45, 0.0, 1.0);
	float dots = 1.0 - smoothstep(tone * 0.5 - 0.08, tone * 0.5, length(g));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * (1.0 - dots * 0.4) * ATTENUATION * mix(0.75, 1.0, clamp(ndl * 1.5, 0.0, 1.0));
}
