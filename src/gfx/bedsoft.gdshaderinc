// Everything soft on a bed gives under whoever is on it. The body is a dozen rounded sticks, in the bed's own space (src/world/abed.gd works the same sums out for hands).
uniform vec4 cap_a[14]; // one end, and how thick
uniform vec4 cap_b[14]; // the other end, and how far under the covers it is
uniform int cap_n = 0;
uniform int soft = 0; // 0 mattress, 1 pillow, 2 quilt
uniform float bed_top = 0.5;
uniform float bed_half = 0.7;
uniform float up_to = 0.4; // where the edge of the quilt is
vec2 near_(int i, vec2 p) { vec2 a = cap_a[i].xz; vec2 d = cap_b[i].xz - a; float t = clamp(dot(p - a, d) / max(dot(d, d), 0.0001), 0.0, 1.0); return vec2(distance(p, a + d * t), mix(cap_a[i].y, cap_b[i].y, t)); }
float smin_(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float given(vec3 p) { // how far this bit of mattress or pillow is pressed down
	float y = p.y; float far = soft == 1 ? 0.75 : 0.42;
	for (int i = 0; i < cap_n; i++) { vec2 q = near_(i, p.xz); float r = cap_a[i].w; float e = max(0.0, q.x - r * 0.62); y = smin_(y, q.y - r + e * e / (e + 0.05) * far, 0.018); }
	return p.y - y;
}
float raised(vec2 p) { // how high the quilt has to be here to go over him
	float y = bed_top + 0.030;
	for (int i = 0; i < cap_n; i++) { float w = cap_b[i].w; if (w <= 0.0) continue; vec2 q = near_(i, p); float r = cap_a[i].w + 0.012; float h = mix(bed_top - 0.05, q.y + r + 0.012 - (sqrt(q.x * q.x + r * r) - r) * 1.05, w); y = -smin_(-y, -h, 0.05); }
	return y - bed_top - 0.030;
}
void soften(inout vec3 v, inout vec3 n) {
	if (cap_n == 0) return;
	if (soft == 2) {
		vec2 c = vec2(clamp(v.x, -bed_half, bed_half), max(v.z, -0.97)); float h = raised(c); float over = max(0.0, abs(v.x) - bed_half); float keep = clamp(1.0 - (bed_top + 0.04 - v.y) * 3.0, 0.0, 1.0);
		float hx = raised(c + vec2(0.02, 0.0)); float hz = raised(c + vec2(0.0, 0.02)); v.y += h * keep; n = normalize(n - vec3(hx - h, 0.0, hz - h) / 0.02 * max(n.y, 0.0)); return;
	}
	float g = given(v); if (g <= 0.0002) return; float k = soft == 1 ? 1.0 : smoothstep(bed_top - 0.17, bed_top - 0.03, v.y);
	float gx = given(v + vec3(0.015, 0.0, 0.0)); float gz = given(v + vec3(0.0, 0.0, 0.015)); v.y -= g * k; n = normalize(n + vec3(gx - g, 0.0, gz - g) / 0.015 * max(n.y, 0.0) * k);
}
