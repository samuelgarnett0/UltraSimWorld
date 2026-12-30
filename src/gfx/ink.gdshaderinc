#ifdef SKIN
global uniform float night;
global uniform vec4 skin_pen; // colour, and how much bolder than the usual line
#endif
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 ink : source_color = vec4(0.045, 0.045, 0.06, 1.0);
uniform float strength = 0.86;
uniform float reach = 95.0;
uniform float weight = 1.0;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
float iz(vec2 uv, float k0, float k1) { return texture(dep, uv).r * k0 + k1; } // 1/distance: straight across any flat face
void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	// reversed depth d = near/(far-near) * (far/z - 1)  ->  1/z = d*(far-near)/(near*far) + 1/far
	vec4 a = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 1.0, 1.0); vec4 b = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float zn = -a.z / a.w; float inf = abs(b.w) < 1e-9 ? 0.0 : -b.w / b.z; float k0 = 1.0 / zn - inf; float k1 = inf;
	float c = iz(SCREEN_UV, k0, k1); float z = 1.0 / max(c, 1e-5);
	float w = weight * max(1.0, VIEWPORT_SIZE.y / 1080.0) * mix(1.25, 0.75, smoothstep(2.0, 22.0, z)); w = max(w, weight * min(0.00065 * VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]) * 0.5 / z, 4.0));
#ifdef SKIN
	w *= 1.0 + 0.30 * skin_pen.a;
#endif
	vec2 o = px * w; // never finer than a drawn line would be, close to
	float l = iz(SCREEN_UV - vec2(o.x, 0.0), k0, k1), r = iz(SCREEN_UV + vec2(o.x, 0.0), k0, k1), u = iz(SCREEN_UV - vec2(0.0, o.y), k0, k1), d = iz(SCREEN_UV + vec2(0.0, o.y), k0, k1);
	float pw = 2.0 * w / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1])); // width of the sample step at one metre
	float ex = abs(l + r - 2.0 * c) / (c * pw), ey = abs(u + d - 2.0 * c) / (c * pw);
	// a rounded thing turning away from us shows every little facet as a scratch: count a fold by its angle, not by how steep the picture of it is
	float sx = min(abs(c - l), abs(r - c)) / (c * pw), sy = min(abs(c - u), abs(d - c)) / (c * pw), kg = mix(0.9, 0.12, smoothstep(0.0019, 0.0078, pw * z)); // by how much of the thing one step of the pen covers, so a long lens draws like a close one
	 ex /= 1.0 + kg * sx * sx; ey /= 1.0 + kg * sy * sy;
	float zz = 1.0 / max(max(max(l, r), max(u, d)), c); // nearest surface here decides how far away the line is
	float e = max(ex, ey);
	float s = smoothstep(0.55, 1.35, e);
	float jump = smoothstep(0.004, 0.02, max(abs(1.0 / max(l, 1e-5) - z), max(abs(1.0 / max(r, 1e-5) - z), max(abs(1.0 / max(u, 1e-5) - z), abs(1.0 / max(d, 1e-5) - z)))) / zz);
#ifdef HAIR
	float off_ = max(max(abs(1.0 / max(l, 1e-5) - z), abs(1.0 / max(r, 1e-5) - z)), max(abs(1.0 / max(u, 1e-5) - z), abs(1.0 / max(d, 1e-5) - z))); s *= smoothstep(0.004, 0.009, off_); // hair draws its own lines; here only where one lock hangs clear of what is behind it
#endif
#ifdef SKIN
	float off_ = max(max(abs(1.0 / max(l, 1e-5) - z), abs(1.0 / max(r, 1e-5) - z)), max(abs(1.0 / max(u, 1e-5) - z), abs(1.0 / max(d, 1e-5) - z))); // a line only where one part stands clear of another, never down the ridge of the nose
	float small = smoothstep(0.0030, 0.0075, pw * z); // once the pen is nearly as wide as a finger, draw the hand and not each finger
	float bend = max(abs(1.0 / max(l, 1e-5) + 1.0 / max(r, 1e-5) - 2.0 * z), abs(1.0 / max(u, 1e-5) + 1.0 / max(d, 1e-5) - 2.0 * z)); // a real step, not a round side turning away
	s = mix(s, smoothstep(0.36, 0.95, e) * smoothstep(0.0034, 0.0065, min(off_, bend)) * mix(1.0, smoothstep(0.022, 0.055, off_), small), skin_pen.a); jump = mix(jump, 1.0, skin_pen.a);
#endif
	float fade = 1.0 - smoothstep(reach * 0.12, reach, zz);
	ALBEDO = ink.rgb; ALPHA = s * mix(0.62, 1.0, jump) * strength * fade * mix(1.0, 0.55, smoothstep(6.0, 40.0, zz));
#ifdef SKIN
	ALBEDO = mix(ALBEDO, skin_pen.rgb * mix(1.0, 0.12, night), skin_pen.a); ALPHA *= mix(1.0, (1.0 - 0.42 * small) / strength, skin_pen.a);
#endif
}
