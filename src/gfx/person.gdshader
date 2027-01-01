shader_type spatial;
// Outfits, skin and hair. Every vertex names palette slots; garments add drawn detail from a mask sheet.
render_mode cull_disabled, specular_disabled;
uniform vec4 varnish : source_color = vec4(0.0); // on nails
uniform float capped = 0.0; // hair flattened under a hat catches no light
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 pal[12] : source_color;
uniform vec4 swing = vec4(0.0); // how far the cloth has swung: across, out, back; and a hood's bounce. src/actors/swing.gd
uniform sampler2DArray cloth : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray wear : filter_linear_mipmap_anisotropic, repeat_disable; // tailored garments: R second colour, G ink and shade, B third colour
uniform vec2 top_pat = vec2(0.0, 1.0); // printed or woven pattern: kind, size
uniform vec2 leg_pat = vec2(0.0, 1.0);
uniform vec4 top_print : source_color = vec4(1.0);
uniform vec4 leg_print : source_color = vec4(1.0);
uniform vec4 sock : source_color = vec4(1.0, 1.0, 1.0, 0.0); // pulled up to the knee, when there are any
uniform vec4 sock_top : source_color = vec4(1.0);
uniform float shade = 0.0; // 1 when something stands between the person and the sun
uniform vec4 flash : source_color = vec4(0.0);
uniform float num = 0.0; // on the back of a football shirt; over 100 it's a real kit, so the shirt's own stripes come off
uniform vec4 num_col : source_color = vec4(1.0);
const int DIG[10] = {31599, 11415, 29671, 29647, 23497, 31183, 31215, 29257, 31727, 31695};
float digit(vec2 q, int n) { return q.x < 0.0 || q.x >= 1.0 || q.y < 0.0 || q.y >= 1.0 ? 0.0 : float((DIG[n] >> (14 - int(q.y * 5.0) * 3 - int(q.x * 3.0))) & 1); }
varying flat vec4 slot;
varying flat float kind;
varying flat float layer;
varying flat float cut; // metres across the sheet for tailored pieces, else 0
varying float ao;
varying flat float tint;
varying float alp; // hair: how far along the lock
varying float far;
varying float cast;
float hh(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hh(i), hh(i + vec2(1, 0)), f.x), mix(hh(i + vec2(0, 1)), hh(i + vec2(1, 1)), f.x), f.y); }
float band(float x, float w) { float f = abs(fract(x) - 0.5); float a = fwidth(x) + 0.001; return smoothstep(w + a, w - a, f) * (1.0 - smoothstep(0.35, 1.0, a)) + 2.0 * w * smoothstep(0.35, 1.0, a); }
vec3 printed(vec3 c, vec2 u, float kind_, float z, vec3 k) { // cloth patterns in metres
	if (kind_ < 1.5) { c = mix(c, k, (band(u.x * z, 0.16) + band(u.y * z, 0.16)) * 0.36); return mix(c, vec3(0.85, 0.78, 0.5), max(band(u.x * z + 0.5, 0.025), band(u.y * z + 0.5, 0.025)) * 0.5); } // tartan
	if (kind_ < 2.5) return mix(c, k, band(u.y * z, 0.22)); // hoops
	if (kind_ < 3.5) return mix(c, k, band(u.x * z, z > 60.0 ? 0.24 : 0.05) * (z > 60.0 ? 0.6 : 0.55)); // pinstripe, cord
	if (kind_ < 4.5) { float a = vn(u * z * 1.6 + 3.0) * 0.65 + vn(u * z * 3.7) * 0.35; c = mix(c, k, step(0.52, a)); return mix(c, mix(c, vec3(0.55, 0.50, 0.38), 0.55), step(0.60, vn(u * z * 1.9 + 21.0) * 0.7 + vn(u * z * 4.1 + 9.0) * 0.3)); } // camouflage
	if (kind_ < 5.5) { vec2 q = u * z, i = floor(q); vec2 o = fract(q) - 0.5 - (vec2(hh(i), hh(i + 7.0)) - 0.5) * 0.45; float a = atan(o.y, o.x) + hh(i + 3.0) * 6.0; float r = length(o); float e = fwidth(q.x) + 0.02; float f = smoothstep(0.27 + e, 0.27 - e, r / (0.78 + 0.22 * cos(a * 5.0))); c = mix(c, k, f); return mix(c, vec3(0.95, 0.86, 0.55), smoothstep(0.08 + e, 0.08 - e, r)); } // flowers
	if (kind_ < 6.5) { vec2 q = u * vec2(900.0, 260.0); float fw = smoothstep(1.1, 0.35, max(fwidth(q.x), fwidth(q.y))); float knit = band(u.x * 210.0, 0.25) * smoothstep(0.7, 0.3, fwidth(u.x * 210.0)); return mix(c, k, 0.14 + (vn(q) - 0.5) * 0.30 * fw + (knit - 0.5) * 0.05 + (vn(u * 9.0) - 0.5) * 0.06); } // marl: flecks one thread long that melt into one colour a step away
	if (kind_ < 7.5) return mix(c, k, 0.24 * smoothstep(0.30, 0.80, vn(u * vec2(5.0, 3.0))) + 0.10 * vn(u * vec2(330.0, 70.0)) * smoothstep(1.2, 0.4, fwidth(u.x * 330.0))); // denim
	if (kind_ < 8.5) { c = mix(c, k, band(u.x * z, 0.25) * 0.42 + band(u.y * z, 0.25) * 0.42); return mix(c, vec3(0.92), max(band(u.x * z + 0.5, 0.02), band(u.y * z + 0.5, 0.02)) * 0.35); } // flannel check
	if (kind_ < 9.5) { vec2 q = u * z; q.x += 0.5 * mod(floor(q.y), 2.0); vec2 o = fract(q) - 0.5; float e = fwidth(q.x) + 0.02; return mix(c, k, smoothstep(0.24 + e, 0.24 - e, length(o))); } // spots
	float t = abs(fract(u.x * z * 0.5) * 2.0 - 1.0); return mix(c, k, band(u.y * z * 2.0 + t * 1.2, 0.22) * 0.45); // herringbone
}
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
float streaks(float x, float el, float id, float at_, float len) { // short pointed streaks in a ring round the head
	float s = 0.0;
	for (int i = 0; i < 2; i++) { float q = x * (1.6 + float(i) * 0.9) + id * (5.0 + float(i) * 7.0); float n = floor(q); float r = h1(n * 1.31 + id * 17.0 + float(i) * 3.7); float l = 1.0 - abs(fract(q) * 2.0 - 1.0); float d = abs(el - at_ - (r - 0.5) * 9.0 - x * 2.0) - len * (0.25 + r) * l; float e = fwidth(el) * 0.9 + 0.15; s = max(s, smoothstep(e, -e, d) * step(0.52, h1(n * 2.7 + id * 29.0 + float(i))) * smoothstep(0.30, 0.42, l)); }
	return s;
}
void vertex() {
	float hg = CUSTOM0.x;
	if (hg > 0.001 && dot(swing, swing) > 1e-7) { // a loose hem: it swings away from the body and never into it
		vec2 o = normalize(NORMAL.xz + vec2(1e-5)); float away = dot(o, swing.xz); float amt = length(swing.xz);
		vec2 m = (o * max(away, 0.0) * 0.75 + swing.xz * (away > 0.0 ? 0.30 : 0.05) + o * swing.y) * hg;
		m += o * (0.5 + 0.5 * sin(VERTEX.y * 24.0 + atan(o.y, o.x) * 3.0 + TIME * 8.0)) * amt * hg * 0.16;
		VERTEX.xz += m; VERTEX.y += dot(m, m) / max(hg, 0.05) * 0.5;
	} else if (hg < -0.001) { VERTEX.y += swing.w * -hg; VERTEX.z += max(swing.z, 0.0) * 0.05 * -hg; }
	float k = floor(UV2.x + 0.5);
	kind = floor(k / 64.0); layer = k - kind * 64.0;
	slot = floor(COLOR * 255.0 + 0.5);
	cut = UV2.y > 1.5 ? UV2.y - 2.0 : 0.0;
	ao = COLOR.b; tint = COLOR.g; alp = COLOR.a; far = smoothstep(1.2, 5.0, -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z);
	if (kind == 5.0) { // shirts under open jackets: held back so they never break through
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		VERTEX += normalize(VERTEX - eye) * 0.050 * clamp(UV2.x - k, 0.0, 0.4); // none at all by the collar
	} else if (kind == 1.0 && layer < 30.5) { // and skin always sits a little behind whatever covers it
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz; VERTEX += normalize(VERTEX - eye) * 0.009 * (layer == 26.0 ? smoothstep(0.14, 0.32, UV2.y) : smoothstep(1.475, 1.445, UV.y) * smoothstep(0.17, 0.13, abs(UV.x))); // but not a bare foot, or nails and straps would hang clear of it
	}
}
void fragment() {
	cast = 0.0; if (kind == 1.0 && layer > 30.5 && in_pocket((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz)) discard;
	vec3 c = pal[int(slot.r)].rgb;
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (cut > 0.0) {
		vec2 u = UV * cut;
		if (slot.r < 0.5 && top_pat.x > 0.5) c = printed(c, u, top_pat.x, top_pat.y, top_print.rgb);
		else if (slot.r > 4.5 && slot.r < 5.5 && leg_pat.x > 0.5) c = printed(c, u, leg_pat.x, leg_pat.y, leg_print.rgb);
		vec3 m = texture(wear, vec3(UV, layer)).rgb; float nb = 0.0;
		if (layer == 10.0 && slot.r < 0.5 && UV.y < 0.672) {
			if (num > 99.5) m.r = 0.0;
			float x = -(UV.x > 0.5 ? UV.x - 0.9707 : UV.x) * 1024.0; float y = (UV.y * 1024.0 - 268.0) / 220.0;
			if (abs(x) < 90.0 && UV.y > 0.275 && UV.y < 0.43) m.b = 0.0;
			if (abs(x) < 130.0 && y > -0.1 && y < 1.1) { int n = int(mod(num, 100.0) + 0.5); if (n > 9) nb = max(digit(vec2((x + 122.0) / 114.0, y), n / 10), digit(vec2((x - 8.0) / 114.0, y), n % 10)); else if (n > 0) nb = digit(vec2((x + 60.0) / 120.0, y), n); }
		}
		c = mix(c, pal[int(slot.g)].rgb, smoothstep(0.35, 0.65, m.r));
		c = mix(mix(c, pal[int(slot.a)].rgb, smoothstep(0.35, 0.65, m.b)), num_col.rgb, nb);
		float g = m.g * 2.0;
		c = g < 1.0 ? c * mix(vec3(0.13, 0.13, 0.19), vec3(1.0), g) : mix(c, c * 1.35 + 0.07, g - 1.0);
		vec2 w = u * 900.0; float px = max(length(dFdx(w)), length(dFdy(w))); c *= 1.0 + (abs(fract(w.x + w.y * 0.6) - 0.5) * 2.0 - 0.5) * 0.07 * (1.0 - smoothstep(0.15, 0.45, px)); // twill, gone before it can shimmer
	} else if (layer < 22.5) {
		vec2 uv = layer < 13.5 && UV.y < 0.73 ? vec2(1.0 - UV.x, UV.y) : UV;
		vec2 dx = dFdx(UV), dy = dFdy(UV);
		if (layer < 13.5 && UV.y > 0.735) uv.y = 0.74 + fract((UV.y - 0.74) * 4.0) * 0.25;
		vec3 m = textureGrad(cloth, vec3(uv, layer), dx, dy).rgb;
		c = mix(c, pal[int(slot.g)].rgb, smoothstep(0.35, 0.65, m.r));
		c = mix(c, pal[int(slot.a)].rgb, smoothstep(0.35, 0.65, m.b));
		float g = m.g * 2.0;
		c = g < 1.0 ? mix(c * vec3(0.34, 0.34, 0.40), c, g) : mix(c, c * 1.25 + 0.08, g - 1.0);
	}
	if (kind < 0.5 || kind == 5.0) c *= 1.0 - 0.8 * slit((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float day = mix(1.0, 0.30, night); vec3 e = vec3(0.0); vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float k = dot(wn, K);
	ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0; AO_LIGHT_AFFECT = 0.0; AO = mix(0.58, 1.0, smoothstep(0.10, 0.80, ao)) * mix(0.90, 1.02, wn.y * 0.5 + 0.5);
	if (kind == 2.0) { // hair, drawn as Aethel's is: deep masses, a few pen strokes, pointed cool highlights
		float along = alp, sid = tint, x = UV.x, el = UV.y * 90.0; float curl = step(0.05, along) * step(along, 0.08); float solid = step(0.08, along); if (fwidth(x) > 1.1 && solid > 0.5) discard;
		vec3 hn = FRONT_FACING ? wn : -wn; if (!FRONT_FACING) NORMAL = -NORMAL; float t = (along - 0.1) / 0.9; float depth = smoothstep(0.34, 0.80, ao); float kk = dot(hn, K) * 0.5 + 0.5; vec3 c0 = c; float l0 = dot(c, vec3(0.3, 0.6, 0.1)); c *= mix(0.95 + 0.10 * sid, 1.0, far);
		c *= mix(mix(vec3(0.46, 0.46, 0.60), vec3(0.62, 0.56, 0.62), l0), vec3(1.0), depth) * mix(mix(vec3(0.66, 0.66, 0.80), vec3(0.78, 0.72, 0.78), l0), vec3(1.14, 1.13, 1.10), smoothstep(0.30, 0.85, kk));
		float fx = fwidth(x); float edge = fx * 0.8 + 0.015, fine = 1.0 - smoothstep(0.10, 0.45, fx); c *= 1.0 - 0.34 * smoothstep(0.80 - edge, 0.80 + edge, abs(x)) * fine;
		float x0 = (h1(sid * 7.0) - 0.5) * 0.8, x1 = x0 + (sid < 0.5 ? 0.55 : -0.55); float w = 0.022 + fx * 0.6; float ln = max((1.0 - smoothstep(w, w * 2.0, abs(x - x0 * (1.0 - t * 0.5)))) * smoothstep(0.40, 0.52, t + h1(sid * 5.0) * 0.2) * step(0.45, h1(sid * 37.0)), (1.0 - smoothstep(w, w * 2.0, abs(x - x1))) * smoothstep(0.55, 0.65, t) * step(0.5, h1(sid * 13.0))); c *= 1.0 - 0.50 * ln * fine * step(t, 0.97) * solid;
		float turn = dot(normalize(hn.xz + 1e-4), normalize(vw.xz + 1e-4)); float st = streaks(x, el, sid, 38.0 + (h1(sid * 3.0) - 0.5) * 12.0, 10.0) * step(0.40, h1(sid * 61.0)) * smoothstep(0.10, 0.65, turn) * smoothstep(0.62, 0.80, ao) * solid * (1.0 - capped);
		c = mix(c, min(c0 * 1.40 + mix(vec3(0.10, 0.14, 0.20), vec3(0.10, 0.09, 0.07), smoothstep(0.02, 0.35, l0)), vec3(0.98)) * (0.74 + 0.26 * kk), st * mix(0.75, 0.42, far)); if (curl > 0.5) { // a curl: round, darker to its edge, one drawn coil and a small crescent of light
			vec2 q = UV; float r = length(q), g = fwidth(q.x) + fwidth(q.y); float fn = 1.0 - smoothstep(0.12, 0.40, g); float an = atan(q.y, q.x) + sid * 6.283; float turn_ = fract(an / 6.283); float rs = 0.16 + 0.62 * turn_; float lw = (0.030 + 0.045 * sin(turn_ * 3.14)) + g * 0.5; c = c0 * mix(0.95 + 0.10 * sid, 1.0, far) * mix(mix(0.46, 0.66, l0), 1.0, smoothstep(0.46, 0.86, ao)) * mix(0.72, 1.12, smoothstep(0.25, 0.80, kk));
			c *= 1.0 - 0.42 * smoothstep(lw + g * 0.5, lw - g * 0.5, abs(r - rs)) * step(turn_, 0.94) * fn; float cr = smoothstep(0.10 + g, 0.10 - g, abs(r - 0.62)) * smoothstep(0.50, 0.75, dot(normalize(q + 1e-4), vec2(-0.45, -0.89))) * step(0.35, h1(sid * 13.0)) * smoothstep(0.45, 0.75, kk); c = mix(c, min(c0 * 1.35 + vec3(0.10, 0.11, 0.13), vec3(0.98)), cr * 0.55 * fn); }
		e = rim(c, hn, K, nv, depth) * 0.8 * (1.0 - 0.8 * capped); AO = 1.0;
	} else if (kind == 3.0) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		c = mix(c, vec3(0.95, 0.98, 1.0) * mix(1.0, 0.35, night), smoothstep(0.35, 0.40, r.y) * 0.75);
	} else if (kind == 4.0) { // spectacle lens
		float q = UV.x * 0.62 + UV.y * 0.78; if (!(abs(q - 0.42) < 0.10 || abs(q - 0.64) < 0.035) || length(UV) > 0.86) discard;
	} else if (kind == 1.0 && layer < 30.5 && sock.a > 0.5 && UV.y < 0.475 && layer != 26.0) { // football socks
		float y = UV.y, fy = fwidth(y) + 0.0006; c = mix(sock.rgb, sock_top.rgb, max(smoothstep(0.442 - fy, 0.442 + fy, y), smoothstep(0.012 + fy, 0.012 - fy, abs(y - 0.408)))); c *= 1.0 - 0.45 * smoothstep(0.468, 0.475, y); c *= 1.0 + (band(UV.x * 160.0, 0.25) - 0.5) * 0.10 * smoothstep(0.6, 0.2, fwidth(UV.x * 160.0)); c *= 1.0 - 0.10 * smoothstep(0.35, 0.65, vn(vec2(UV.x * 9.0, y * 42.0))) * smoothstep(0.24, 0.10, y);
		k -= (1.0 - ao) * 0.30; float f = form(k, 0.02, 0.80); e = rim(c, wn, K, nv, ao); c = cloth_tone(c, f);
	} else if (kind == 1.0) { // skin, with the shadow the head throws on the neck
		c = min(c * vec3(1.055, 1.10, 1.18), vec3(1.0)); if (layer > 30.5) { c = nails(c, UV, varnish); cast = 0.0; } else if (layer < 25.5) { float y0 = 1.480 + UV.x * 0.16 + UV.x * UV.x * 3.0; cast = smoothstep(y0 - 0.0035, y0 + 0.0035, UV.y) * step(abs(UV.x), 0.09); }
		k = min(k - 0.10, layer > 30.5 ? 1.0 : (ao - 0.50) * 1.4); k = mix(k, min(k, -0.35), cast); float w = fwidth(k) * 0.8 + 0.012; float ed = smoothstep(-w * 2.0 - 0.012, 0.0, k) * (1.0 - smoothstep(0.0, w * 2.0 + 0.012, k)); e = rim(c, wn, K, nv, ao) * 0.35; c = skin_flat(c, smoothstep(-w, w, k), ed * 0.55); if (layer == 26.0) c = mix(c, c * vec3(0.30, 0.16, 0.13), footlines(vec3(UV.x, UV2.y, UV.y), nv));
	} else {
		k -= (1.0 - ao) * 0.60; float f = form(k, 0.02, 0.80); e = rim(c, wn, K, nv, ao); c = cloth_tone(c, f);
	}
	ALBEDO = c;
	EMISSION = mix(e * day, flash.rgb, flash.a);
	if (flash.a > 0.0) ALBEDO = mix(ALBEDO, vec3(0.0), flash.a);
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION; float nl = dot(NORMAL, LIGHT); vec3 col;
	if (kind == 2.0) col = vec3(smoothstep(-0.25, 0.75, nl) * mix(0.55, 1.0, smoothstep(0.34, 0.80, ao)));
	else col = vec3(LIGHT_IS_DIRECTIONAL ? (kind == 1.0 ? 1.0 : mix(0.72, 1.0, smoothstep(-0.55, 0.35, nl))) : mix(0.42, 0.62, smoothstep(-0.30, 0.55, nl))); // light, shade and folds are drawn above; the sun sets how bright and what colour
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
