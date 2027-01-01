shader_type spatial;
// Aethel's outfit in one draw. Each vertex names its material; the atlas carries seams, stitching, piping and panels.
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base[16] : source_color;   // lit colour
uniform vec4 prop[16];                  // x weave scale (0 none), y weave strength, z sheen, w kind: 0 cloth 1 metal 2 glow
uniform vec4 pat[16];                   // x pattern (-1 leaves the piece off), y size
uniform vec3 recolour = vec3(0.0, 0.0, 1.0); // piping, trainers, does the piping glow at night
uniform vec4 patc[16] : source_color;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D folds : filter_linear_mipmap_anisotropic, hint_default_black; // drawn folds: shade, pen, light. tools/art/hero/clothpaint.py
uniform vec4 cap_a[8]; // limbs that throw shadows, world space, w radius
uniform vec4 cap_b[8]; // w: which limb's own cloth ignores it
uniform vec3 sh3 = vec3(0.0); // how much of the sun is blocked at his feet, waist and head
uniform float y0 = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float mat;
varying flat float limb;
varying float ao;
varying vec3 wpos;
varying float spec;
varying float kind;
varying float glow;
varying vec3 rp;
float hh(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hh(i), hh(i + vec2(1, 0)), f.x), mix(hh(i + vec2(0, 1)), hh(i + vec2(1, 1)), f.x), f.y); }
float band(float x, float w) { float f = abs(fract(x) - 0.5); float a = fwidth(x) + 0.001; return smoothstep(w + a, w - a, f); }
uniform bool cowl = false; // a hood up over the collar
uniform float thin = 0.0; // no coat: the bag hangs closer in
void vertex() { if (thin > 0.0 && CUSTOM0.x > 8.5 && CUSTOM0.x < 11.5) { float hi = smoothstep(1.12, 1.36, VERTEX.y); VERTEX.xz -= normalize(VERTEX.xz + 1e-5) * mix(0.012, 0.006, hi) * thin; VERTEX.y -= 0.013 * hi * thin; } rp = VERTEX; if (pat[int(CUSTOM0.x + 0.5)].x < -0.5) VERTEX = vec3(0.0, 1.2, 0.0); mat = CUSTOM0.x; ao = CUSTOM0.y; limb = CUSTOM0.w; }
float caps(vec3 p, vec3 L) { // shadows of arms, legs and head: smooth at any distance
	float s = 1.0;
	for (int i = 0; i < 8; i++) {
		if (cap_a[i].w <= 0.0 || abs(cap_b[i].w - limb) < 0.5) continue;
		vec3 a = cap_a[i].xyz - p, ba = cap_b[i].xyz - cap_a[i].xyz;
		float baL = dot(ba, L), bb = dot(ba, ba), aL = dot(a, L), aba = dot(a, ba);
		float u = clamp((baL * aL - aba) / max(bb - baL * baL, 1e-5), 0.0, 1.0);
		vec3 c = a + ba * u; float t = dot(c, L);
		if (t < 0.0) continue;
		float soft = 0.004 + t * 0.045;
		s = min(s, smoothstep(-soft, soft, length(c - L * t) - cap_a[i].w));
	}
	return s;
}
void fragment() {
	if (cowl && abs(mat - 3.0) > 0.5) { float an = atan(abs(rp.x), 0.012 - rp.z); if (rp.y > ((mat < 8.5 || mat > 11.5) ? 1.468 + 0.019 * exp(-pow((an - 1.6) / 0.6, 2.0)) : 1.495)) discard; }
	int m = int(mat + 0.5); vec4 q = prop[m];
	wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(NORMAL); vec3 c = base[m].rgb; kind = q.w; spec = q.z; glow = kind == 2.0 ? 1.0 : 0.0;
	vec4 pp = pat[m];
	if (pp.x > 0.5) { // cloth patterns, laid on in metres so they stay put as he moves
		vec2 u = UV2; vec3 k = patc[m].rgb; float z = pp.y;
		if (pp.x < 1.5) { float a = band(u.x * z, 0.16), b = band(u.y * z, 0.16); c = mix(c, k, (a + b) * 0.36); c = mix(c, vec3(0.85, 0.78, 0.5), max(band(u.x * z + 0.5, 0.025), band(u.y * z + 0.5, 0.025)) * 0.5); }
		else if (pp.x < 2.5) c = mix(c, k, band(u.y * z, 0.20));
		else if (pp.x < 3.5) c = mix(c, k, band(u.x * z, z > 60.0 ? 0.24 : 0.05) * (z > 60.0 ? 0.8 : 0.55));
		else if (pp.x < 4.5) { float a = vn(u * z * 1.6 + 3.0) * 0.65 + vn(u * z * 3.7) * 0.35; c = mix(c, k, step(0.52, a)); c = mix(c, mix(base[m].rgb, vec3(0.55, 0.50, 0.38), 0.55), step(0.60, vn(u * z * 1.9 + 21.0) * 0.7 + vn(u * z * 4.1 + 9.0) * 0.3)); }
		else if (pp.x < 5.5) c = mix(c, k, step(1.17, rp.y + abs(rp.x) * 0.22) * step(rp.y, 1.60));
		else if (pp.x < 6.5) c = mix(c, k, step(0.80, hh(floor(u * z * 1.6))) * 0.55);
		else if (pp.x < 7.5) { c = mix(c, k, 0.34 * smoothstep(0.35, 0.75, vn(u * vec2(7.0, 4.0))) + 0.16 * vn(u * vec2(260.0, 40.0))); }
		else { float a = band(u.x * z, 0.25), b = band(u.y * z, 0.25); c = mix(c, k, a * 0.42 + b * 0.42); c = mix(c, vec3(0.92), max(band(u.x * z + 0.5, 0.02), band(u.y * z + 0.5, 0.02)) * 0.35); }
	}
	vec3 fo = vec3(0.0); if (UV.x >= 0.0) fo = texture(folds, UV).rgb;
	if (UV.x >= 0.0) { vec4 t = texture(atlas, UV); float cy = smoothstep(0.10, 0.25, min(t.g, t.b) - t.r); float lm = dot(t.rgb, vec3(0.3, 0.6, 0.1));
		t.rgb = mix(t.rgb, base[2].rgb * clamp(lm / 0.36, 0.55, 1.35), cy * recolour.x);
		if (m == 5) t.rgb = mix(t.rgb, base[5].rgb * clamp(0.62 + lm * 3.0, 0.6, 1.1), recolour.y * (1.0 - cy) * (1.0 - smoothstep(0.10, 0.25, lm)));
		c = mix(c, t.rgb, t.a); glow = max(glow, cy * t.a * recolour.z); }
	if (q.x > 0.0) { // twill, faded out before it can shimmer
		vec2 uv = UV2 * q.x; float px = max(length(dFdx(uv)), length(dFdy(uv))); float k = (1.0 - smoothstep(0.15, 0.45, px)) * q.y;
		float tw = abs(fract(uv.x + uv.y * 0.6) - 0.5) * 2.0; float th = abs(fract(uv.y * 2.2 - uv.x * 0.3) - 0.5) * 2.0;
		c *= 1.0 + (tw * 0.65 + th * 0.35 - 0.5) * k;
	}
	if (m == 0) c *= 1.0 - 0.8 * slit(wpos);
	ROUGHNESS = 1.0; METALLIC = 0.0; NORMAL = n;
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw);
	AO = mix(0.55, 1.0, smoothstep(0.10, 0.80, ao)) * mix(0.90, 1.02, wn.y * 0.5 + 0.5); AO_LIGHT_AFFECT = 0.0;
	float k = dot(wn, K) - (1.0 - ao) * 0.60; float cs = caps(wpos, K); k = mix(min(k, -0.30), k, cs); float f = form(k, 0.02, 0.86); float lum = dot(c, vec3(0.3, 0.6, 0.1)); f *= 1.0 - fo.r * mix(0.70, 0.88, lum); c *= 1.0 - fo.r * (1.0 - smoothstep(0.0, 0.5, f)) * 0.20; c *= 1.0 - fo.g * mix(0.55, 0.70, lum); c += (c * 0.45 + 0.018) * fo.b * (1.0 - lum) * (0.35 + 0.65 * f); float day = mix(1.0, 0.30, night);
	vec3 e = rim(c, wn, K, nv, ao) * day; vec3 lit = cloth_tone(c, f); float hl = pow(clamp(dot(wn, normalize(K + vw)), 0.0, 1.0), 14.0); lit += (c * 0.5 + 0.035) * spec * smoothstep(0.35, 0.85, hl) * f * 0.8; // nylon and leather catch the light
	ALBEDO = lit; e += c * glow * mix(0.08, 1.35, night);
	if (kind == 1.0) { vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; e += c * day * (smoothstep(-0.05, 0.02, r.y) * 0.30 + smoothstep(0.55, 0.60, r.y) * 0.45); }
	EMISSION = mix(e, flash.rgb, flash.a);
	if (!FRONT_FACING) { NORMAL = -n; ALBEDO = c * 0.10 + vec3(0.004, 0.006, 0.010); EMISSION = flash.rgb * flash.a; spec = 0.0; } // up a sleeve, inside a collar
}
void light() { // folds, form and the shade of his own limbs are drawn above; the sun sets how bright and what colour
	float at = ATTENUATION * smoothstep(-0.30, 0.55, dot(NORMAL, LIGHT));
	if (LIGHT_IS_DIRECTIONAL) { float h = wpos.y - y0; at = (1.0 - mix(mix(sh3.x, sh3.y, clamp(h / 0.95, 0.0, 1.0)), sh3.z, clamp((h - 0.95) / 0.75, 0.0, 1.0))) * mix(0.72, 1.0, smoothstep(-0.55, 0.35, dot(NORMAL, LIGHT))); }
	float nh = clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0); vec3 col = vec3(1.0) + (0.8 + 0.035 / max(ALBEDO, vec3(0.02))) * spec * smoothstep(0.55, 0.95, pow(nh, kind == 1.0 ? 60.0 : 10.0));
	if (!LIGHT_IS_DIRECTIONAL) { at = ATTENUATION * mix(0.42, 0.62, smoothstep(-0.30, 0.55, dot(NORMAL, LIGHT))); col = vec3(1.0); } // a lamp warms all of him alike: no shining shoes
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
