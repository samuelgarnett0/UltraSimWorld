shader_type spatial;
// Outfits, skin and hair. Every vertex names palette slots; garments add drawn detail from a mask sheet.
render_mode cull_disabled, specular_disabled;
global uniform float night;
uniform vec4 pal[12] : source_color;
uniform sampler2DArray cloth : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float shade = 0.0; // 1 when something stands between the person and the sun
uniform vec4 flash : source_color = vec4(0.0);
varying flat vec4 slot;
varying flat float kind;
varying flat float layer;
varying float ao;
varying float tint;
varying float cast;
varying vec3 rn;
void vertex() {
	float k = floor(UV2.x + 0.5);
	kind = floor(k / 64.0); layer = k - kind * 64.0;
	slot = floor(COLOR * 255.0 + 0.5);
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
	if (layer < 22.5) {
		vec2 uv = layer < 13.5 && UV.y < 0.73 ? vec2(1.0 - UV.x, UV.y) : UV;
		vec2 dx = dFdx(UV), dy = dFdy(UV);
		if (layer < 13.5 && UV.y > 0.735) uv.y = 0.74 + fract((UV.y - 0.74) * 4.0) * 0.25;
		vec3 m = textureGrad(cloth, vec3(uv, layer), dx, dy).rgb;
		c = mix(c, pal[int(slot.g)].rgb, smoothstep(0.35, 0.65, m.r));
		c = mix(c, pal[int(slot.a)].rgb, smoothstep(0.35, 0.65, m.b));
		float g = m.g * 2.0;
		c = g < 1.0 ? mix(c * vec3(0.34, 0.34, 0.40), c, g) : mix(c, c * 1.25 + 0.08, g - 1.0);
	}
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float day = mix(1.0, 0.35, night); vec3 e = vec3(0.0);
	ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0; AO_LIGHT_AFFECT = 0.0; AO = mix(0.48, 1.0, smoothstep(0.12, 0.85, ao)) * mix(0.82, 1.03, wn.y * 0.5 + 0.5);
	if (kind == 2.0) { // hair: soft masses, pen strokes, a jagged ring of light
		c *= mix(0.88, 1.14, tint); AO = mix(0.50, 1.0, smoothstep(0.30, 0.95, ao)); e = (c * 0.8 + 0.05) * pow(1.0 - nv, 3.0) * 0.16 * ao;
	} else if (kind == 3.0) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		c = mix(c, vec3(0.95, 0.98, 1.0) * mix(1.0, 0.35, night), smoothstep(0.35, 0.40, r.y) * 0.75);
	} else if (kind == 4.0) { // spectacle lens
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float k = r.x + r.y * 0.7 - 0.1;
		if (!(abs(k) < 0.055 || abs(k - 0.13) < 0.018)) discard;
	} else if (kind == 1.0) e = c * vec3(0.95, 0.42, 0.34) * pow(1.0 - nv, 2.5) * 0.10;
	else e = (c * 0.50 + 0.010) * pow(1.0 - nv, 3.5) * 0.55 * ao;
	if (kind == 1.0) { // the shadow the head throws on the neck
		float y0 = 1.480 + UV.x * 0.16 + UV.x * UV.x * 3.0;
		cast = smoothstep(y0 - 0.0035, y0 + 0.0035, UV.y) * step(abs(UV.x), 0.09);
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
		float ink = smoothstep(0.88 - wx, 0.88 + wx, abs(x)) * 0.70; float x0 = (h1(id * 7.0) - 0.5) * 0.9;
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
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (1.0 - flash.a);
}
