shader_type spatial;
render_mode unshaded, cull_disabled;
// The front of a machine nobody is on, seen across a room. UV.y 0..1 the screen, 1..2 the lit sign on top, 2..3 the box behind the sign.
uniform int mode = 0; // 0 reels, 1 a painted front, 2 an old tube
uniform sampler2D logo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D bg : source_color, filter_linear_mipmap;
uniform sampler2D sym : source_color, filter_linear_mipmap;
uniform sampler2D tube_b : source_color, filter_nearest;
uniform vec3 hue : source_color = vec3(0.5, 0.2, 0.6);
uniform int cast[5];
uniform float seed = 0.0; uniform float line = 0.0; uniform float lines = 20.0; uniform vec3 two : source_color = vec3(1.0, 0.85, 0.4);
uniform vec2 cells = vec2(8.0, 13.0);
instance uniform float lop = 1000000.0;
instance uniform float who = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec4 pic(int i, vec2 u) { vec2 c = vec2(float(i % int(cells.x)), float(i / int(cells.x))); return textureLod(sym, (c + clamp(u, 0.02, 0.98)) / cells, 1.0); }
void fragment() {
	if (wp.y > lop) discard;
	float t = TIME + seed + who * 3.7; vec2 u = UV; vec3 k; vec3 bright = mix(hue, vec3(1.0), 0.25) * 1.3;
	if (mode == 3 && u.y > 1.0) { // a name in lights
		vec2 v = vec2(u.x, u.y - 1.0); vec3 m = texture(logo, vec2(v.x, (line + clamp(v.y, 0.02, 0.98)) / lines)).rgb; k = mix(hue * 0.55, hue * 1.25, smoothstep(0.0, 1.0, v.y)) ; float an = atan((v.y - 0.5) * 0.3, v.x - 0.5); k += hue * 0.45 * step(0.0, sin(an * 18.0 + t * 1.2)); k = mix(k, vec3(0.03, 0.02, 0.08), m.g * 0.9);
		vec3 ink = mix(vec3(1.0, 0.98, 0.88), two, smoothstep(0.35, 0.75, v.y)); float on = mod(t, 7.0) < 0.7 ? step(0.4, fract(t * 6.0)) * 0.6 + 0.4 : 1.0; k = mix(k, ink * 1.25 * on, m.r); float g = exp(-pow((v.x - fract(t * 0.3) * 1.8 + 0.4 + v.y * 0.06) * 12.0, 2.0)); k += vec3(1.0) * g * (0.12 + 0.35 * m.r);
	} else if (mode == 3) { // a big modern screen, showing off. line 6 is the driving one
		vec2 q = vec2(u.x - 0.5, 0.5 - u.y);
		if (line == 6.0) { float hz = 0.08; if (q.y > hz) { k = mix(vec3(0.95, 0.35, 0.45), vec3(0.12, 0.06, 0.32), (q.y - hz) * 2.6); float s = length((q - vec2(0.0, hz + 0.09)) * vec2(1.3, 1.0)); k = mix(k, vec3(1.0, 0.85, 0.35), step(s, 0.13) * step(0.25, fract(q.y * 26.0))); k = mix(k, vec3(0.05, 0.03, 0.14), step(q.y - hz, 0.05 * h(vec2(floor(q.x * 16.0), 2.0)))); }
			else { float z = 0.10 / (hz - q.y + 0.004); float x = (q.x + 0.05 * sin(t * 0.7) * z * 0.12) * z * 5.0; float rd = step(abs(x), 0.9); k = mix(vec3(0.05, 0.10, 0.20), vec3(0.10, 0.10, 0.16), rd); k = mix(k, vec3(1.0), step(abs(x), 0.03) * step(0.5, fract(z * 1.2 + t * 4.0))); k = mix(k, fract(z * 1.2 + t * 4.0) < 0.5 ? vec3(0.95, 0.25, 0.3) : vec3(0.95), step(0.9, abs(x)) * step(abs(x), 1.02)); } }
		else { float bar = floor(u.x * 14.0); float hgt = 0.12 + 0.45 * abs(sin(t * 3.1 + bar * 1.7) * sin(t * 1.9 + bar * 0.6)); float a2 = atan(q.y - 0.08, q.x); float r = length(q - vec2(0.0, 0.08)); k = hue * (0.25 + 0.35 * step(0.0, sin(a2 * 10.0 + t * 0.8 + r * 6.0))); k = mix(k, mix(hue * 1.4, two, u.x), step(1.0 - u.y, hgt) * step(0.18, fract(u.x * 14.0)) * step(0.25, fract(u.y * 18.0)));
			for (int i = 0; i < 4; i++) { float lane = float(i) * 0.2 + 0.2; float y = fract(t * 0.45 + float(i) * 0.37); vec2 d = vec2(u.x - lane, u.y - y); float ar = step(abs(d.x) + abs(d.y), 0.055); vec3 c = i == 0 ? vec3(1.0, 0.35, 0.6) : (i == 1 ? vec3(0.35, 0.8, 1.0) : (i == 2 ? vec3(1.0, 0.8, 0.25) : vec3(0.4, 0.9, 0.55))); k = mix(k, vec3(1.0), step(abs(d.x) + abs(d.y), 0.070)); k = mix(k, c, ar); }
			k = mix(k, vec3(1.0), step(abs(u.y - 0.86), 0.006)); }
	} else if (u.y > 2.0) k = hue * 0.22;
	else if (mode == 2) {
		if (u.y > 1.0) { vec3 m = texture(bg, vec2(u.x, (line + clamp(u.y - 1.0, 0.02, 0.98)) / lines)).rgb; k = hue * (0.55 + 0.6 * (u.y - 1.0)); k = mix(k, vec3(0.02, 0.02, 0.06), m.g * 0.9); k = mix(k, mix(vec3(1.0, 0.97, 0.85), two, u.y - 1.0) * (1.1 + 0.15 * sin(t * 3.0)), m.r); }
		else { vec2 q = u * 2.0 - 1.0; q *= 1.0 + 0.05 * dot(q.yx, q.yx); vec2 v = q * 0.5 + 0.5; float in_ = step(abs(q.x), 1.0) * step(abs(q.y), 1.0); float p = mod(t, 14.0); vec3 a = texture(logo, v).rgb; vec3 b = texture(tube_b, v).rgb; k = (p < 8.0 ? a : b) * in_; if (p < 0.25 || abs(p - 8.0) < 0.12) k = vec3(h(floor(v * 40.0) + floor(t * 20.0))) * hue; if (v.y > 0.76 && v.y < 0.83 && p < 8.0 && fract(t * 1.1) > 0.6) k = vec3(0.02, 0.024, 0.047); k = k * (0.86 + 0.14 * sin(v.y * 800.0)) * 1.25 + 0.02; k += hue * 0.12 * (1.0 - length(q) * 0.6); }
	} else {
		vec2 l; float el = 0.0;
		if (u.y > 1.0) { // the sign
			vec2 v = vec2(u.x, u.y - 1.0); l = vec2((v.x - 0.5) / 0.94 + 0.5, (v.y - 0.5) / 0.66 + 0.5); k = mix(hue * 0.35, hue * 0.85, 0.5 + 0.5 * sin(v.x * 9.0 - t * 4.0)); el = 1.0;
			float e = min(min(v.x, 1.0 - v.x) * 3.0, min(v.y, 1.0 - v.y)); if (e < 0.09) k = fract((v.x + v.y * 0.3) * 9.0 - t * 1.4) < 0.5 ? vec3(1.0, 0.93, 0.65) * 1.25 : hue * 0.5;
		} else {
			vec3 b = texture(bg, vec2(0.18 + u.x * 0.64, u.y)).rgb; float an = atan(u.y - 0.42, u.x - 0.5); k = b * 0.85 + bright * 0.16 * smoothstep(-0.1, 0.1, sin(an * 12.0 + t));
			l = vec2((u.x - 0.5) / 0.94 + 0.5, (u.y - 0.135) / 0.155 + 0.5); float win = 0.0;
			if (mode == 0 && u.y > 0.26 && u.y < 0.86 && u.x > 0.06 && u.x < 0.94) { // three reels: spin, stop one after another, now and then a winner
				vec2 r = (u - vec2(0.06, 0.26)) / vec2(0.88, 0.60); float c = floor(r.x * 3.0); float cyc = floor(t / 6.5); float p = t - cyc * 6.5; float stop_ = 1.4 + c * 0.45; float s = min(p, stop_); float go = step(p, stop_); float off = s * 9.0 - max(0.0, 1.0 - (p - stop_) * 7.0) * step(stop_, p) * 0.12; float base = ceil(stop_ * 9.0); off = mix(base, off + base - stop_ * 9.0, go);
				float y = r.y * 3.0 - off; float row = floor(y); vec2 cu = vec2(fract(r.x * 3.0), fract(y)); int id = cast[int(h(vec2(c + 1.0, row + cyc * 31.0 + seed)) * 4.99)]; bool lucky = h(vec2(cyc, seed)) > 0.45; float mid = step(1.0, r.y * 3.0) * step(r.y * 3.0, 2.0); if (lucky && go < 0.5 && mid > 0.5) id = cast[int(h(vec2(cyc, 5.0 + seed)) * 2.99)];
				k = mix(vec3(0.98, 0.96, 0.90), vec3(0.78, 0.76, 0.74), pow(abs(r.y * 2.0 - 1.0), 3.0)); if (go > 0.5) { vec4 a = pic(id, vec2(cu.x, cu.y)) * 0.5 + pic(id, vec2(cu.x, fract(cu.y + 0.2))) * 0.3 + pic(id, vec2(cu.x, fract(cu.y - 0.2))) * 0.2; k = mix(k, a.rgb / max(a.a, 0.01), a.a * 0.8); } else { vec4 a = pic(id, cu); k = mix(k, a.rgb, a.a); }
				if (lucky && mid > 0.5 && p > 2.7) k = mix(k, k * 1.2 + vec3(0.30, 0.24, 0.0), step(0.5, fract(t * 3.0)));
				float ed = min(fract(r.x * 3.0), 1.0 - fract(r.x * 3.0)); k = mix(hue * 0.25, k, smoothstep(0.02, 0.05, ed));
			} else if (mode == 1 && u.y > 0.30 && u.y < 0.84) { int i = int(floor(mod(t * 0.6, 5.0))); vec2 q = (u - vec2(0.5, 0.56)) / vec2(0.62, 0.48) + 0.5; float b2 = 1.0 + 0.06 * sin(t * 5.0); q = (q - 0.5) / b2 + 0.5; if (all(greaterThan(q, vec2(0.0))) && all(lessThan(q, vec2(1.0)))) { vec4 a = pic(cast[i], q); k = mix(k, a.rgb, a.a); } }
			if (u.y > 0.88) { float x = floor(u.x * 5.0); float f = abs(fract(u.x * 5.0) - 0.5); vec3 bc = x < 1.0 ? vec3(0.25, 0.55, 0.95) : (x < 4.0 ? vec3(1.0, 0.76, 0.15) : vec3(0.95, 0.22, 0.25)); float lit = step(0.5, h(vec2(x, floor(t * 2.5)))); k = mix(hue * 0.18, bc * (0.45 + 0.75 * lit), smoothstep(0.42, 0.38, f) * smoothstep(0.895, 0.91, u.y) * smoothstep(0.985, 0.97, u.y)); }
			vec2 bd = min(u, 1.0 - u) * vec2(0.67, 0.88); if (min(bd.x, bd.y) < 0.022) { float s = (bd.x < bd.y ? u.y * 0.88 : u.x * 0.67) * 22.0; float o = step(0.5, fract((floor(s) - floor(t * 6.0)) * 0.25)); k = mix(hue * 0.5, vec3(1.0, 0.93, 0.62) * (0.5 + 0.8 * o), smoothstep(0.42, 0.30, abs(fract(s) - 0.5))); }
			el = 1.0;
		}
		if (el > 0.0 && all(greaterThan(l, vec2(0.0))) && all(lessThan(l, vec2(1.0)))) { vec4 a = texture(logo, l); float g = exp(-pow((l.x - fract(t * 0.35) * 1.6 + 0.3) * 9.0, 2.0)); k = mix(k, a.rgb * 1.12 + g * 0.35, a.a); }
	}
	ALBEDO = k;
}
