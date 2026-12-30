shader_type canvas_item;
render_mode unshaded;
// What is behind the name of a machine while nobody is playing it. One look for each sort of game.
uniform int mode = 0;
uniform vec4 a : source_color = vec4(0.1, 0.1, 0.3, 1.0);
uniform vec4 b : source_color = vec4(1.0, 0.3, 0.6, 1.0);
uniform vec4 c : source_color = vec4(0.3, 0.9, 1.0, 1.0);
uniform float t = 0.0;
uniform float ar = 1.6;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 9173.7); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment() {
	vec2 u = vec2((UV.x - 0.5) * ar, UV.y - 0.5); vec3 k = a.rgb;
	if (mode == 0) { // a neon road into the sunset
		float hz = 0.06; float y = u.y - hz; k = mix(a.rgb * 0.25, a.rgb, smoothstep(-0.55, 0.0, y));
		vec2 s = u - vec2(0.28, -0.10); float d = length(s); float bar = step(0.34, fract((s.y + 0.3) * 13.0 - t * 0.25) + step(s.y, -0.02)); k += b.rgb * 0.30 * exp(-max(d - 0.26, 0.0) * 7.0); k = mix(k, mix(vec3(1.0, 0.86, 0.35), b.rgb, smoothstep(-0.24, 0.22, s.y)), smoothstep(0.262, 0.257, d) * bar);
		float m = n(vec2(u.x * 5.0 + 3.0, 0.0)) * 0.12 + n(vec2(u.x * 13.0, 4.0)) * 0.04; if (y < 0.0 && -y < m) k = a.rgb * 0.18 + c.rgb * 0.30 * smoothstep(0.012, 0.0, abs(-y - m));
		if (y > 0.0) { float z = 0.10 / (y + 0.012); vec2 g = vec2(u.x * z * 2.2, z * 2.0 + t * 2.4); vec2 w = fwidth(g) * 1.3; vec2 l = smoothstep(w + 0.03, vec2(0.0), abs(fract(g) - 0.5) * -1.0 + 0.5); k = mix(a.rgb * 0.12, c.rgb, max(l.x, l.y) * exp(-z * 0.18) * 0.9); k += b.rgb * 0.35 * exp(-y * 9.0); }
	} else if (mode == 1) { // fog, a moon, and something in it
		float f = n(u * 3.0 + vec2(t * 0.12, 0.0)) * 0.6 + n(u * 7.0 - vec2(t * 0.2, 0.0)) * 0.4; float d = length(u - vec2(0.36, -0.20)); k = mix(a.rgb * 0.25, a.rgb, 1.0 - smoothstep(0.0, 1.0, d)); k = mix(k, c.rgb, smoothstep(0.182, 0.176, d)); k += c.rgb * 0.35 * exp(-d * 4.5);
		for (int i = 0; i < 3; i++) { float fi = float(i); float x = u.x * (3.0 + fi) + t * (0.10 + fi * 0.07); float id = floor(x); float r = 0.10 + 0.22 * h(vec2(id, fi)); if (u.y > 0.30 - r + fi * 0.09) k = mix(a.rgb * (0.30 - fi * 0.09), k, 0.08); }
		k = mix(k, a.rgb * 1.5 + 0.05, f * smoothstep(-0.05, 0.5, u.y) * 0.75); k += b.rgb * 0.18 * smoothstep(0.75, 1.0, n(vec2(t * 3.0, 1.0)));
	} else if (mode == 2) { // stage lights
		k = a.rgb * 0.22; for (int i = 0; i < 6; i++) { float fi = float(i); float x0 = (fi / 5.0 - 0.5) * ar; float an = sin(t * (0.7 + fi * 0.13) + fi * 2.1) * 0.55; vec2 q = u - vec2(x0, -0.56); q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * q; float w = q.y * 0.17; k += mix(b.rgb, c.rgb, mod(fi, 2.0)) * smoothstep(w, w * 0.35, abs(q.x)) * step(0.0, q.y) * exp(-q.y * 1.4) * 0.8; }
		float cr = 0.40 - 0.05 * abs(sin(u.x * 26.0)) - 0.035 * h(vec2(floor(u.x * 8.3), 2.0)) - 0.02 * abs(sin(t * 5.0 + floor(u.x * 8.3))); if (u.y > cr) k = vec3(0.012, 0.012, 0.03);
	} else if (mode == 3) { // a floor that lights up
		float y = u.y + 0.62; float z = 0.55 / max(y, 0.02); vec2 g = vec2(u.x * z * 4.0, z * 5.0 + t * 0.5); vec2 id = floor(g); vec2 f = abs(fract(g) - 0.5); float on = step(0.45, fract(h(id) + floor(t * 2.2) * 0.37)); vec3 cc = mix(b.rgb, c.rgb, h(id + 7.0)); k = mix(a.rgb * 0.3, cc, on * 0.85) * smoothstep(0.5, 0.44, max(f.x, f.y)) * exp(-z * 0.22) * 1.2; for (int i = 0; i < 14; i++) { float fi = float(i); vec2 p = vec2(sin(fi * 2.4 + t * 0.35) * ar * 0.5, cos(fi * 1.7 + t * 0.29) * 0.45); k += 0.55 * mix(c.rgb, vec3(1.0), 0.5) * smoothstep(0.030, 0.006, length(u - p)); }
	} else if (mode == 4) { // inside the headset
		vec2 g = u * 9.0; vec2 r = vec2(1.0, 1.732); vec2 g1 = mod(g, r) - r * 0.5; vec2 g2 = mod(g - r * 0.5, r) - r * 0.5; vec2 q = dot(g1, g1) < dot(g2, g2) ? g1 : g2; vec2 id = g - q; q = abs(q); float e = 0.5 - max(q.x, dot(q, normalize(vec2(1.0, 1.732)))); float pu = sin(length(id) * 0.9 - t * 2.6 + h(id) * 1.5) * 0.5 + 0.5; k = a.rgb * (0.22 + 0.35 * pu * pu); k += c.rgb * smoothstep(0.06, 0.0, e) * (0.15 + 0.85 * pow(pu, 6.0)); k += b.rgb * 0.5 * exp(-abs(u.y - 0.7 * sin(t * 0.8)) * 26.0); k *= 0.92 + 0.08 * sin(UV.y * 900.0);
	} else if (mode == 5) { // a sunburst
		vec2 q = u - vec2(0.26, 0.02); float an = atan(q.y, q.x); float s = smoothstep(-0.03, 0.03, sin(an * 14.0 + t * 0.7)); float d = length(q); k = mix(a.rgb, b.rgb, s); k = mix(k, c.rgb, exp(-d * 3.6) * 0.8); vec2 g = fract(vec2(u.x - u.y, u.x + u.y) * 26.0) - 0.5; k = mix(k, k * 0.62, smoothstep(0.02, -0.02, length(g) - 0.62 * smoothstep(0.25, 1.0, d)));
	} else if (mode == 6) { // sea front: stripes and a tide
		float s = step(0.5, fract(u.x * 5.0 - u.y * 1.4 + t * 0.10)); k = mix(a.rgb, c.rgb, s); for (int i = 0; i < 3; i++) { float fi = float(i); float w = 0.20 + fi * 0.10 + 0.022 * sin(u.x * (9.0 - fi * 2.0) + t * (1.2 + fi * 0.4) + fi * 2.0); if (u.y > w) k = mix(b.rgb, vec3(1.0), smoothstep(0.013, 0.007, u.y - w) + 0.0) * (1.0 - fi * 0.17); }
	} else { // low light over the baize
		float d = length((u - vec2(0.26, -0.05)) * vec2(0.8, 1.2)); float f = n(u * 4.0 + vec2(t * 0.1, -t * 0.06)) * 0.5 + n(u * 9.0 - t * 0.08) * 0.5; k = mix(a.rgb * 1.25, a.rgb * 0.10, smoothstep(0.05, 0.85, d)); k += vec3(1.0, 0.85, 0.55) * 0.26 * f * exp(-d * 2.4); k *= 0.93 + 0.07 * h(floor(UV * vec2(900.0, 560.0)));
	}
	k *= 1.0 - 0.35 * dot(u, u); COLOR = vec4(k, 1.0);
}
