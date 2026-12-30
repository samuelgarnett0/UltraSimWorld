// Shared by street (walls, paving, metal: nothing is ever cut away, so a phone can skip what is hidden), street_leaf, street_in, street_rail and street_bird.
// The modelled street. CUSTOM0 = painted colour + baked shade, CUSTOM1.x = kind, .y = light from inside.
// 0 paint 1 brick 2 render 3 slate 4 house window 5 far shop window 6 sign sheet 7 leaves 8 wood 9 stone 10 metal 11 lamp 13 lead
global uniform float night;
global uniform float wet;
uniform sampler2DArray surf : filter_linear_mipmap, repeat_enable;
uniform sampler2D leaf : filter_linear_mipmap, repeat_enable;
varying float dab;
#ifdef INDOOR
uniform vec3 pal[6] : source_color; // this home's own colours (kinds 40 to 45)
#endif
uniform sampler2D signs : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float foot = 1.0; // the sign sheet has grown at the bottom since the pieces were built
#ifdef INDOOR
instance uniform float lop = 1000000.0; // cut off above this height (walls that get out of the way indoors)
instance uniform float glint = 0.0;     // worth taking
uniform vec4 hero = vec4(0.0);          // indoors: where he stands, so that nothing hides him
uniform vec3 eye = vec3(0.0);
#endif
#ifdef SHUT
uniform float shut = 1.0; // 1 the front, 2 the shop inside
#endif
#ifdef RAIL
uniform float west = -1000000.0;        // trains: gone once inside the tunnel
#endif
#ifdef BIRDS
instance uniform float ph = 0.0;
instance uniform vec4 pose = vec4(1.0, 0.0, 0.0, 0.0); // folded 0..1, head down 0..1, beat phase, beat size
#endif
#ifndef INDOOR
#include "res://src/gfx/grow.gdshaderinc"
#endif
#ifdef FADE
uniform float shown = 1.0; // 0 not there yet, 1 there
#endif
varying flat float kind;
varying flat float aux;
varying flat vec3 raw;
varying vec3 paint;
varying float shade;
varying vec3 wp;
varying vec3 wn;
#ifndef INDOOR
varying float veil;
#include "res://src/gfx/veil.gdshaderinc"
#endif
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 lin(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
void vertex() {
	kind = floor(CUSTOM1.x * 255.0 + 0.5); aux = CUSTOM1.y * 2.55; raw = CUSTOM0.rgb; paint = lin(CUSTOM0.rgb); shade = CUSTOM0.a;
#ifdef INDOOR
	if (kind >= 40.0) { int q = int(kind) - 40; paint = pal[q] * (CUSTOM0.r / 0.8) * (CUSTOM0.r / 0.8); kind = (q == 2 || q == 5) ? 8.0 : 0.0; }
#endif
#ifndef INDOOR
	VERTEX = grown(VERTEX, MODEL_MATRIX);
#endif
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
#ifdef BIRDS
	if (kind == 14.0) { float go = smoothstep(-0.2, 0.5, sin(TIME * 0.55 + ph * 6.3)); float b = sin(TIME * 8.5 + ph * 20.0) * go; float ax = abs(VERTEX.x); VERTEX.y += ax * (0.16 + 0.42 * b) + max(ax - 0.35, 0.0) * (0.55 * cos(TIME * 8.5 + ph * 20.0) * go - 0.30); VERTEX.y -= 0.03 * b; }
	if (kind == 15.0) {
		float side = sign(VERTEX.x), fo = pose.x;
		if (aux > 0.75 && aux < 1.25) {
			float b = sin(pose.z), b2 = sin(pose.z - 0.9), ax = max(abs(VERTEX.x) - 0.045, 0.0); vec3 q = VERTEX;
			q.y += pose.w * (ax * b * 1.15 + max(ax - 0.13, 0.0) * b2) + ax * 0.12; q.x = side * (0.045 + ax * (1.0 - 0.22 * abs(b) * pose.w));
			vec3 r = vec3(side * (0.059 + 0.010 * UV.y - 0.042 * UV.x), 0.224 - 0.088 * UV.y * (1.0 - 0.7 * UV.x) - 0.045 * UV.x, -0.070 + 0.275 * UV.x + 0.03 * UV.y);
			VERTEX = mix(q, r, fo); NORMAL = normalize(mix(NORMAL, vec3(side, 0.55, 0.0), fo));
		} else if (aux > 0.25 && aux < 0.75) {
			float a = pose.y * 1.45, cs = cos(a), sn = sin(a); vec3 pv = vec3(0.0, 0.205, -0.055), q = VERTEX - pv; VERTEX = vec3(q.x, q.y * cs + q.z * sn, q.z * cs - q.y * sn) + pv + vec3(0.0, -0.062, -0.030) * pose.y; NORMAL = vec3(NORMAL.x, NORMAL.y * cs + NORMAL.z * sn, NORMAL.z * cs - NORMAL.y * sn);
		} else if (aux > 1.25) { float dn = clamp((0.12 - VERTEX.y) / 0.12, 0.0, 1.0); VERTEX.z += sin(pose.z) * side * 0.032 * dn * fo * pose.w; VERTEX.y = mix(0.13 + (VERTEX.y - 0.13) * 0.30, VERTEX.y, fo); VERTEX.z += (1.0 - fo) * 0.07 * dn; }
		aux = 0.0;
	}
#endif
#ifdef LEAVES
	if (kind == 7.0) { float a = sin(TIME * 1.3 + wp.x * 0.9 + wp.z * 0.7) * 0.6 + sin(TIME * 2.9 + wp.x * 2.7 + wp.y * 3.1) * 0.3; VERTEX.xz += vec2(a, a * 0.6) * 0.008; }
#endif
}
// courses of stone or brick: x = joint line 0..1, y = tone of this one, z = second random
vec3 bond(vec2 p, vec2 sz, float joint, float wob, float a) {
	p += (texture(surf, vec3(p * 0.9, 1.0)).gb - 0.5) * wob;
	float r = floor(p.y / sz.y); float x = p.x / sz.x + 0.5 * mod(r, 2.0); vec2 id = vec2(floor(x), r);
	vec2 f = vec2(fract(x) * sz.x, p.y - r * sz.y); vec2 e = min(f, sz - f); float d = min(e.x, e.y);
	float ln = 1.0 - smoothstep(joint * 0.5 - a * 0.5, joint * 0.5 + a, d); ln *= clamp(joint / max(a, 1e-4) * 1.4, 0.0, 1.0);
	return vec3(ln, h21(id + 7.3), h21(id * 1.7 + 31.0));
}
void fragment() {
#ifdef FADE
	{ vec2 dq = floor(FRAGCOORD.xy); if (fract(52.9829189 * fract(dot(dq, vec2(0.06711056, 0.00583715)))) >= shown) discard; }
#endif
#ifdef RAIL
	if (wp.x < west) discard;
#endif
#ifdef INDOOR
	if (wp.y > lop) discard;
	float rim = 0.0;
	if (hero.w > 0.5) { // a clean porthole through whatever stands between the camera and him
		vec3 d = hero.xyz - eye; float L = length(d); d /= L; float t = dot(wp - eye, d); float r = length(wp - eye - d * t); float hole = 0.60 * smoothstep(L - 0.72, L - 1.15, t);
		if (t < L - 0.72) { if (r < hole) discard; rim = step(r, hole + 0.022) * step(0.05, hole); }
	}
#endif
	vec3 c = paint; vec3 em = vec3(0.0); ROUGHNESS = 1.0; SPECULAR = 0.0;
	vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec2 tp = abs(wn.y) > 0.6 ? wp.xz : vec2(wp.x + wp.z, wp.y); float a = max(length(dFdx(tp)), length(dFdy(tp))) * 0.7 + 0.0004;
	float br = texture(surf, vec3(tp / 3.1, 1.0)).r - 0.5; float big = texture(surf, vec3(tp / 9.0 + 0.37, 1.0)).r - 0.5; // brush marks
	float sh = shade;
	if (kind == 1.0) {
		vec3 b = bond(UV, vec2(0.232, 0.078), 0.0115, 0.006, a); float near = 1.0 - smoothstep(0.020, 0.075, a);
		c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.86) * 1.06; vec3 k = c * (0.88 + 0.24 * b.y); k = mix(k, c * vec3(0.72, 0.68, 0.72), step(0.93, b.z) * 0.75); k = mix(k, c * vec3(1.16, 1.12, 1.02), step(b.z, 0.07) * 0.7);
		c = mix(c, k, near); c = mix(c, c * vec3(0.52, 0.47, 0.47), b.x * 0.80); c *= 1.0 + big * 0.34 + br * 0.10;
	} else if (kind == 2.0) {
		c *= 1.0 + br * 0.13 + big * 0.22; float drip = texture(surf, vec3(tp.x / 1.7, tp.y / 26.0, 12.0)).r; c = mix(c, c * vec3(0.80, 0.77, 0.74), smoothstep(0.47, 0.41, drip) * 0.45);
		float cr = texture(surf, vec3(UV / 5.0, 1.0)).r; c = mix(c, c * 0.62, smoothstep(0.30, 0.22, cr) * 0.6);
	} else if (kind == 3.0) {
		vec3 b = bond(UV, vec2(0.30, 0.24), 0.016, 0.01, a); c *= 0.88 + 0.24 * b.y; c = mix(c, c * 0.5, b.x * 0.8); c *= 1.0 + big * 0.3;
	} else if (kind == 9.0) { c *= 1.0 + br * 0.16 + big * 0.20; c = mix(c, c * vec3(0.78, 0.76, 0.74), smoothstep(0.62, 0.30, sh) * 0.5);
	} else if (kind == 6.0) { c = texture(signs, vec2(UV.x, UV.y * foot)).rgb; c *= 1.0 + big * 0.08;
	} else if (kind == 8.0) { c *= 1.0 + (texture(surf, vec3(tp * vec2(3.0, 0.4), 1.0)).r - 0.5) * 0.3;
#ifdef LEAVES
	} else if (kind == 7.0) {
		vec3 an = abs(wn); vec2 q = an.x > an.y && an.x > an.z ? wp.zy : (an.y > an.z ? wp.xz : wp.xy); vec3 t = texture(leaf, vec2(q.x, -q.y) * 0.95).rgb;
		if (aux < 0.5 && clamp(dot(NORMAL, VIEW), 0.0, 1.0) < 0.30 * (1.0 - t.g) * (0.4 + t.r)) discard;
		if (aux > 0.5) { dab = (t.r - 0.5) * 0.5; c *= mix(0.92, 1.08, t.r); }
		else { dab = t.r - 0.5; c *= mix(0.80, 1.16, t.r) * mix(0.90, 1.0, t.g) + t.b * 0.05; }
#endif
	} else if (kind == 0.0) { c *= 1.0 + br * 0.08 + big * 0.10;
	} else if (kind == 4.0 || kind == 5.0) {
		float id = raw.r; vec2 hs = raw.gb * 2.0; vec2 u = UV / hs; // u: -1..1 across the pane
		vec3 dir = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz; float side = dot(dir, vec3(wn.z, 0.0, -wn.x));
		float s = UV.x * 0.9 + UV.y * 0.62 + side * 0.9 + id * 5.0; float bd = smoothstep(0.42, 0.50, fract(s * 0.8)) * smoothstep(0.86, 0.78, fract(s * 0.8)) + 0.6 * smoothstep(0.90, 0.93, fract(s * 0.8));
		vec3 dk = mix(vec3(0.105, 0.135, 0.165), vec3(0.205, 0.255, 0.295), clamp(u.y * 0.5 + 0.5 + br * 0.6, 0.0, 1.0)); // painted, cool grey-blue
		c = dk + vec3(0.085, 0.105, 0.115) * bd;
		if (kind == 4.0) {
			float open = mix(0.52, 0.86, fract(id * 7.0)); float fold = 0.86 + 0.16 * step(0.5, fract(UV.x * 8.0)); vec3 cc = (fract(id * 13.0) > 0.6 ? vec3(0.50, 0.47, 0.41) : (fract(id * 13.0) > 0.3 ? vec3(0.42, 0.45, 0.46) : vec3(0.44, 0.32, 0.28))) * fold;
			float cl = step(open, abs(u.x)) * step(0.30, id); if (id > 0.88) { cl = step(-0.15 + fract(id * 31.0), u.y); cc = vec3(0.52, 0.50, 0.44) * (0.9 + 0.1 * step(0.2, fract(UV.y * 12.0))); }
			c = mix(c, cc * 0.62 + vec3(0.05, 0.07, 0.08) * bd, cl * 0.85);
			float on = step(0.45, fract(id * 31.7)) * smoothstep(0.35 + id * 0.4, 0.5 + id * 0.4, night); vec3 lc = fract(id * 17.0) > 0.88 ? mix(vec3(0.35, 0.6, 1.1), vec3(0.6, 0.4, 1.0), step(0.5, fract(TIME * 0.7 + id * 9.0))) : mix(vec3(1.15, 0.72, 0.36), vec3(1.15, 0.92, 0.60), fract(id * 5.0));
			c = mix(c, vec3(0.012, 0.018, 0.040), night * 0.94); em = lc * on * mix(0.95, 0.62, cl) * (0.75 + 0.25 * u.y);
		} else { float it = h21(floor(vec2(UV.x * 3.2, UV.y * 3.0)) + id * 40.0); c = mix(c, vec3(0.34, 0.33, 0.29) * (0.6 + 0.7 * it), 0.38 * step(u.y, 0.45)); c = mix(c, vec3(0.02, 0.025, 0.045), night * 0.9); em = vec3(1.05, 0.78, 0.48) * (0.35 + 0.45 * it) * smoothstep(0.3, 0.5, night); }
		c = mix(c, vec3(0.50, 0.60, 0.66) * (1.0 - night * 0.9), fres * 0.55); sh = 1.0;
	} else if (kind == 11.0) { em = c * mix(0.55 * aux, 2.4, night); sh = 1.0; }
	float w = wet * smoothstep(0.0, 0.5, sh); if (kind != 4.0 && kind != 5.0 && aux < 0.01) c *= 1.0 - w * 0.22;
	// baked shade is painted on as cool, darker colour
	c *= mix(vec3(0.44, 0.45, 0.52), vec3(1.0), smoothstep(0.12, 0.98, sh));
	if (aux > 0.01 && kind != 11.0) em += c * aux * mix(vec3(0.76, 0.75, 0.72), vec3(1.15, 0.92, 0.66), night);
#ifdef INDOOR
	c = mix(c, vec3(0.03, 0.05, 0.08), rim); em *= 1.0 - rim;
	em += glint * (0.5 + 0.5 * sin(TIME * 5.0)) * (vec3(0.10, 0.34, 0.40) + fres * vec3(0.5, 1.1, 1.2));
#endif
	if (kind == 10.0) c += vec3(0.42, 0.50, 0.55) * smoothstep(0.35, 0.60, rv.y) * 0.22 * (1.0 - night);
#ifndef INDOOR
	veil = veil_at(surf, wp);
#endif
#ifdef SHUT
	if (shut > 1.5) { c *= 0.32; em *= 0.05; } else if (shut > 0.5 && (kind == 11.0 || aux > 0.01)) em *= 0.05;
#endif
	ALBEDO = c; EMISSION = em; if (!FRONT_FACING) NORMAL = -NORMAL;
}
void light() {
	float n = dot(NORMAL, LIGHT); float lit = smoothstep(0.0, 0.10, n) * ATTENUATION;
#ifndef INDOOR
	lit *= veil;
#endif
	if (kind == 4.0 || kind == 5.0) lit = 0.35 + 0.35 * ATTENUATION;
#ifdef LEAVES
	if (kind == 7.0) { float k = n + dab * 0.62; lit = (0.12 * smoothstep(-0.46, -0.38, k) + 0.60 * smoothstep(-0.02, 0.06, k) + 0.36 * smoothstep(0.58, 0.66, k)) * mix(0.42, 1.0, ATTENUATION); }
#endif
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * mix(0.86, 1.04, smoothstep(0.15, 0.75, n));
}
