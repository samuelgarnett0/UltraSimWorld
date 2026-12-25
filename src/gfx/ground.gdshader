shader_type spatial;
// UV2.x: 0 grass 1 road 2 paving 3 sand 4 junction 5 car park 6 cobbles 7 planks 8 dirt 9 plaza 10 carpet/lino 11 floorboards 12 tiles
global uniform float night;
global uniform float wet;
varying flat float style;
varying flat float wide;
varying vec3 w;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
void vertex() { style = floor(UV2.x + 0.5); wide = UV2.y; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = UV; vec3 c = COLOR.rgb;
	float a = max(fwidth(w.x), fwidth(w.z)) * 0.8 + 0.002;
	float far = smoothstep(0.02, 0.2, a);
	float gloss = 0.0;
	if (style == 0.0) {
		float n = ns(w.xz * 0.22); float m = ns(w.xz * 2.4 + 9.0);
		c *= 0.82 + 0.22 * step(0.5, n) + 0.12 * step(0.62, m) * (1.0 - far);
		c = mix(c, vec3(0.9, 0.85, 0.4), step(0.992, h21(floor(w.xz * 5.0))) * (1.0 - far) * 0.7);
	} else if (style == 1.0 || style == 4.0) {
		c *= 0.9 + 0.12 * step(0.55, ns(w.xz * 0.5)) + 0.06 * h21(floor(w.xz * 14.0)) * (1.0 - far);
		gloss = smoothstep(0.60, 0.64, ns(w.xz * vec2(0.55, 0.4) + 3.0));
		if (style == 1.0) {
			float ax = abs(p.x);
			float dash = (1.0 - smoothstep(0.07, 0.07 + a, ax)) * step(fract(p.y / 6.0), 0.5);
			float yl = (1.0 - smoothstep(0.05, 0.05 + a, abs(ax - (wide - 0.28)))) + (1.0 - smoothstep(0.05, 0.05 + a, abs(ax - (wide - 0.50))));
			c = mix(c, vec3(0.80), dash * 0.9);
			c = mix(c, vec3(0.85, 0.62, 0.08), clamp(yl, 0.0, 1.0) * 0.85);
		}
	} else if (style == 2.0 || style == 9.0) {
		float s = style == 2.0 ? 0.9 : 1.6;
		vec2 q = w.xz / s; q.x += 0.5 * mod(floor(q.y), 2.0);
		c *= 0.92 + 0.14 * h21(floor(q));
		vec2 f = abs(fract(q) - 0.5);
		c = mix(c, c * 0.72, smoothstep(0.5 - 0.03 - a, 0.5 - 0.02, max(f.x, f.y)) * (1.0 - far));
		c = mix(c, c * 0.8, step(0.985, h21(floor(w.xz * 6.0))) * (1.0 - far));
		gloss = smoothstep(0.55, 0.65, ns(w.xz * 0.5));
	} else if (style == 3.0) {
		float d = smoothstep(-0.9, -1.7, w.y);
		c = mix(c, c * vec3(0.62, 0.55, 0.5), d);
		c *= 0.92 + 0.1 * step(0.5, ns(w.xz * vec2(0.5, 0.18))) + 0.05 * h21(floor(w.xz * 8.0)) * (1.0 - far);
		gloss = d * 0.8;
	} else if (style == 5.0) {
		c *= 0.92 + 0.08 * h21(floor(w.xz * 10.0)) * (1.0 - far);
		c = mix(c, vec3(0.8), (1.0 - smoothstep(0.05, 0.05 + a, abs(fract(p.x / 2.7) - 0.5) * 2.7)) * step(abs(abs(p.y) - 5.6), 2.4));
	} else if (style == 6.0) {
		vec2 q = w.xz / 0.32; q.x += 0.5 * mod(floor(q.y), 2.0);
		c *= 0.78 + 0.36 * h21(floor(q)) * (1.0 - far) + far * 0.18; gloss = 0.5;
	} else if (style == 7.0) {
		float b = floor(p.x / 0.28); c *= 0.8 + 0.3 * h21(vec2(b, floor(p.y / 3.0 + h21(vec2(b, 1.0)))));
		c = mix(c, c * 0.35, smoothstep(0.46 - a, 0.5, abs(fract(p.x / 0.28) - 0.5)) * (1.0 - far)); gloss = 0.4;
	} else if (style == 10.0) { c *= 0.94 + 0.08 * h21(floor(w.xz * 20.0));
		vec2 dq = abs(fract(vec2(w.x + w.z, w.x - w.z) * 0.42) - 0.5); float dm = max(dq.x, dq.y);
		c = mix(c, c * 1.55 + vec3(0.03, 0.02, 0.0), smoothstep(0.42, 0.44, dm) * 0.55); c = mix(c, c * 0.62, 1.0 - smoothstep(0.13, 0.15, dq.x + dq.y));
	} else if (style == 11.0) {
		float b = floor(w.x / 0.16); c *= 0.82 + 0.26 * h21(vec2(b, floor(w.z / 1.4 + h21(vec2(b, 3.0)))));
		c = mix(c, c * 0.5, smoothstep(0.44, 0.5, abs(fract(w.x / 0.16) - 0.5)) * (1.0 - far));
	} else if (style == 12.0) {
		vec2 q = floor(w.xz / 0.6); c *= mix(0.74, 1.0, mod(q.x + q.y, 2.0));
	}
	c *= 1.0 - wet * 0.35 * step(style, 9.0);
	float pud = gloss * wet;
	vec3 r = reflect(-VIEW, NORMAL); vec3 wr = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
	vec3 sky = mix(vec3(0.55, 0.68, 0.82), vec3(0.10, 0.09, 0.26), night);
	c = mix(c, sky, pud * 0.42 * step(style, 9.0));
	ALBEDO = c; ROUGHNESS = mix(1.0, 0.12, pud); SPECULAR = 0.4 * pud;
}
void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * smoothstep(0.02, 0.1, dot(NORMAL, LIGHT));
	if (ROUGHNESS < 0.6) SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * smoothstep(0.96, 0.985, dot(NORMAL, normalize(LIGHT + VIEW))) * (1.0 - ROUGHNESS) * 0.7;
}
