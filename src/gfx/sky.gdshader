shader_type sky;
uniform vec3 top : source_color = vec3(0.15, 0.4, 0.75);
uniform vec3 mid : source_color = vec3(0.5, 0.75, 0.9);
uniform vec3 low : source_color = vec3(0.95, 0.85, 0.75);
uniform vec3 cloud : source_color = vec3(1.0);
uniform vec3 cloud_sh : source_color = vec3(0.6, 0.6, 0.8);
uniform float cover = 0.45;
uniform float stars = 0.0;
uniform vec3 sun = vec3(0.4, 0.7, 0.3);
uniform vec3 sun_col : source_color = vec3(1.0, 0.95, 0.8);
uniform float moon = 0.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { s += a * ns(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
void sky() {
	vec3 d = EYEDIR; float y = d.y;
	vec3 c = mix(low, mid, smoothstep(-0.02, 0.18, y)); c = mix(c, top, smoothstep(0.12, 0.6, y));
	float sd = dot(d, normalize(sun));
	c += sun_col * (smoothstep(0.90, 1.0, sd) * 0.16);
	c = mix(c, sun_col * 1.5, smoothstep(0.9975, 0.9979, sd));
	if (moon > 0.0) { float md = dot(d, normalize(vec3(0.55, 0.42, 0.35))); float cut = dot(d, normalize(vec3(0.58, 0.45, 0.33))); c = mix(c, vec3(1.0, 0.95, 0.8), smoothstep(0.9982, 0.9985, md) * smoothstep(0.9988, 0.9985, cut) * moon); }
	if (stars > 0.0 && y > 0.0) { vec2 sp = d.xz / (y + 0.35) * 26.0; vec2 f = fract(sp) - 0.5; float h = h21(floor(sp)); c += vec3(1.0) * stars * step(0.86, h) * smoothstep(0.10 * fract(h * 9.0) + 0.02, 0.0, abs(f.x) + abs(f.y)) * smoothstep(0.02, 0.25, y); }
	if (y > 0.005) {
		vec2 p = d.xz / (y + 0.16) * 0.95 + TIME * 0.006;
		float n = fbm(p); float n2 = fbm(p + normalize(sun).xz * 0.16);
		float m = smoothstep(1.0 - cover, 1.0 - cover + 0.014, n + 0.16);
		float sh = step(n + 0.01, n2);
		c = mix(c, mix(cloud, cloud_sh, sh), m * smoothstep(0.005, 0.09, y) * 0.95);
	}
	COLOR = c;
}
