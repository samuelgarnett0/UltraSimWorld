shader_type spatial;
// Feathered hair: deep navy masses, a few pen strokes, pointed cool highlights.
render_mode cull_disabled, specular_disabled;
stencil_mode write, compare_always, 2;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base : source_color = vec4(0.205, 0.230, 0.315, 1.0);
uniform vec4 sheen : source_color = vec4(0.42, 0.53, 0.70, 1.0);
uniform vec4 skin : source_color = vec4(0.905, 0.735, 0.615, 1.0); // what shows through clippered hair
uniform sampler2D shine : filter_linear_mipmap_anisotropic, repeat_enable; // tools/art/hero/shine.py
uniform sampler2D paint : filter_linear_mipmap_anisotropic, repeat_enable; // tools/art/hero/guide_paint.py
uniform bool painted = false; // his own cut, drawn from the hair guide
uniform vec3 sh3 = vec3(0.0);
uniform vec4 flash : source_color = vec4(0.0);
varying vec4 vc; // depth under the hair above, strand, along, outline
varying flat float sid;
varying float far;
uniform bool hooded = false; uniform mat4 hood_inv; uniform mat4 hood_mat; uniform vec4 hood_t[17]; // under a hood: only what hangs in the opening round the face is seen
varying vec3 hp;
vec3 tuck(vec3 p) { // squeezed in under the cloth, more the further out it was
	float u = p.y - 1.640; if (u < -0.10) return p;
	float front = smoothstep(0.035, -0.002, p.z - (-0.106 + (0.108 - u) * 0.50)); // out past the edge
	u = u > 0.075 ? 0.075 + (1.0 - exp(-(u - 0.075) / 0.036)) * mix(0.056, 0.024, front) : u; p.y = 1.640 + u;
	float i = clamp((u + 0.14) / 0.02, 0.0, 15.99); vec4 t = mix(hood_t[int(i)], hood_t[int(i) + 1], fract(i));
	float side = mix(t.x * 0.93, t.w * 0.93, front); float zz = p.z - 0.035; if (zz < 0.0) { float fo = (0.141 - (0.108 - u) * 0.50) / sqrt(max(1.0 - t.w * t.w / max(t.x * t.x, 1e-5), 0.05)); side *= mix(sqrt(max(1.0 - zz * zz / (fo * fo), 0.12)), 1.0, front); }
	vec2 q = vec2(p.x / side, zz > 0.0 ? zz / (t.y * 0.92) : 0.0); float l = length(q);
	if (l > 0.72) { float k = (0.72 + 0.28 * (1.0 - exp(-(l - 0.72) / 0.28))) / l; p.x *= k; if (zz > 0.0) p.z = 0.035 + zz * k; }
	return p;
}
void vertex() { hp = hooded ? (hood_inv * vec4(VERTEX, 1.0)).xyz : vec3(0.0); vc = CUSTOM0; if (hooded) { hp = tuck(hp); VERTEX = (hood_mat * vec4(hp, 1.0)).xyz; } if (UV.y > 6.0 && !painted) VERTEX += normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX) * 0.0045;  sid = floor(CUSTOM0.g * 997.0 + 0.5) / 997.0; far = smoothstep(1.2, 5.0, -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z); }
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
// short pointed streaks lying in a ring round the head, several to a lock, each its own length
float streaks(float x, float el, float id, float at_, float len) {
	float s = 0.0;
	for (int i = 0; i < 2; i++) { float q = x * (1.6 + float(i) * 0.9) + id * (5.0 + float(i) * 7.0); float n = floor(q); float r = h1(n * 1.31 + id * 17.0 + float(i) * 3.7); float l = 1.0 - abs(fract(q) * 2.0 - 1.0); float a = len * (0.25 + r) * l; float d = abs(el - at_ - (r - 0.5) * 9.0 - x * 2.0) - a; float e = fwidth(el) * 0.9 + 0.15; s = max(s, smoothstep(e, -e, d) * step(0.52, h1(n * 2.7 + id * 29.0 + float(i))) * smoothstep(0.30, 0.42, l)); }
	return s;
}
void fragment() {
	if (hooded && hp.z > -0.050 && hp.y < 1.540) discard; // long hair is down the back of the coat
	if (painted && vc.a > 0.01) { // one smooth mass; the arcs, the zigzag of shade and the torn highlights are a drawing laid round it
		if (!FRONT_FACING) NORMAL = -NORMAL;
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, K = key_dir(vw); vec2 pu = vec2(UV.x * 0.25 + 0.5, (80.0 - UV.y * 90.0) / 128.0); pu.y = clamp(pu.y, 0.002, 0.996); vec3 p = texture(paint, pu).rgb; vec3 e = clamp(fwidth(p) * 0.75, vec3(0.03), vec3(0.30));
		vec3 lit = base.rgb * vec3(1.00, 1.08, 1.06), shd = base.rgb * vec3(0.60, 0.66, 0.73), line = base.rgb * vec3(0.24, 0.27, 0.40);
		float k = dot(wn, K) * 0.5 + 0.5, t = vc.b, ac = (vc.a - 0.55) / 0.45, pw = fwidth(ac); float s = smoothstep(0.5 - e.z, 0.5 + e.z, p.b); s = max(s, smoothstep(0.32, 0.27, k) * 0.6); s = max(s, smoothstep(0.90, 0.55, vc.r)); if (!FRONT_FACING) s = 1.0; vec3 c = mix(lit, shd, s) * mix(0.93, 1.05, smoothstep(0.35, 0.85, k));
		float mm = 2.0 * -VERTEX.z / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1])), lw = pw * clamp(0.00085 / mm, 0.9, 6.0); float edge = smoothstep(0.80 - pw, 0.80 + pw, abs(ac)) * smoothstep(0.42, 0.62, t); c = mix(c, shd, edge * 0.55 * (1.0 - s) * (1.0 - smoothstep(0.10, 0.35, pw))); // the turned-under side of a loose point
		float g = smoothstep(0.5 - e.y, 0.5 + e.y, p.g + 0.10) * step(t, 0.45); g = max(g, (1.0 - smoothstep(lw, lw + pw, 1.0 - abs(ac))) * smoothstep(0.17, 0.36, t) * (1.0 - smoothstep(0.94, 1.0, t)) * step(1e-5, pw)); g *= 1.0 - smoothstep(0.12, 0.45, pw) * 0.8; c = mix(c, line, g);
		float hs = smoothstep(0.5 - e.x, 0.5 + e.x, p.r) * (1.0 - s) * (1.0 - g); c = mix(c, sheen.rgb * vec3(0.95, 0.965, 0.86), hs * 0.86);
		if (vc.r < 0.30) c = mix(skin.rgb, base.rgb, 0.62); // stubble at the back of the neck
		ALBEDO = c; ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0; EMISSION = mix(rim(c, wn, K, nv, 1.0) * 0.38 * mix(1.0, 0.35, night), flash.rgb, flash.a);
	} else {
	bool mould = UV.y > 2.0 && UV.y < 6.0, pen = UV.y > 6.0; // big smooth pieces shaded as one, and the few lines drawn on them (tools/art/hero/mould.py)
	if (fwidth(UV.x) > 1.1 && vc.a > 0.01 && !mould) discard; // a strand thinner than a pixel only sparkles
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec3 c = base.rgb * mix(0.95 + 0.10 * sid, 1.0, far); ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float x = UV.x, t = vc.b, el = (UV.y - (mould ? 4.0 : 0.0)) * 90.0;
	float depth = smoothstep(0.34, 0.80, vc.r); // how far under the locks above
	float k = dot(wn, K) * 0.5 + 0.5; c *= mix(vec3(0.46, 0.46, 0.60), vec3(1.0), depth) * mix(vec3(0.66, 0.66, 0.80), vec3(1.14, 1.13, 1.10), smoothstep(0.30, 0.85, k));
	float edge = fwidth(x) * 0.8 + 0.015, fine = 1.0 - smoothstep(0.10, 0.45, fwidth(x)); float ax = abs(x);
	if (!mould) c *= 1.0 - 0.34 * smoothstep(0.80 - edge, 0.80 + edge, ax) * fine; // each lock darkens to its edges
	float x0 = (h1(sid * 7.0) - 0.5) * 0.8, x1 = x0 + (sid < 0.5 ? 0.55 : -0.55); float w = 0.022 + fwidth(x) * 0.6; float ln = max((1.0 - smoothstep(w, w * 2.0, abs(x - x0 * (1.0 - t * 0.5)))) * smoothstep(0.40, 0.52, t + h1(sid * 5.0) * 0.2) * step(0.45, h1(sid * 37.0)), (1.0 - smoothstep(w, w * 2.0, abs(x - x1))) * smoothstep(0.55, 0.65, t) * step(0.5, h1(sid * 13.0))); if (!mould && !pen) c *= 1.0 - 0.55 * ln * fine * step(t, 0.97) * step(0.01, vc.a);
	float turn = dot(normalize(wn.xz + 1e-4), normalize(vw.xz + 1e-4)); float st = streaks(x, el, sid, 38.0 + (h1(sid * 3.0) - 0.5) * 12.0, 11.0) * step(0.34, h1(sid * 61.0)) * smoothstep(0.10, 0.65, turn) * smoothstep(0.62, 0.80, vc.r) * step(0.01, vc.a);
	if (mould) { // drawn as on the design sheet: thin lines where locks part, splinters of light in a ring
		float ac = (vc.a - 0.55) / 0.45, pw = fwidth(ac); float near_ = 1.0 - smoothstep(0.05, 0.22, pw);
		float el_ = (1.0 - smoothstep(pw * 0.8, pw * 2.0, 1.0 - abs(ac))) * smoothstep(0.26, 0.50, t + h1(sid * 5.0) * 0.18) * (1.0 - smoothstep(0.90, 0.99, t));
		float a0 = (h1(sid * 7.0) - 0.5) * 1.1, a1 = a0 + (sid < 0.5 ? 0.62 : -0.62), s0 = h1(sid * 23.0) * 0.25; float th = pw * 1.1;
		float st0 = (1.0 - smoothstep(th * 0.4, th * 1.3, abs(ac - a0 * (1.0 - 0.6 * t) - 0.30 * sin(t * 3.0 + sid * 6.0)))) * smoothstep(0.42 + s0, 0.62 + s0, t) * step(t, 0.96) * step(0.45, h1(sid * 17.0)), st1 = (1.0 - smoothstep(th * 0.3, th * 1.1, abs(ac - a1 * (1.0 - 0.4 * t) - 0.25 * sin(t * 4.0 + sid * 9.0)))) * smoothstep(0.30 + s0, 0.45 + s0, t) * (1.0 - smoothstep(0.62 + s0, 0.80 + s0, t)) * step(0.55, h1(sid * 41.0));
		c *= mix(1.10, 0.86, smoothstep(48.0, -28.0, el)); vec3 sd = normalize(dFdx(ac) * vec3(1.0, 0.0, 0.0) + dFdy(ac) * vec3(0.0, -1.0, 0.0) + 1e-6); float lit = sd.x * 0.8 + sd.y * 0.3; // which way across the lock runs on screen: its right-hand side falls into shade, in two flat steps
		float sh = ac * lit; float aw = pw + 0.02; c *= 1.0 - (0.20 * smoothstep(0.18 - aw, 0.18 + aw, sh) + 0.16 * smoothstep(0.62 - aw, 0.62 + aw, sh)) * smoothstep(0.22, 0.60, t) * step(1e-5, pw); c *= 1.0 + 0.10 * smoothstep(-0.35 + aw, -0.35 - aw, sh) * smoothstep(0.30, 0.60, t) * step(1e-5, pw); float front = smoothstep(2.2, 1.6, abs(x)); float g = max(el_ * mix(0.50, 0.75, front), max(st0, st1) * mix(0.28, 0.60, front)) * near_ * step(1e-5, pw); c = mix(c, base.rgb * 0.36, g);
		float sv = texture(shine, vec2(x / 6.0 + 0.5, (64.0 - el) / 56.0)).r * step(8.5, el) * step(el, 63.5) * smoothstep(0.72, 0.86, vc.r) * smoothstep(0.05, 0.50, turn); c = mix(c, sheen.rgb, (smoothstep(0.18, 0.42, sv) * 0.42 + smoothstep(0.55, 0.85, sv) * 0.36) * (1.0 - g));
	} else if (pen) c = base.rgb * mix(0.34, 0.72, far);
	else c = mix(c, sheen.rgb * (0.72 + 0.28 * k), st * mix(0.80, 0.45, far));
	if (UV.x > 2.5 && !mould) c = mix(skin.rgb * mix(0.62, 1.0, smoothstep(0.42, 0.50, k)), base.rgb * mix(0.62, 1.05, smoothstep(0.42, 0.50, k)), mix(0.42, 0.80, smoothstep(0.02, 0.34, vc.b))); // clippers: a fade from the hairline up
	ALBEDO = c; vec3 e = rim(c, wn, K, nv, depth) * (mould ? 0.16 : 0.9);
	EMISSION = mix(e * mix(1.0, 0.35, night), flash.rgb, flash.a);
	}
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - sh3.z : ATTENUATION; float nl = dot(NORMAL, LIGHT); float l = smoothstep(-0.25, 0.75, nl) * mix(0.55, 1.0, smoothstep(0.34, 0.80, vc.r)); if (painted && LIGHT_IS_DIRECTIONAL) l = 0.55 + 0.35 * smoothstep(-0.1, 0.6, nl);
	DIFFUSE_LIGHT += vec3(l) * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
