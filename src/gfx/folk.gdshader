shader_type spatial;
// Townspeople's heads, drawn to sit beside Aethel. UV2.x: 0 face 1 ears 2 skull 3 white 4 mouth 5 iris 6 lash 7 brow.
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform sampler2D marks : filter_linear_mipmap_anisotropic; // top half: line, cheeks, lips. bottom half: age, beard shadow, freckles
uniform sampler2D eyes : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 skin : source_color = vec4(0.9, 0.7, 0.6, 1.0);
uniform vec4 iris : source_color = vec4(0.2, 0.5, 0.8, 1.0);
uniform vec4 brow_col : source_color = vec4(0.1, 0.06, 0.05, 1.0);
uniform vec4 lip : source_color = vec4(0.6, 0.25, 0.25, 1.0);
uniform vec4 shadow_col : source_color = vec4(0.3, 0.1, 0.4, 1.0);
uniform vec4 hair_col : source_color = vec4(0.1, 0.06, 0.05, 1.0);
uniform float lipstick = 0.0;
uniform float eyeshadow = 0.0;
uniform float freckles = 0.0;
uniform float stubble = 0.0;
uniform float age = 0.0;
uniform float scar = 0.0;
uniform float bruise = 0.0;
uniform float buzz = 0.0;     // cropped hair painted on the skull
uniform float brow_t = 1.0;   // brow thickness
uniform sampler2D shade_map : filter_linear_mipmap, repeat_disable; // tools/art/folkshade.py: the drawn shape of the shade for every direction of light
uniform sampler2D fringe_map : filter_linear, repeat_disable; // what hair and hats throw on the brow
uniform float flip = 0.0; // haircut the other way round
uniform vec2 shades = vec2(-1.0); // which hair, which hat
uniform vec3 hf = vec3(0.0);      // which way the head points; nought: the way the body does
uniform float gape = 0.0; // how open the mouth is
uniform float blink = 0.0;    // far heads only: the near ones really close
uniform float shut = 0.0;     // how far the near ones have closed; keeps the iris round behind a falling lid
uniform vec2 gaze = vec2(0.0);
uniform float shade = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float part;
varying vec3 pos;
varying vec2 eye_uv;
void vertex() {
	part = floor(UV2.x + 0.5); pos = VERTEX; eye_uv = UV + (part == 5.0 ? vec2(gaze.x * -0.030, gaze.y * 0.022 + UV2.y * shut) : vec2(0.0));
	if (part > 2.5) {
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		VERTEX += normalize(eye - VERTEX) * (part == 5.0 ? 0.0018 : (part == 6.0 ? 0.0026 : (part == 7.0 ? 0.0022 : (part == 3.0 ? 0.0014 : 0.0))));
	}
}
void fragment() {
	vec3 c = min(skin.rgb * vec3(1.055, 1.10, 1.18), vec3(1.0)); AO = 1.0; ROUGHNESS = 1.0; vec3 em = vec3(0.0); vec3 deep = c * mix(vec3(0.46, 0.24, 0.22), vec3(0.40, 0.30, 0.30), 1.0 - c.r);
	if (part < 2.5) {
		if (part < 0.5) {
			vec3 a = texture(marks, vec2(UV.x, UV.y * 0.5)).rgb, b = texture(marks, vec2(UV.x, UV.y * 0.5 + 0.5)).rgb;
			c = mix(c, c * vec3(1.02, 0.80, 0.76), a.g * 0.9);
			c = mix(c, c * vec3(0.93, 0.70, 0.66), a.b * 0.55); c = mix(c, lip.rgb, a.b * lipstick);
			c = mix(c, c * vec3(0.72, 0.50, 0.42), smoothstep(0.25, 0.6, b.b) * freckles);
			c = mix(c, mix(c * vec3(0.74, 0.62, 0.60), hair_col.rgb * vec3(0.9, 0.8, 0.8), 0.16), smoothstep(0.1, 0.9, b.g) * stubble * 0.62);
			if (stubble > 0.0 && b.g > 0.1) { // each hair a short dab, once you are close enough to see them
				vec2 g = vec2(UV.x * 2.0, UV.y * 1.05) * vec2(150.0, 78.0); g.x += floor(g.y) * 0.5; vec2 n = floor(g); vec2 h = fract(sin(vec2(dot(n, vec2(12.99, 78.23)), dot(n, vec2(39.34, 11.13)))) * 4375.5); vec2 q = (fract(g) - 0.5 - (h - 0.5) * 0.5) * vec2(1.0, 0.55); float w = fwidth(g.x);
				c = mix(c, hair_col.rgb, smoothstep(0.17 + w * 0.6, 0.10, length(q)) * step(0.25, h.x) * smoothstep(0.15, 0.8, b.g) * stubble * 0.62 * smoothstep(0.9, 0.25, w));
			}
			float soft = age > 0.0 ? textureLod(marks, vec2(UV.x, UV.y * 0.5 + 0.5), 5.2).r : 0.0; // the hollow each line sits in
			c = mix(c, c * vec3(0.84, 0.68, 0.64), clamp(soft * 7.0, 0.0, 0.85) * age); c = mix(c, deep, clamp(a.r * 0.85 + smoothstep(0.12, 0.55, b.r) * age * 0.80, 0.0, 1.0));
			float ex = (UV.x - 0.25) * 0.447; // metres from the middle of the face; the eyes sit .0335 either side
			if (bruise > 0.0) c = mix(c, vec3(0.28, 0.10, 0.30), bruise * 0.5 * smoothstep(0.030, 0.012, length(vec2(ex - 0.0335, (UV.y - 0.57) * 0.23))));
			if (eyeshadow > 0.0) c = mix(c, shadow_col.rgb, eyeshadow * 0.50 * smoothstep(1.0, 0.25, length(vec2((abs(ex) - 0.0355) / 0.0200, (UV.y - 0.540) / 0.042)))); // on the lids
			if (scar > 0.0) { float x = ex + 0.0335 + (UV.y - 0.55) * 0.05; c = mix(c, c * vec3(1.02, 0.60, 0.55), scar * smoothstep(0.0016, 0.0008, abs(x)) * smoothstep(0.40, 0.42, UV.y) * smoothstep(0.70, 0.68, UV.y)); }
		} else if (part > 1.5 && buzz > 0.0) c = mix(c, hair_col.rgb, buzz);
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); float k, e;
		if (part < 0.5) {
			vec3 f = dot(hf, hf) > 0.1 ? hf : -normalize(MODEL_MATRIX[2].xyz); vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0))); vec3 L = normalize((dot(own_key, own_key) > 0.01 ? own_key : sunward) + vw * 0.75); float az = atan(dot(L, r), dot(L, f)); vec2 m = texture(shade_map, UV).rg;
			k = (az > 0.0 ? m.r : m.g) - min(abs(az) / 1.5708, 1.0) * 0.74; vec2 q = clamp(vec2(fract(min(UV.x, 0.99999) * 2.0) + clamp(az, -0.9, 0.9) * 0.010, UV.y), 0.01, 0.99); float fr = 1.0; if (flip > 0.5) q.x = 1.0 - q.x;
			if (shades.x >= 0.0) fr = texture(fringe_map, (vec2(mod(shades.x, 8.0), floor(shades.x / 8.0)) + q) / 8.0).r;
			if (shades.y >= 0.0) fr = min(fr, texture(fringe_map, (vec2(mod(shades.y, 8.0), floor(shades.y / 8.0)) + q) / 8.0).r);
			k = min(k, (fr - 0.5) * 0.45); e = fwidth(k) * 0.8 + 0.006;
		} else { k = dot(wn, K) - 0.10; e = fwidth(k) * 0.8 + 0.012; }
		if (part > 1.5) k = min(k, -0.2); float lit = smoothstep(-e, e, k), ed = smoothstep(-e * 2.0 - 0.012, 0.0, k) * (1.0 - smoothstep(0.0, e * 2.0 + 0.012, k)); em = rim(c, wn, K, nv, 1.0) * (part < 0.5 ? 0.20 : (part < 1.5 ? 0.30 : 0.0)); c = skin_flat(c, lit, ed * 0.55);
	} else {
		vec2 w = part == 5.0 ? clamp(eye_uv, vec2(UV.x < 0.5 ? 0.255 : 0.505, 0.005), vec2(UV.x < 0.5 ? 0.495 : 0.745, 0.245)) : UV; vec4 t = texture(eyes, w); if (t.a < (part == 7.0 ? 0.42 / brow_t : 0.42) || (part == 4.0 && gape < 0.04)) discard;
		if (blink > 0.5 && (part == 3.0 || part == 5.0)) discard;
		c = t.rgb;
		if (part == 5.0) { c = t.r < 0.6 ? mix(iris.rgb * iris.rgb * 0.10, iris.rgb, t.r / 0.6) : mix(iris.rgb, iris.rgb * 0.75 + vec3(0.36), (t.r - 0.6) / 0.4); c = mix(c, vec3(1.0), t.g); c *= 1.18; em = c * mix(0.06, 0.40, night); }
		else if (part == 6.0) c = mix(vec3(0.030, 0.026, 0.042), brow_col.rgb * 0.30, 0.25);
		else if (part == 7.0) c = brow_col.rgb;
		else c *= 1.16;
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.3, 0.0, 0.0)).xyz + VIEW);
	}
	ALBEDO = c; EMISSION = mix(em * mix(1.0, 0.4, night), flash.rgb, flash.a);
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION;
	if (part > 2.5) DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? mix(0.86, 0.30, shade) * SUN_SHARE : ATTENUATION * 0.7) * (1.0 - flash.a);
	else DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : smoothstep(-0.35, 0.45, dot(NORMAL, LIGHT))) * (1.0 - flash.a); // the drawing already holds the light and shade
}
