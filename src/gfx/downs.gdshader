shader_type spatial;
// The hills round the town: a patchwork of fields with hedges between, woods in the folds, and a gull cut in the chalk. Painted by position, no textures.
render_mode cull_back, shadows_disabled, specular_disabled;
uniform vec4 haze : source_color = vec4(0.78, 0.87, 0.92, 0.5); // the colour of the air, and how thick
varying vec3 p;
float h1(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float vn(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = p.xz + 9.0 * vec2(sin(p.z * 0.021), sin(p.x * 0.017)); q = vec2(q.x * 0.94 + q.y * 0.34, q.y * 0.94 - q.x * 0.34);
	float row = floor(q.y / 62.0); float w = 70.0 + 60.0 * h1(vec2(row, 3.0)); float x = q.x / w + h1(vec2(row, 7.0)); float col = floor(x); vec2 f = vec2(fract(x) * w, fract(q.y / 62.0) * 62.0);
	float edge = min(min(f.x, w - f.x), min(f.y, 62.0 - f.y)); float k = h1(vec2(col, row + 11.0)); float n = vn(p.xz * 0.045); float fine = vn(p.xz * 0.22);
	vec3 c = k < 0.42 ? vec3(0.330, 0.520, 0.235) : (k < 0.66 ? vec3(0.420, 0.590, 0.270) : (k < 0.80 ? vec3(0.700, 0.640, 0.330) : (k < 0.90 ? vec3(0.560, 0.470, 0.330) : vec3(0.270, 0.455, 0.250))));
	c *= 0.95 + 0.10 * h1(vec2(row, col)) + 0.07 * (n - 0.5);
	if (k > 0.66 && k < 0.90) c *= 1.0 + 0.045 * sin((k < 0.78 ? f.x : f.y) * 1.6) * (1.0 - smoothstep(350.0, 700.0, -VERTEX.z)); // drilled rows
	float top = smoothstep(66.0, 88.0, p.y); c = mix(c, vec3(0.455, 0.590, 0.330) * (0.94 + 0.12 * n), top * 0.85); // open down along the ridge
	float hedge = (1.0 - smoothstep(2.0 + 1.8 * fine, 3.4 + 1.8 * fine, edge)) * (1.0 - top) * step(0.16, vn(p.xz * 0.03 + 40.0)); c = mix(c, vec3(0.165, 0.300, 0.170) * (0.85 + 0.4 * fine), hedge);
	float wood = smoothstep(0.66, 0.69, vn(p.xz * 0.0125 + 7.3) + 0.06 * (fine - 0.5)); c = mix(c, vec3(0.160, 0.325, 0.185) * (0.72 + 0.62 * fine), wood * (1.0 - top * 0.6));
	vec2 g = p.xz - vec2(-215.0, -590.0); float u = abs(g.x) / 58.0; float mid = -30.0 * sin(3.14159 * pow(clamp(u, 0.0, 1.0), 0.62)); // the gull
	float chalk = (1.0 - smoothstep(0.0, 1.5, abs(g.y - mid) - 8.5 * (1.0 - 0.80 * u))) * (1.0 - step(1.0, u)); c = mix(c, vec3(0.95, 0.94, 0.89), chalk);
	c = mix(c, vec3(0.86, 0.84, 0.76), 1.0 - smoothstep(0.52, 0.66, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y + 0.06 * fine)); // bare chalk where it is too steep for grass
	ALBEDO = pow(c, vec3(2.2)); ROUGHNESS = 1.0;
	FOG = vec4(haze.rgb, haze.a * mix(0.62, 1.12, smoothstep(220.0, 900.0, -VERTEX.z)) * mix(1.12, 0.92, smoothstep(0.0, 70.0, p.y)));
}
void light() { float d = dot(NORMAL, LIGHT); DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.34, 1.0, smoothstep(0.10, 0.62, d)) * ATTENUATION; }
