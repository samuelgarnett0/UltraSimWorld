shader_type spatial;
render_mode specular_disabled;
global uniform float night;
global uniform float wet;
varying vec3 w;
uniform vec3 tint : source_color = vec3(0.6, 0.8, 0.9);
uniform float tint_amt = 0.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = w.xz; float t = TIME;
	float dist = length(CAMERA_POSITION_WORLD - w);
	float shore = q.x - (180.0 + 0.00035 * (q.y + 60.0) * (q.y + 60.0) + 52.0);
	float wv = ns(q * vec2(0.09, 0.035) + vec2(-t * 0.12, t * 0.02)) * 0.6 + ns(q * vec2(0.24, 0.10) + vec2(-t * 0.25, -t * 0.05)) * 0.4;
	vec3 deep = mix(vec3(0.02, 0.17, 0.30), vec3(0.006, 0.012, 0.05), night);
	vec3 mid = mix(vec3(0.03, 0.34, 0.46), vec3(0.012, 0.03, 0.11), night);
	vec3 lite = mix(vec3(0.16, 0.62, 0.66), vec3(0.03, 0.07, 0.20), night);
	vec3 c = mix(deep, mid, step(0.42, wv)); c = mix(c, lite, step(0.62, wv) * 0.8);
	c = mix(c, vec3(0.75, 0.92, 0.95) * mix(1.0, 0.25, night), step(0.775 , wv) * smoothstep(420.0, 60.0, dist));
	if (q.y < 160.0 && shore < 60.0) {
		c = mix(lite * 1.15, c, smoothstep(-2.0, 34.0, shore));
		for (int i = 0; i < 3; i++) {
			float f = fract(t * 0.055 + float(i) / 3.0);
			float pos = mix(34.0, -7.0, f) + ns(vec2(q.y * 0.12, float(i) * 9.0 + t * 0.05)) * 5.0;
			float thick = mix(0.4, 2.2, f);
			float lace = step(0.35, ns(q * 1.1 + float(i) * 5.0));
			float b = smoothstep(thick, thick * 0.6, abs(shore - pos)) * mix(1.0, lace, 0.6) * smoothstep(0.0, 0.2, f) * smoothstep(1.0, 0.88, f);
			c = mix(c, vec3(0.93, 0.98, 1.0) * mix(1.0, 0.35, night), b);
		}
	}
	vec3 r = reflect(-VIEW, normalize(NORMAL + (VIEW_MATRIX * vec4((wv - 0.5) * 0.12, 0.0, (ns(q * 0.7 + t * 0.4) - 0.5) * 0.12, 0.0)).xyz));
	vec3 wr = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	c = mix(c, mix(vec3(0.62, 0.78, 0.9), vec3(0.10, 0.08, 0.24), night), fr * 0.5);
	c = mix(c, tint * (0.35 + 0.75 * step(0.42, wv) + 0.5 * step(0.62, wv)), tint_amt);
	ALBEDO = vec3(0.0); EMISSION = c * mix(0.95, 0.75, wet);
}
