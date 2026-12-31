shader_type spatial;
// The county seen from a distance: the same fields as close to, in the same air as the hills. Sinks out of the way where the real ground has been laid.
render_mode cull_back, shadows_disabled, specular_disabled;
uniform vec4 haze : source_color = vec4(0.78, 0.87, 0.92, 0.5);
uniform sampler2D fields : filter_nearest, repeat_disable;
uniform vec4 area; // west, north, how wide, how deep
uniform vec3 pal[15];
varying vec3 p;
float h1(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float vn(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float d = distance(p.xz, CAMERA_POSITION_WORLD.xz); VERTEX.y -= mix(15.0, 1.2, smoothstep(230.0, 340.0, d)); }
int at(vec2 q) { return int(texture(fields, (q - area.xy + 2.5) / area.zw).r * 255.0 + 0.5); }
void fragment() {
	float n = vn(p.xz * 0.045); float fine = vn(p.xz * 0.22); vec2 q = p.xz + (vec2(vn(p.xz * 0.11), vn(p.zx * 0.11 + 5.0)) - 0.5) * 6.0; int k = at(q); vec3 c = pal[k];
	c *= 0.93 + 0.14 * n; if (k > 3 && k < 8) c *= 1.0 + 0.045 * sin((p.x * 0.6 + p.z * 0.8) * 1.6) * (1.0 - smoothstep(350.0, 700.0, -VERTEX.z));
	float far = smoothstep(300.0, 1200.0, -VERTEX.z); float w = mix(3.0, 5.0, far); if (k < 9 && (at(q + vec2(w, 0.0)) != k || at(q + vec2(0.0, w)) != k)) c = mix(c, vec3(0.165, 0.300, 0.170) * (0.85 + 0.4 * fine), 0.85);
	if (k == 8) c *= 0.72 + 0.62 * fine;
	ALBEDO = pow(c, vec3(2.2)); ROUGHNESS = 1.0;
	FOG = vec4(haze.rgb, haze.a * mix(0.55, 1.12, smoothstep(220.0, 1300.0, -VERTEX.z)) * mix(1.12, 0.92, smoothstep(0.0, 70.0, p.y)));
}
void light() { float d = dot(NORMAL, LIGHT); DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.34, 1.0, smoothstep(0.10, 0.62, d)) * ATTENUATION; }
