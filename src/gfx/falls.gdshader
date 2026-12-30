shader_type spatial;
// The lit parts of a coin pusher. part 0 the painted glass at the back, 1 brushed steel, 2 a strip of lights, 3 cabinet side art
render_mode unshaded, cull_disabled;
uniform int part = 0; uniform vec3 a : source_color = vec3(0.48, 0.16, 0.42); uniform vec3 b : source_color = vec3(1.0, 0.78, 0.30); uniform float hot = 0.0; uniform float aspect = 1.2;
varying vec3 wp; varying vec3 wn;
float h1(float p) { return fract(sin(p * 127.1) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 wheel(float t) { return clamp(abs(fract(t + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 k; float t = TIME;
	if (part == 0) { vec2 u = vec2((UV.x - 0.5) * aspect, 1.0 - UV.y); vec2 s = vec2(0.0, 0.56);
		vec2 q = u - s; float an = atan(q.y, q.x); float r = length(q); float ray = smoothstep(-0.05, 0.05, sin(an * 14.0 + t * 0.25)); k = mix(a * 0.35, a * 1.15, smoothstep(1.0, 0.1, r)); k = mix(k, mix(a, b, 0.55), ray * 0.42 * smoothstep(1.1, 0.1, r)); k += b * 0.55 * exp(-r * r * 22.0);
		vec2 sg = floor(u * 26.0); float st = h2(sg); vec2 sf = fract(u * 26.0) - 0.5; k += vec3(1.0, 0.95, 0.8) * step(0.95, st) * smoothstep(0.16, 0.0, abs(sf.x * sf.y) * 14.0 + length(sf) * 0.3) * (0.5 + 0.5 * sin(t * 3.0 + st * 90.0));
		float top = 0.74 + 0.03 * sin(u.x * 9.0); float cl = 0.17 + 0.05 * sin(u.y * 16.0) + 0.03 * sin(u.y * 41.0 + 1.0); float side = step(cl, abs(u.x)) * step(u.y, top + 0.10 * smoothstep(0.17, 0.5, abs(u.x)) + 0.02 * floor(sin(u.x * 30.0) * 2.0)); // cliffs either side
		float cr = sin(u.x * 31.0 + sin(u.y * 13.0) * 1.4) + 0.6 * sin(u.y * 37.0 + u.x * 22.0); vec3 rock = mix(vec3(0.09, 0.08, 0.22), vec3(0.17, 0.13, 0.36), smoothstep(-0.2, 0.0, cr) * 0.7 + smoothstep(0.9, 1.0, cr) * 0.5); rock += b * 0.20 * smoothstep(0.10, 0.0, abs(u.x) - cl); k = mix(k, rock, side);
		if (abs(u.x) < cl && u.y < top) { float c = floor(u.x * 34.0); float sp = 0.5 + h1(c) * 0.5; float y = u.y * 7.0 + t * sp * 2.2 + h1(c + 7.0) * 9.0; vec2 cf = vec2(fract(u.x * 34.0) - 0.5, (fract(y) - 0.5) * 4.6); float disc = smoothstep(0.46, 0.38, length(cf * vec2(1.0, 0.9 + 0.8 * abs(sin(y * 2.0))))); vec3 w = mix(a * 0.6, b * 0.9, 0.35 + 0.4 * fract(u.x * 17.0 + 0.3)); w = mix(w, b * 1.25, disc); w = mix(w, vec3(1.0, 0.98, 0.85), disc * smoothstep(0.2, 0.0, length(cf - vec2(-0.12, 0.14)))); k = mix(k, w, smoothstep(cl, cl - 0.02, abs(u.x))); k += b * 0.35 * smoothstep(0.10, 0.0, top - u.y); }
		float sea = 0.30 + 0.012 * sin(u.x * 24.0 + t * 1.6); if (u.y < sea) { vec3 w = mix(vec3(0.05, 0.16, 0.34), vec3(0.10, 0.42, 0.55), u.y / 0.30); w += vec3(0.6, 0.85, 0.9) * smoothstep(0.012, 0.0, abs(u.y - sea + 0.008)); w += b * 0.5 * step(0.72, fract(u.y * 26.0 + sin(u.x * 30.0 + t) * 0.3)) * smoothstep(0.42, 0.0, abs(u.x)); k = w; }
		float fo = smoothstep(0.09, 0.0, length((u - vec2(0.0, 0.29)) * vec2(0.45, 1.0)) - 0.02 - 0.02 * sin(u.x * 40.0 + t * 6.0)); k = mix(k, vec3(1.0, 0.95, 0.80), fo * 0.75); k *= 1.0 + hot * (0.35 + 0.35 * sin(t * 24.0)); k *= mix(0.55, 1.0, smoothstep(0.0, 0.10, min(UV.x, 1.0 - UV.x)));
	} else if (part == 1) { vec3 V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); vec3 r = reflect(-V, wn); float br = h1(floor(wp.z * 900.0 + wp.y * 700.0)) - 0.5; float sh = smoothstep(0.25, 0.9, r.y) * 0.32 + 0.42 + br * 0.055; sh += 0.22 * smoothstep(0.06, 0.0, abs(fract(wp.x * 0.9 + r.x * 0.9 + 0.2) - 0.5) - 0.05); k = vec3(0.80, 0.86, 0.95) * sh; k = mix(k, a * 0.9, 0.16 + 0.30 * smoothstep(0.35, 0.62, abs(wp.x))); if (abs(wn.y) < 0.5) k *= 0.72; }
	else if (part == 2) { float x = UV.x * aspect; float i = floor(x); float d = length((vec2(fract(x), UV.y) - 0.5) * vec2(1.0, 1.0)); float ch = 0.5 + 0.5 * sin(i * 0.8 - t * (hot > 0.0 ? 18.0 : 5.0)); vec3 c = hot > 0.0 ? wheel(i * 0.07 + t) : mix(a * 1.4 + 0.1, b, ch); k = a * 0.18 + c * (0.25 + 0.95 * ch) * smoothstep(0.48, 0.18, d) + vec3(1.0) * smoothstep(0.20, 0.05, d) * ch * 0.7; }
	else if (part == 4) { float g = UV.y; k = mix(a * 0.16 + vec3(0.02, 0.03, 0.06), a * 0.62 + 0.04, g * g); float s = fract((UV.x * 0.9 - UV.y * 0.5) * 1.6 + 0.15); k += vec3(0.30, 0.36, 0.46) * (smoothstep(0.0, 0.02, s) * smoothstep(0.16, 0.14, s) + 0.6 * smoothstep(0.20, 0.215, s) * smoothstep(0.26, 0.25, s)) * 0.55; k += b * 0.30 * smoothstep(0.75, 1.0, g) * (0.6 + 0.4 * sin(UV.x * 90.0)); }
	else { float s = fract((UV.x * 0.6 + UV.y) * 3.0 - 0.1); k = mix(a, a * 1.45 + 0.03, step(0.5, s)); k = mix(k, b, step(0.46, s) * step(s, 0.54)); k *= mix(0.62, 1.05, UV.y * 0.6 + 0.4); }
	ALBEDO = k;
}
