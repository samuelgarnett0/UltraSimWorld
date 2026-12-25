shader_type spatial;
// Outfits, skin and hair. Every vertex names palette slots; garments add drawn detail from a mask sheet.
render_mode cull_disabled;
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
void vertex() {
	float k = floor(UV2.x + 0.5);
	kind = floor(k / 64.0); layer = k - kind * 64.0;
	slot = floor(COLOR * 255.0 + 0.5);
	ao = COLOR.b; tint = COLOR.g;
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
		c = g < 1.0 ? mix(c * vec3(0.32, 0.28, 0.40), c, g) : mix(c, c * 1.25 + 0.08, g - 1.0);
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
	if (kind == 2.0) {
		c *= mix(0.82, 1.12, tint) * mix(0.72, 1.0, ao);
		float edge = min(UV.x, 1.0 - UV.x); float ew = fwidth(UV.x);
		c *= mix(1.0, 0.42, smoothstep(0.10 + ew, 0.05, edge) * clamp(1.0 - ew * 3.0, 0.0, 1.0));
		float z = abs(fract(UV.x * 1.0 + tint * 3.0) - 0.5) * 0.16 + tint * 0.05;
		float b = smoothstep(0.60 + z, 0.62 + z, wn.y) * (1.0 - smoothstep(0.80 - z * 0.6, 0.82 - z * 0.6, wn.y));
		c = mix(c, c * 1.5 + vec3(0.07, 0.075, 0.10), b);
	} else if (kind == 3.0) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		c = mix(c, vec3(0.95, 0.98, 1.0) * mix(1.0, 0.35, night), smoothstep(0.35, 0.40, r.y) * 0.75);
	} else if (kind == 4.0) { // spectacle lens
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float k = r.x + r.y * 0.7 - 0.1;
		if (!(abs(k) < 0.055 || abs(k - 0.13) < 0.018)) discard;
	}
	if (kind == 1.0) { // the shadow the head throws on the neck
		float y0 = 1.492 + UV.x * 0.22 + UV.x * UV.x * 3.0;
		cast = smoothstep(y0 - 0.0012, y0 + 0.0012, UV.y) * step(abs(UV.x), 0.09);
		c *= mix(vec3(1.0), vec3(0.90, 0.80, 0.84), cast);
	}
	ALBEDO = c;
	vec3 e = c * fres * mix(0.30, 0.40, night);
	EMISSION = mix(e, flash.rgb, flash.a);
	if (flash.a > 0.0) ALBEDO = mix(ALBEDO, vec3(0.0), flash.a);
	AO = 1.0;
	NORMAL_MAP_DEPTH = 0.0;
}
void light() {
	float ndl = dot(NORMAL, LIGHT) - (1.0 - ao) * (kind == 1.0 ? 0.35 : 0.55);
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION;
	float lit = smoothstep(0.015, 0.045, ndl) * (1.0 - cast);
	vec3 col = LIGHT_COLOR / PI * lit * at;
	float under = LIGHT_IS_DIRECTIONAL ? 1.0 - lit * at : (1.0 - lit) * ATTENUATION * 0.5;
	if (kind == 1.0) col += LIGHT_COLOR / PI * under * vec3(0.34, 0.12, 0.10);
	else col += LIGHT_COLOR / PI * under * vec3(0.10, 0.06, 0.16);
	DIFFUSE_LIGHT += col;
}
