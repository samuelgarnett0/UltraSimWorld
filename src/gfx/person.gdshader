shader_type spatial;
// Outfits, skin and hair. Every vertex names palette slots; garments add drawn detail from a mask sheet.
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 pal[12] : source_color;
uniform sampler2DArray cloth : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray wear : filter_linear_mipmap_anisotropic, repeat_disable; // tailored garments: R second colour, G ink and shade, B third colour
uniform vec2 top_pat = vec2(0.0, 1.0); // printed or woven pattern: kind, size
uniform vec2 leg_pat = vec2(0.0, 1.0);
uniform vec4 top_print : source_color = vec4(1.0);
uniform vec4 leg_print : source_color = vec4(1.0);
uniform float shade = 0.0; // 1 when something stands between the person and the sun
uniform vec4 flash : source_color = vec4(0.0);
varying flat vec4 slot;
varying flat float kind;
varying flat float layer;
varying flat float cut; // metres across the sheet for tailored pieces, else 0
varying float ao;
varying float tint;
varying float cast;
varying vec3 rn;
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
void vertex() {
	float k = floor(UV2.x + 0.5);
	kind = floor(k / 64.0); layer = k - kind * 64.0;
	slot = floor(COLOR * 255.0 + 0.5);
	cut = UV2.y > 1.5 ? UV2.y - 2.0 : 0.0;
	ao = COLOR.b; tint = COLOR.g; rn = NORMAL;
	if (kind == 5.0) { // shirts under open jackets: held back so they never break through
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		VERTEX += normalize(VERTEX - eye) * 0.012;
	}
}
void fragment() {
	cast = 0.0;
	vec3 c = pal[int(slot.r)].rgb;
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (cut > 0.0) {
		vec2 u = UV * cut;
		if (slot.r < 0.5 && top_pat.x > 0.5) c = printed(c, u, top_pat.x, top_pat.y, top_print.rgb);
		else if (slot.r > 4.5 && slot.r < 5.5 && leg_pat.x > 0.5) c = printed(c, u, leg_pat.x, leg_pat.y, leg_print.rgb);
		vec3 m = texture(wear, vec3(UV, layer)).rgb;
		c = mix(c, pal[int(slot.g)].rgb, smoothstep(0.35, 0.65, m.r));
		c = mix(c, pal[int(slot.a)].rgb, smoothstep(0.35, 0.65, m.b));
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
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float day = mix(1.0, 0.30, night); vec3 e = vec3(0.0); vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float k = dot(wn, K);
	ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0; AO_LIGHT_AFFECT = 0.0; AO = mix(0.58, 1.0, smoothstep(0.10, 0.80, ao)) * mix(0.90, 1.02, wn.y * 0.5 + 0.5);
	if (kind == 2.0) { // hair: soft masses, darker between the layers, a broken ring of light that is there in any weather
		float id = tint, x = UV.x * 2.0 - 1.0; k += (ao - 1.0) * 1.1 + (fract(id * 7.31) - 0.5) * 0.30; float f = form(k, 0.10, 0.55); c *= mix(0.86, 1.16, tint) * mix(1.0, 1.12, smoothstep(0.2, 0.9, UV.y));
		c = c * mix(vec3(0.50, 0.50, 0.66), vec3(1.20, 1.17, 1.13), f); AO = mix(0.52, 1.0, smoothstep(0.30, 0.92, ao));
		vec3 hv = normalize(K + vw); float ring = dot(normalize(rn), hv); float saw = pow(1.0 - abs(fract(x * 0.9 + id * 5.0) * 2.0 - 1.0), 1.4); float w = 0.012 + 0.050 * saw * fract(id * 3.7); float rg = smoothstep(w + 0.012, w - 0.012, abs(ring - 0.90 + (fract(id * 11.3) - 0.5) * 0.05)) * step(0.18, fract(id * 23.1)) * smoothstep(0.55, 0.9, ao);
		c += (c * 1.1 + vec3(0.050, 0.058, 0.070)) * rg * 0.62; e = rim(c, wn, K, nv, ao) * 0.7;
	} else if (kind == 3.0) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		c = mix(c, vec3(0.95, 0.98, 1.0) * mix(1.0, 0.35, night), smoothstep(0.35, 0.40, r.y) * 0.75);
	} else if (kind == 4.0) { // spectacle lens
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float q = r.x + r.y * 0.7 - 0.1;
		if (!(abs(q) < 0.055 || abs(q - 0.13) < 0.018)) discard;
	} else if (kind == 1.0) { // skin, with the shadow the head throws on the neck
		if (layer > 30.5) { c = nails(c, UV); cast = 0.0; } else { float y0 = 1.480 + UV.x * 0.16 + UV.x * UV.x * 3.0; cast = smoothstep(y0 - 0.0035, y0 + 0.0035, UV.y) * step(abs(UV.x), 0.09); }
		k -= (1.0 - ao) * 0.35; k = mix(k, min(k, -0.35), cast); float f = form(k, 0.02, 0.62); e = rim(c, wn, K, nv, ao) * 0.6; c = skin_tone(c, f, k, 0.02);
	} else {
		k -= (1.0 - ao) * 0.60; float f = form(k, 0.05, 0.60); e = rim(c, wn, K, nv, ao); c = cloth_tone(c, f);
	}
	ALBEDO = c;
	EMISSION = mix(e * day, flash.rgb, flash.a);
	if (flash.a > 0.0) ALBEDO = mix(ALBEDO, vec3(0.0), flash.a);
}
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION; float nl = dot(NORMAL, LIGHT); vec3 col;
	if (kind == 2.0) {
		float id = tint, x = UV.x * 2.0 - 1.0, t = UV.y; nl += (ao - 1.0) * 0.9 + (h1(id * 3.0) - 0.5) * 0.16; float aa = fwidth(nl) + 0.02;
		float l = smoothstep(0.04 - aa, 0.04 + aa, nl) * 0.72 + smoothstep(0.35, 0.95, nl) * 0.40; float wx = fwidth(x) * 0.7 + 0.02;
		float ink = smoothstep(0.90 - wx, 0.90 + wx, abs(x)) * 0.55 * step(0.38, h1(id * 61.0)); float x0 = (h1(id * 7.0) - 0.5) * 0.9;
		ink = max(ink, (1.0 - smoothstep(0.05, 0.05 + wx, abs(x - x0))) * step(0.20 + 0.3 * h1(id * 5.0), t) * step(0.45, h1(id * 43.0)) * 0.8); ink *= 1.0 - smoothstep(0.10, 0.45, wx);
		float saw = pow(1.0 - abs(fract(x * 1.1 + id * 5.0) * 2.0 - 1.0), 1.5); float el = degrees(asin(clamp(rn.y, -1.0, 1.0)));
		float st = smoothstep(1.8, -1.8, abs(el - 46.0 - (h1(id * 11.0) - 0.5) * 10.0 - x * 3.0) - (3.0 + 9.0 * h1(id * 19.0)) * saw) * step(0.22, h1(id * 23.0));
		col = vec3(l) * (1.0 - ink * 0.9) + (ALBEDO * 0.9 + vec3(0.16, 0.18, 0.21)) / max(ALBEDO, vec3(0.03)) * st * 0.30 * smoothstep(0.02, 0.30, nl) * (1.0 - ink);
	} else if (kind == 1.0) {
		float l = smoothstep(-0.02, 0.10, nl - (1.0 - ao) * 0.35) * (1.0 - cast * 0.85);
		col = vec3(l) * mix(0.90, 1.04, smoothstep(0.2, 0.9, nl)) + vec3(0.30, 0.07, 0.04) * smoothstep(-0.30, 0.02, nl) * (1.0 - smoothstep(0.02, 0.22, nl)) * 0.55;
	} else {
		nl -= (1.0 - ao) * 0.55; float aa = fwidth(nl) + 0.02; float l1 = smoothstep(0.05 - aa, 0.05 + aa, nl), l2 = smoothstep(0.05, 0.75, nl);
		col = vec3(l1 * 0.70 + l2 * 0.34);
	}
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
