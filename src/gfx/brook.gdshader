shader_type spatial;
// river water: drifts downstream (UV.y in metres), pale at the edges, broken glints
float h1(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float vn(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float a = fwidth(UV.y) * 0.5; float mid = 1.0 - UV.x * UV.x; float s = UV.y - TIME * (0.35 + 0.5 * mid); float x = UV.x * 4.8; float n = vn(vec2(x * 0.7, s * 0.22)); float m = vn(vec2(x * 1.9 + n * 2.0, s * 0.55 + n)); float f = vn(vec2(x * 3.6, s * 0.9 + m * 1.5));
	vec3 c = COLOR.rgb * mix(0.72, 1.12, n); c = mix(c, COLOR.rgb * 1.35, smoothstep(0.50, 0.56, m) * 0.35);
	c = mix(c, vec3(0.74, 0.88, 0.90), smoothstep(0.80, 0.84, f * 0.6 + m * 0.4) * (1.0 - smoothstep(0.25, 1.4, a)) * 0.8);
	c = mix(c, vec3(0.62, 0.74, 0.70), smoothstep(0.80, 0.96, abs(UV.x) + (m - 0.5) * 0.12) * 0.45); ALBEDO = c; ROUGHNESS = 0.25; SPECULAR = 0.35;
}
