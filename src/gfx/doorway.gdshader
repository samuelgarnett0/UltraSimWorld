shader_type spatial;
// An open front door: a flat panel that looks into a real, deep hallway from any angle.
render_mode unshaded, cull_back, shadows_disabled;
uniform vec4 paper : source_color = vec4(0.72, 0.78, 0.74, 1.0); uniform vec4 leaf : source_color = vec4(0.2, 0.4, 0.5, 1.0); uniform float lamp = 1.0; uniform float seed = 0.0; uniform float opened = 1.0;
varying vec3 lp; varying vec3 eye;
void vertex() { lp = VERTEX; eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float h1(float x) { return fract(sin(x * 91.7 + seed) * 4375.5); }
void fragment() {
	// panel spans x -.58...58, y 0..2.24, facing -Z. The hall runs back along +Z.
	vec2 q = vec2(lp.x, lp.y); vec3 col; const vec3 W = vec3(0.93, 0.91, 0.86);
	if (abs(q.x) > 0.50 || q.y > 2.14 || q.y < 0.05) { col = W * (abs(abs(q.x) - 0.505) < 0.008 || abs(q.y - 2.145) < 0.008 ? 0.45 : 1.0); if (q.y < 0.05) col = vec3(0.55, 0.53, 0.50); }
	else {
		vec3 d = normalize(lp - eye); d.z = max(d.z, 1e-4); vec3 lo = vec3(-0.62, 0.0, 0.0), hi = vec3(0.62, 2.42, 4.4); vec3 o = vec3(q, 0.0);
		vec3 t3 = (mix(lo, hi, step(0.0, d)) - o) / (d + vec3(equal(d, vec3(0.0))) * 1e-5); float t = min(t3.x, min(t3.y, t3.z)); vec3 p = o + d * t; float sh = 1.0;
		vec3 wood = vec3(0.55, 0.38, 0.25);
		if (t == t3.z) { // far wall: a kitchen doorway with light in it
			col = paper.rgb * 0.82; vec2 k = p.xy - vec2(0.12, 0.0); if (abs(k.x) < 0.40 && k.y < 2.02) { col = W * 0.86; if (abs(k.x) < 0.34 && k.y < 1.96) { col = mix(vec3(0.98, 0.86, 0.62), vec3(0.80, 0.66, 0.48), smoothstep(1.9, 0.0, k.y)); if (k.y < 0.88) col = vec3(0.45, 0.52, 0.50); if (k.y > 0.88 && k.y < 0.94) col = vec3(0.86, 0.82, 0.74); if (abs(k.x - 0.12) < 0.05 && k.y > 0.94 && k.y < 1.14) col = vec3(0.72, 0.25, 0.22); } }
		} else if (t == t3.y) {
			if (d.y < 0.0) { vec2 g = p.xz * 4.0; float c = mod(floor(g.x) + floor(g.y), 2.0); col = mix(vec3(0.80, 0.76, 0.68), vec3(0.34, 0.33, 0.36), c); if (h1(1.0) > 0.5) col = wood * (0.85 + 0.15 * step(0.5, fract(p.x * 6.0))); if (abs(p.x) < 0.34 && p.z > 0.8 && p.z < 3.4) { col = mix(vec3(0.55, 0.22, 0.22), vec3(0.22, 0.32, 0.48), step(0.5, h1(2.0))); if (abs(p.x) > 0.29) col = vec3(0.86, 0.78, 0.60); } if (p.z < 0.62 && abs(p.x) < 0.40 && p.z > 0.10) col = vec3(0.45, 0.35, 0.22); }
			else { col = vec3(0.93, 0.91, 0.86); float r = length(p.xz - vec2(0.0, 1.9)); if (r < 0.16) col = vec3(1.0, 0.96, 0.80); }
		} else { // side walls: dado rail, paper, pictures, coats or stairs
			bool right = d.x > 0.0; float s = step(0.5, fract(p.z * 7.0)); col = paper.rgb * (0.94 + 0.06 * s); if (p.y < 0.92) col = W * 0.90; if (abs(p.y - 0.93) < 0.03) col = W * 0.72; if (p.y < 0.12) col = W * 0.98;
			if (right) { // coats on hooks
				for (int i = 0; i < 4; i++) { float x = p.z - 0.75 - float(i) * 0.27; float w = 0.10 + 0.03 * h1(float(i)) + max(0.0, 1.55 - p.y) * 0.05; if (abs(x) < w && p.y > 0.72 + 0.25 * h1(float(i) + 4.0) && p.y < 1.60) { float k = h1(float(i) + 9.0); col = k < 0.3 ? vec3(0.20, 0.27, 0.38) : (k < 0.55 ? vec3(0.62, 0.30, 0.26) : (k < 0.8 ? vec3(0.42, 0.44, 0.36) : vec3(0.80, 0.66, 0.38))); col *= abs(x) > w - 0.012 ? 0.4 : 1.0; } }
				if (abs(p.y - 1.62) < 0.03 && p.z > 0.55 && p.z < 1.80) col = wood;
			} else { // stairs going up away from us
				float st = floor((p.z - 0.9) / 0.26); float top = (st + 1.0) * 0.20; if (p.z > 0.9 && p.y < top) { col = W * 0.80; if (p.y > top - 0.035) col = wood; if (fract((p.z - 0.9) / 0.26) < 0.05) col *= 0.7; } else if (p.z > 0.9) { float hr = (p.z - 0.9) / 0.26 * 0.20 + 0.92; if (abs(p.y - hr) < 0.035) col = wood * 0.8; else if (p.y < hr && fract(p.z * 7.7) < 0.16) col = W * 0.95; }
			}
			if (!right && p.z < 0.94 && p.y < 2.10) { col = leaf.rgb; vec2 g = vec2(abs(p.z - 0.47) - 0.20, abs(p.y - (p.y > 1.02 ? 1.52 : 0.52)) - 0.34); float pe = max(g.x, g.y); col *= abs(pe) < 0.012 ? 0.55 : (pe < 0.0 ? 1.12 : 1.0); if (abs(p.z - 0.86) < 0.03 && abs(p.y - 1.04) < 0.05) col = vec3(0.86, 0.74, 0.42); if (abs(p.z - 0.94) < 0.015) col = W * 0.4; }
			vec2 f = vec2(p.z - (right ? 2.7 : 3.9), p.y - 1.55); vec2 a = abs(f) - vec2(0.17, 0.22); if (max(a.x, a.y) < 0.0) { col = wood * 0.6; if (max(a.x, a.y) < -0.03) col = mix(vec3(0.62, 0.76, 0.82), vec3(0.88, 0.78, 0.56), step(f.y, -0.03 + 0.05 * sin(f.x * 14.0))); }
			sh = right ? 0.92 : 0.80;
		}
		float glow = exp(-length(p - vec3(0.0, 2.3, 1.9)) * 0.42); col *= sh * mix(0.42, 1.18, clamp(glow * 1.7, 0.0, 1.0)) * mix(vec3(0.80, 0.86, 0.96), vec3(1.0, 0.93, 0.80), lamp);
		vec3 ep = min(p - lo, hi - p); float e = min(max(ep.x, ep.y), min(max(ep.y, ep.z), max(ep.x, ep.z))); col *= mix(0.45, 1.0, smoothstep(0.0, 0.03, e)); // corners get a pen line
		col *= mix(0.55, 1.0, smoothstep(0.0, 0.10, min(0.50 - abs(q.x), 2.14 - q.y)));
	}
	ALBEDO = pow(col, vec3(2.2));
}
