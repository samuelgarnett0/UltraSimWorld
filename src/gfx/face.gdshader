shader_type spatial;
// Anime face drawn with distance fields, so it stays razor sharp in close-ups and can emote.
render_mode cull_disabled;
global uniform float night;
uniform vec4 skin : source_color = vec4(0.9, 0.7, 0.6, 1.0);
uniform vec4 iris : source_color = vec4(0.2, 0.5, 0.8, 1.0);
uniform vec4 brow_col : source_color = vec4(0.1, 0.06, 0.05, 1.0);
uniform vec4 lip : source_color = vec4(0.6, 0.25, 0.25, 1.0);
uniform vec4 shadow_col : source_color = vec4(0.3, 0.1, 0.4, 1.0);
uniform float eye_w = 0.021;
uniform float eye_h = 0.0135;
uniform float slant = 0.15;
uniform float lash = 1.0;
uniform float brow_t = 0.0032;
uniform float brow_y = 0.0285;
uniform float brow_tilt = 0.0;
uniform float mouth_w = 0.017;
uniform float mouth_curve = 0.0;
uniform float mouth_open = 0.0;
uniform float blink = 0.0;
uniform vec2 look = vec2(0.0);
uniform float lipstick = 0.0;
uniform float eyeshadow = 0.0;
uniform float freckles = 0.0;
uniform float scar = 0.0;
uniform float bags = 0.0;
uniform float stubble = 0.0;
uniform float bruise = 0.0;
uniform float hair_paint = 1.0;
uniform vec4 hair_col : source_color = vec4(0.1, 0.06, 0.05, 1.0);
uniform float shade = 0.0;
varying vec3 opos;
varying vec3 onrm;
void vertex() { onrm = NORMAL; opos = VERTEX; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float line(float d, float t, float aa) { return 1.0 - smoothstep(t - aa, t + aa, abs(d)); }
void fragment() {
	vec2 p = UV;
	vec3 c = skin.rgb;
	float aa = max(fwidth(p.x), fwidth(p.y)) * 0.8 + 0.00004;
	float front = UV2.y > 0.5 ? 0.0 : smoothstep(0.02, 0.12, -onrm.z);
	vec3 dark = brow_col.rgb * 0.35;
	if (front > 0.0) {
		vec3 f = c;
		float sx = sign(p.x);
		vec2 q = vec2(abs(p.x) - 0.0318, p.y + 0.002);
		if (freckles > 0.0) {
			vec2 cell = floor(p * 330.0);
			float h = hash(cell);
			vec2 o = fract(p * 330.0) - 0.5;
			float zone = smoothstep(0.02, 0.01, abs(p.y + 0.026)) * smoothstep(0.058, 0.045, abs(p.x));
			f = mix(f, c * vec3(0.72, 0.5, 0.42), step(0.72, h) * zone * (1.0 - smoothstep(0.25, 0.35, length(o))) * freckles);
		}
		float blush = smoothstep(0.022, 0.0, length((q - vec2(0.012, -0.027)) * vec2(0.75, 1.3)));
		f = mix(f, f * vec3(1.03, 0.82, 0.78), blush * 0.35);
		float u = q.x / eye_w;
		float in_x = step(abs(u), 1.0);
		float cu = sqrt(max(0.0, 1.0 - u * u));
		float sl = slant * q.x;
		float open = 1.0 - blink;
		float top = eye_h * pow(cu, 0.75) * mix(-0.35, 1.0, open) + sl;
		float bot = -eye_h * 0.72 * pow(cu, 0.9) + sl;
		if (eyeshadow > 0.0) {
			float z = (q.y - top) / 0.013;
			f = mix(f, shadow_col.rgb, eyeshadow * 0.75 * smoothstep(1.0, 0.0, z) * step(0.0, z) * smoothstep(1.35, 0.8, abs(u)));
		}
		if (bags > 0.0) f = mix(f, f * vec3(0.72, 0.6, 0.72), bags * smoothstep(0.004, 0.0, abs(q.y - bot + 0.0045)) * smoothstep(1.0, 0.4, abs(u)));
		if (bruise > 0.0 && p.x > 0.0) f = mix(f, vec3(0.2, 0.05, 0.22), bruise * 0.6 * smoothstep(0.03, 0.008, length(q - vec2(0.003, -0.006))));
		f = mix(f, f * vec3(0.78, 0.6, 0.6), line(q.y - top - 0.0055, 0.0004, aa) * smoothstep(0.95, 0.5, abs(u)) * open);
		float inside = in_x * smoothstep(-aa, aa, top - q.y) * smoothstep(-aa, aa, q.y - bot);
		vec3 eye = mix(vec3(0.80, 0.80, 0.81), vec3(0.50, 0.50, 0.56), smoothstep(top - 0.0065, top - 0.002, q.y));
		vec2 ic = vec2((p.x - sx * 0.0318) - look.x * 0.006 + sx * 0.001, q.y - sl - 0.0010 - look.y * 0.003);
		float ir = length(ic * vec2(1.12, 0.95));
		float R = max(eye_h * 0.98, 0.0078);
		float iw = smoothstep(R + aa, R - aa, ir);
		vec3 icol = mix(iris.rgb * 1.05 + 0.03, iris.rgb * 0.30, smoothstep(-R * 0.7, R * 0.6, ic.y));
		icol = mix(icol, iris.rgb * 0.18, smoothstep(R * 0.78, R * 0.92, ir));
		icol = mix(icol, vec3(0.01), smoothstep(R * 0.42 + aa, R * 0.42 - aa, ir));
		eye = mix(eye, icol, iw);
		eye = mix(eye, vec3(1.0), smoothstep(R * 0.26 + aa, R * 0.26 - aa, length(ic - vec2(-R * 0.36, R * 0.42))));
		eye = mix(eye, iris.rgb * 1.2 + 0.10, smoothstep(R * 0.15 + aa, R * 0.15 - aa, length(ic - vec2(R * 0.32, -R * 0.45))));
		f = mix(f, eye, inside);
		float lt = 0.0018 + 0.0015 * lash * smoothstep(-0.6, 1.0, u);
		float ext = step(-1.02, u) * step(u, 1.0 + 0.16 * lash);
		float ly = q.y - (u > 1.0 ? sl + (u - 1.0) * 0.022 : top);
		f = mix(f, dark, line(ly, lt * mix(1.0, 0.75, blink), aa) * ext);
		f = mix(f, mix(f, dark, 0.55), line(q.y - bot, 0.00045, aa) * smoothstep(-0.3, 0.4, u) * step(u, 1.0) * open);
		float bu = (q.x - 0.0035) / (eye_w * 1.06);
		float by = brow_y - 0.0035 * bu * bu + q.x * (slant * 0.18 - brow_tilt);
		float bt = brow_t * (0.45 + 0.55 * smoothstep(1.05, -0.5, bu));
		f = mix(f, brow_col.rgb, line(q.y - by, bt, aa) * step(abs(bu), 1.0));
		vec2 n = p - vec2(0.0, -0.0300);
		f = mix(f, c * vec3(0.62, 0.42, 0.42), line(n.y + 0.0012 - n.x * n.x * 40.0, 0.0008, aa) * smoothstep(0.0062, 0.004, abs(n.x)));
		vec2 m = p - vec2(0.0, -0.0502);
		float mu = m.x / mouth_w;
		float mc = mouth_curve * 0.006 * (mu * mu - 0.35);
		float mt = mc + 0.0012;
		float mb = mc - mouth_open * 0.013 * sqrt(max(0.0, 1.0 - mu * mu));
		if (lipstick > 0.0) {
			float up = mc + 0.0042 * (1.0 - mu * mu) * (0.75 + 0.35 * smoothstep(0.0, 0.25, abs(mu)));
			float lo = mb - 0.0055 * (1.0 - mu * mu);
			f = mix(f, lip.rgb, lipstick * smoothstep(-aa, aa, up - m.y) * smoothstep(-aa, aa, m.y - lo) * step(abs(mu), 1.0));
		} else {
			f = mix(f, c * vec3(0.8, 0.55, 0.55), line(m.y - mb + 0.007, 0.0007, aa) * smoothstep(0.45, 0.25, abs(mu)));
		}
		float mo = step(abs(mu), 1.0) * smoothstep(-aa, aa, mt - m.y) * smoothstep(-aa, aa, m.y - mb) * step(0.02, mouth_open);
		vec3 mcol = mix(vec3(0.25, 0.03, 0.05), vec3(0.75, 0.25, 0.28), smoothstep(-0.004, -0.009, m.y - mc));
		mcol = mix(mcol, vec3(0.95), step(-0.003, m.y - mc));
		f = mix(f, mcol, mo);
		f = mix(f, vec3(0.16, 0.04, 0.05), line(m.y - mc, 0.00105, aa) * smoothstep(1.08, 0.9, abs(mu)));
		if (stubble > 0.0) {
			float z = smoothstep(-0.03, -0.042, p.y + abs(p.x) * -0.25) * smoothstep(0.0035, 0.006, abs(m.y - mc));
			float d = smoothstep(0.62, 0.4, length(fract(p * 700.0) - 0.5));
			f = mix(f, mix(f, brow_col.rgb, 0.5), stubble * z * (0.35 + 0.5 * d));
		}
		if (scar > 0.0) {
			vec2 s = p - vec2(-0.034, 0.006);
			float d = s.x + s.y * 0.25;
			f = mix(f, c * vec3(1.0, 0.55, 0.5), line(d, 0.0011, aa) * step(abs(s.y), 0.034) * scar);
		}
		c = mix(c, f, front);
	}
	if (hair_paint > 0.0) {
		float a = abs(atan(opos.x, -opos.z - 0.004));
		float hl = mix(0.066, 0.052, smoothstep(0.0, 0.55, a));
		hl = mix(hl, 0.028, smoothstep(0.75, 0.95, a));
		hl = mix(hl, -0.022, smoothstep(1.08, 1.16, a));
		hl = mix(hl, 0.034, smoothstep(1.34, 1.42, a) * (1.0 - smoothstep(1.85, 1.95, a)));
		hl = mix(hl, -0.075, smoothstep(1.85, 1.98, a));
		float k = smoothstep(-0.0012, 0.0012, p.y - hl);
		float fade = mix(1.0, smoothstep(hl, 0.075, p.y) * 0.5 + 0.5, step(hair_paint, 0.9));
		c = mix(c, hair_col.rgb, k * fade * mix(0.85, 1.0, hair_paint));
	}
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * fres * 0.25;
}
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION;
	float lit = smoothstep(-0.06, 0.16, ndl);
	vec3 col = LIGHT_COLOR / PI * at * lit;
	float under = LIGHT_IS_DIRECTIONAL ? 1.0 - lit * at : (1.0 - lit) * ATTENUATION * 0.5;
	col += LIGHT_COLOR / PI * under * vec3(0.20, 0.09, 0.07);
	DIFFUSE_LIGHT += col;
}
