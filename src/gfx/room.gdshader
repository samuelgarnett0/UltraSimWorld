shader_type spatial;
render_mode cull_back;
// Rooms from inside. UV = metres along and up (floors: across and deep), UV2 = how long and how high this piece is.
// COLOR main colour, CUSTOM0 second colour, CUSTOM1.x*255 = pattern, .y > 0 dark woodwork
// walls 0 paint 1 stripes 2 leaves 3 half panelled 4 half tiled 5 damp 6 mouldings 7 seventies 8 all tiled 9 painted brick 10 slats 11 bare plaster edge (caps)
// floors 20 boards 21 carpet 22 checked tiles 23 lino 24 herringbone 25 marble 26 concrete 27 patterned carpet 28 amusement arcade carpet
uniform sampler2DArray surf : filter_linear_mipmap, repeat_enable;
instance uniform float lop = 1000000.0;
varying flat float pat;
varying flat float dk;
varying vec3 two;
varying vec3 wp;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 lin(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
float ln(float d, float w, float a) { return 1.0 - smoothstep(w, w + a, abs(d)); }
void vertex() { pat = floor(CUSTOM1.x * 255.0 + 0.5); dk = CUSTOM1.y; two = lin(CUSTOM0.rgb); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (wp.y > lop) discard;
	vec2 p = UV; vec3 c = lin(COLOR.rgb); vec2 S = UV2; float a = max(fwidth(p.x), fwidth(p.y)) * 0.8 + 0.0006; ROUGHNESS = 1.0; SPECULAR = 0.0; float near = 1.0 - smoothstep(0.012, 0.05, a);
	float br = texture(surf, vec3(p / 3.1, 1.0)).r - 0.5; float big = texture(surf, vec3(p / 9.0 + 0.37, 1.0)).r - 0.5; float ink = 0.0;
	if (pat < 19.5) {
		vec3 wood = dk > 0.5 ? vec3(0.115, 0.072, 0.050) : vec3(0.80, 0.79, 0.75);
		if (pat == 1.0) { float f = fract(p.x / 0.36); c = mix(c, two, step(0.5, f)); c = mix(c, two * 0.8, ln(f * 0.36 - 0.09, 0.004, a) * 0.6); }
		else if (pat == 2.0) { vec2 g = vec2(0.34, 0.40); float row = floor(p.y / g.y); vec2 q = vec2(fract(p.x / g.x + 0.5 * mod(row, 2.0)) - 0.5, fract(p.y / g.y) - 0.5) * g; float s = sign(q.x); q.x = abs(q.x); float st = ln(q.x - 0.004 * sin(q.y * 30.0), 0.003, a) * step(abs(q.y), 0.13); float lf = 0.0;
			for (int i = 0; i < 3; i++) { vec2 e = q - vec2(0.045, -0.07 + float(i) * 0.065 + (s > 0.0 ? 0.02 : 0.0)); e = vec2(e.x * 0.8 - e.y * 0.6, e.x * 0.6 + e.y * 0.8); lf = max(lf, 1.0 - smoothstep(0.9, 0.9 + a * 40.0, length(e / vec2(0.042, 0.017)))); }
			float bd = 1.0 - smoothstep(0.020, 0.020 + a, length(q - vec2(0.0, 0.145))); c = mix(c, two, clamp(st + lf, 0.0, 1.0) * 0.85); c = mix(c, two * 1.25 + 0.06, bd * 0.9); }
		else if (pat == 3.0) { float hh = 1.02; if (p.y < hh) { c = wood * (dk > 0.5 ? 2.0 : 0.96); vec2 q = vec2(abs(fract(p.x / 0.62) - 0.5) * 0.62, abs(p.y - 0.56)); vec2 e = vec2(0.235, 0.33) - q; float m = min(e.x, e.y); c *= 1.0 - 0.13 * step(0.0, m) ; ink = max(ink, ln(m, 0.004, a) * 0.55); c *= 1.0 + 0.16 * ln(m - 0.014, 0.008, a); } ink = max(ink, ln(p.y - hh, 0.004, a)); float rl = step(hh, p.y) * step(p.y, hh + 0.055); c = mix(c, wood * 1.06, rl); ink = max(ink, ln(p.y - hh - 0.055, 0.004, a)); }
		else if (pat == 4.0 || pat == 8.0) { float hh = pat == 8.0 ? 99.0 : 1.30; vec2 t = vec2(0.20, 0.10); float r = floor(p.y / t.y); vec2 id = vec2(floor(p.x / t.x + 0.5 * mod(r, 2.0)), r); vec2 f = vec2(fract(p.x / t.x + 0.5 * mod(r, 2.0)) * t.x, fract(p.y / t.y) * t.y); float e = min(min(f.x, t.x - f.x), min(f.y, t.y - f.y)); vec3 tl = two * (0.95 + 0.09 * h21(id)); tl = mix(tl, tl * 0.72, ln(e, 0.003, a) * near); tl += vec3(0.10) * step(0.62, fract((p.x + p.y) * 0.7 + h21(id) * 0.15)) * step(fract((p.x + p.y) * 0.7), 0.80); float in_ = step(p.y, hh); c = mix(c, tl, in_); float cap = step(hh - 0.03, p.y) * step(p.y, hh + 0.03); c = mix(c, two * 0.55, pat == 8.0 ? 0.0 : cap); }
		else if (pat == 5.0) { float d = texture(surf, vec3(p / 2.3 + 0.2, 1.0)).r; float top = smoothstep(1.5, 2.7, p.y) + smoothstep(1.2, 0.0, min(p.x, S.x - p.x)) * 0.5; c = mix(c, c * vec3(0.70, 0.68, 0.50), smoothstep(0.62, 0.42, d) * clamp(top, 0.0, 1.0)); float rg = abs(smoothstep(0.40, 0.44, d) - 0.5); c = mix(c, c * vec3(0.55, 0.46, 0.30), (0.5 - rg) * clamp(top, 0.0, 1.0)); float pe = texture(surf, vec3(p / 1.1 + 0.6, 1.0)).r; c = mix(c, two, smoothstep(0.30, 0.285, pe) * smoothstep(1.4, 2.4, p.y)); }
		else if (pat == 6.0) { float n = max(1.0, floor(S.x / 1.25 + 0.5)); float w = S.x / n; vec2 q = vec2(abs(fract(p.x / w) - 0.5) * w, p.y); float e1 = min(w * 0.5 - 0.14 - q.x, min(q.y - 1.12, 2.50 - q.y)); float e2 = min(w * 0.5 - 0.14 - q.x, min(q.y - 0.26, 0.88 - q.y)); float e = max(e1, e2); c *= 1.0 + 0.05 * step(0.0, e); c = mix(c, c * 1.22 + 0.02, ln(e - 0.016, 0.010, a)); ink = max(ink, max(ln(e, 0.003, a), ln(e - 0.034, 0.002, a)) * 0.5); c = mix(c, c * 1.12, ln(p.y - 1.0, 0.03, a)); ink = max(ink, ln(abs(p.y - 1.0) - 0.032, 0.003, a) * 0.6); }
		else if (pat == 7.0) { vec2 g = vec2(0.42, 0.42); float row = floor(p.y / g.y); vec2 q = vec2(fract(p.x / g.x + 0.5 * mod(row, 2.0)) - 0.5, fract(p.y / g.y) - 0.15) * g; float r = length(q); c = mix(c, two, step(r, 0.20)); c = mix(c, lin(COLOR.rgb) * 0.78, step(r, 0.145)); c = mix(c, two * 1.3 + 0.04, step(r, 0.085)); }
		else if (pat == 9.0) { vec2 t = vec2(0.235, 0.078); float r = floor(p.y / t.y); vec2 id = vec2(floor(p.x / t.x + 0.5 * mod(r, 2.0)), r); vec2 f = vec2(fract(p.x / t.x + 0.5 * mod(r, 2.0)) * t.x, fract(p.y / t.y) * t.y); float e = min(min(f.x, t.x - f.x), min(f.y, t.y - f.y)); c *= 0.90 + 0.20 * h21(id); c = mix(c, c * 0.66, ln(e, 0.005, a) * near); }
		else if (pat == 10.0) { float f = fract(p.x / 0.14); c = mix(c, c * 0.42, step(0.80, f)); c *= 0.92 + 0.16 * h21(vec2(floor(p.x / 0.14), 3.0)); }
		c *= 1.0 + br * 0.09 + big * 0.12;
		if (pat != 8.0 && pat != 11.0) { float sk = step(p.y, 0.135); c = mix(c, wood, sk); ink = max(ink, ln(p.y - 0.135, 0.004, a) * 0.8); c = mix(c, wood * 1.1, ln(p.y - 0.118, 0.006, a) * 0.6); }
		if (pat != 11.0) { float e = min(p.x, S.x - p.x); float ao = smoothstep(-0.10, 0.55, e) * smoothstep(-0.06, 0.40, p.y); c *= mix(vec3(0.66, 0.68, 0.76), vec3(1.0), ao); c *= mix(1.0, 1.07, smoothstep(0.4, 2.6, p.y)); }
	} else {
		if (pat == 20.0 || pat == 24.0) { vec2 q = p; float w = 0.115, L = 1.30; vec2 id; vec2 f;
			if (pat == 24.0) { vec2 g = vec2(p.x, p.y) / 0.42; float side = step(0.5, fract(g.x)); q = vec2((side > 0.5 ? g.y - g.x : g.y + g.x) * 0.42, fract(g.x * 2.0) * 0.21); id = vec2(floor(q.x / 0.09), floor(g.x * 2.0)); f = vec2(fract(q.x / 0.09) * 0.09, q.y); float e = min(min(f.x, 0.09 - f.x), min(f.y, 0.21 - f.y)); c *= 0.82 + 0.32 * h21(id); c = mix(c, c * 0.5, ln(e, 0.0022, a) * near); }
			else { float k = floor(q.x / w); float o = h21(vec2(k, 5.0)) * L; id = vec2(k, floor((q.y + o) / L)); f = vec2(fract(q.x / w) * w, fract((q.y + o) / L) * L); float e = min(min(f.x, w - f.x), min(f.y, L - f.y)); c *= 0.82 + 0.32 * h21(id); float gr = texture(surf, vec3(q.x * 5.0 + h21(id) * 7.0, q.y * 0.55, 1.0)).r - 0.5; c *= 1.0 + gr * 0.42 * near; c = mix(c, c * 0.48, ln(e, 0.0022, a) * near); } }
		else if (pat == 21.0) { c *= 1.0 + (texture(surf, vec3(p * 2.2, 1.0)).r - 0.5) * 0.26 + big * 0.2; c *= 0.96 + 0.08 * h21(floor(p * 60.0)) * near; }
		else if (pat == 27.0) { p /= 0.72; vec2 q = abs(fract(p / 0.9) - 0.5) * 0.9; float d = q.x + q.y; p *= 0.72; c = mix(c, two, step(abs(d - 0.36), 0.03) + step(d, 0.09)); c = mix(c, two * 0.7, step(length(q - vec2(0.45)), 0.10)); c *= 1.0 + (texture(surf, vec3(p * 2.2, 1.0)).r - 0.5) * 0.22; }
		else if (pat == 28.0) { // comets, hoops and squiggles on midnight blue. Every arcade in Britain has bought this carpet
			for (int j = 0; j < 2; j++) { float g = j == 0 ? 0.86 : 0.52; vec2 o = p / g + float(j) * vec2(0.37, 0.61); vec2 i = floor(o); vec2 q = fract(o) - 0.5; float r1 = h21(i + float(j) * 17.0); float r2 = h21(i * 1.7 + 3.1); float an = r1 * 6.283; q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * q; float aa = a / g; float m = 0.0;
				if (r2 < 0.30) m = 1.0 - smoothstep(0.030, 0.030 + aa, abs(length(q) - 0.21));
				else if (r2 < 0.56) { float y = q.y - 0.07 * sin(q.x * 22.0); m = (1.0 - smoothstep(0.028, 0.028 + aa, abs(y))) * step(abs(q.x), 0.34); }
				else if (r2 < 0.80) { float tl = clamp((q.x + 0.34) / 0.56, 0.0, 1.0); m = (1.0 - smoothstep(0.0, aa, abs(q.y) - 0.085 * tl * tl)) * step(-0.34, q.x) * step(q.x, 0.22); m = max(m, 1.0 - smoothstep(0.10, 0.10 + aa, length(q - vec2(0.22, 0.0)))); }
				else if (j == 1) m = 1.0 - smoothstep(0.05, 0.05 + aa, length(fract(q * 3.0) - 0.5) * 0.5) ;
				float r3 = fract(r1 * 7.3 + r2 * 3.1); vec3 k = r3 < 0.34 ? vec3(0.62, 0.10, 0.20) : (r3 < 0.67 ? vec3(0.06, 0.42, 0.50) : (r3 < 0.86 ? vec3(0.70, 0.42, 0.08) : vec3(0.36, 0.14, 0.52))); c = mix(c, k, m * (j == 0 ? 0.50 : 0.32)); }
			c *= 1.0 + (texture(surf, vec3(p * 2.2, 1.0)).r - 0.5) * 0.30 + big * 0.25; }
		else if (pat == 22.0 || pat == 25.0) { float t = pat == 25.0 ? 0.80 : 0.42; vec2 i = floor(p / t); vec2 f = fract(p / t) * t; float e = min(min(f.x, t - f.x), min(f.y, t - f.y)); if (pat == 22.0) c = mix(c, two, mod(i.x + i.y, 2.0)); else { float v = texture(surf, vec3(p / 1.7 + h21(i) * 3.0, 1.0)).r; c = mix(c, two, (1.0 - smoothstep(0.0, 0.035, abs(v - 0.5))) * 0.55); } c *= 0.95 + 0.10 * h21(i); c = mix(c, c * 0.62, ln(e, 0.0035, a) * near); }
		else if (pat == 23.0) { vec2 i = floor(p / 0.30); vec2 q = (fract(p / 0.30) - 0.5); float d = abs(q.x) + abs(q.y); c = mix(c, two, step(0.42, d)); c = mix(c, two * 0.8, step(d, 0.12)); c *= 1.0 + br * 0.14 + big * 0.24; }
		else { c *= 1.0 + br * 0.22 + big * 0.34; float cr = texture(surf, vec3(p / 5.0, 1.0)).r; c = mix(c, c * 0.62, smoothstep(0.29, 0.26, cr) * 0.6); }
		float e = min(min(p.x, S.x - p.x), min(p.y, S.y - p.y)); c *= mix(vec3(0.56, 0.58, 0.68), vec3(1.0), smoothstep(-0.12, 0.55, e));
		if (pat > 21.5 && pat != 26.0 && pat < 26.5) { vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; c += vec3(0.05, 0.06, 0.065) * smoothstep(0.45, 0.60, texture(surf, vec3(wp.xz / 5.0 + rv.xz * 0.6, 1.0)).r); }
	}
	c = mix(c, c * 0.30, ink * near); ALBEDO = c;
}
void light() { float n = dot(NORMAL, LIGHT); float l = pat > 19.5 ? smoothstep(0.0, 0.1, n) * ATTENUATION : 0.42 + 0.58 * smoothstep(-0.05, 0.35, n) * ATTENUATION; DIFFUSE_LIGHT += LIGHT_COLOR / PI * l; }
