shader_type spatial;
// Water as it would be painted: a soft body of colour, the sky laid over it towards the horizon, broken lines of light close to, and glints under the sun.
render_mode specular_disabled;
global uniform float night;
global uniform float wet;
global uniform vec3 sunward;
varying vec3 w;
uniform vec3 tint : source_color = vec3(0.6, 0.8, 0.9);
uniform float tint_amt = 0.0;
uniform float coast[128]; // where the front is, every seven metres down the bay
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = w.xz; float t = TIME; float dist = length(CAMERA_POSITION_WORLD - w); float px = max(fwidth(q.x), fwidth(q.y));
	float shore = q.x - 52.0; { float k = clamp((q.y + 640.0) / 7.0, 0.0, 126.0); int i = int(k); shore -= mix(coast[i], coast[i + 1], k - float(i)); }
	float slow = ns(q * vec2(0.035, 0.022) + vec2(-t * 0.03, t * 0.01)); float swell = ns(q * vec2(0.11, 0.06) + vec2(-t * 0.14, t * 0.03) + slow * 2.0);
	float bay = smoothstep(-620.0, -780.0, q.y); // round the headland the coast runs the other way, and the swell with it
	if (bay > 0.0) { float s2 = ns(q * vec2(0.017, 0.042) + vec2(t * 0.01, t * 0.03) + 31.0); slow = mix(slow, s2, bay); swell = mix(swell, ns(q * vec2(0.05, 0.12) + vec2(t * 0.03, t * 0.14) + s2 * 2.0), bay); }
	vec3 deep = mix(vec3(0.035, 0.215, 0.320), vec3(0.008, 0.016, 0.055), night);
	vec3 lite = mix(vec3(0.075, 0.450, 0.520), vec3(0.018, 0.045, 0.13), night);
	vec3 c = mix(deep, lite, smoothstep(0.25, 0.80, slow * 0.55 + swell * 0.45));
	vec2 wq = q + (vec2(ns(q * 0.55 + t * 0.22), ns(q * 0.55 - t * 0.19 + 9.0)) - 0.5) * 2.2; // everything drawn on the surface wanders with it
	float a1 = ns(wq * vec2(0.42, 0.62) + t * vec2(0.10, 0.05)), a2 = ns(wq * vec2(1.15, 1.7) - t * vec2(0.16, 0.10));
	float n1 = 1.0 - smoothstep(0.30, 1.10, px * 0.9), n2 = 1.0 - smoothstep(0.10, 0.42, px * 0.9);
	c = mix(c, c * 0.80, smoothstep(0.50, 0.54, a1) * 0.55 * n1); // the dark side of each ripple
	vec3 lt = mix(vec3(0.42, 0.74, 0.78), vec3(0.07, 0.13, 0.27), night);
	float l1 = 1.0 - smoothstep(0.018, 0.030 + px * 0.05, abs(a1 - 0.56 - (swell - 0.5) * 0.10)); float l2 = 1.0 - smoothstep(0.030, 0.050 + px * 0.12, abs(a2 - 0.62));
	c = mix(c, lt, l1 * n1 * 0.50 * smoothstep(0.35, 0.65, swell)); c = mix(c, lt, l2 * n2 * 0.34 * smoothstep(0.62, 0.35, slow));
	vec3 vw = normalize(CAMERA_POSITION_WORLD - w); vec3 n = normalize(vec3((a1 - 0.5) * 0.24 * n1 + (a2 - 0.5) * 0.24 * n2 + (swell - 0.5) * 0.10, 1.0, (a2 - 0.5) * 0.20 * n2 + (swell - 0.5) * 0.12));
	float fr = pow(1.0 - clamp(dot(n, vw), 0.0, 1.0), 3.0); vec3 sky = mix(vec3(0.56, 0.72, 0.82), vec3(0.055, 0.075, 0.21), night);
	c = mix(c, sky, clamp(fr * 0.70, 0.0, 0.58));
	if (q.y < 160.0 && shore < 60.0) {
		c = mix(mix(lite * 1.9, sky, fr * 0.5), c, smoothstep(-2.0, 30.0, shore));
		for (int i = 0; i < 3; i++) {
			float f = fract(t * 0.055 + float(i) / 3.0);
			float pos = mix(34.0, -7.0, f) + ns(vec2(q.y * 0.12, float(i) * 9.0 + t * 0.05)) * 5.0;
			float thick = mix(0.4, 2.2, f);
			float lace = smoothstep(0.30, 0.42, ns(q * 1.1 + float(i) * 5.0));
			float b = smoothstep(thick, thick * 0.6, abs(shore - pos)) * mix(1.0, lace, 0.6) * smoothstep(0.0, 0.2, f) * smoothstep(1.0, 0.88, f);
			c = mix(c, vec3(0.93, 0.98, 1.0) * mix(1.0, 0.35, night), b);
		}
	}
	vec3 h = normalize(sunward + vw); float sp = smoothstep(0.90, 0.975, dot(n, h)); float cell = h21(floor(q * vec2(1.6, 2.6)) + floor(t * 1.5 + h21(floor(q * vec2(1.6, 2.6))) * 3.0)); // the sun, broken into glints
	vec2 cf = fract(q * vec2(1.6, 2.6)) - 0.5; float star = max(1.0 - smoothstep(0.02, 0.10, abs(cf.x) * abs(cf.y) * 16.0 + length(cf) * 0.35), 0.0);
	c += mix(vec3(1.0, 0.95, 0.80), vec3(0.45, 0.55, 0.85), night) * sp * (0.10 + 0.95 * step(0.72, cell) * star * n1) * (1.0 - wet * 0.8);
	c = mix(c, tint * (0.55 + 0.35 * smoothstep(0.3, 0.7, swell) + 0.35 * l1 * n1 + 0.25 * fr), tint_amt);
	ALBEDO = vec3(0.0); EMISSION = c * mix(1.0, 0.75, wet);
}
