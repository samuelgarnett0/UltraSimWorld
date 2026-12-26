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
uniform float fringe = 0.0;    // 1 when there is hair over the forehead
uniform float brow_sh = 0.44; // where its shadow starts
uniform float gape = 0.0; // how open the mouth is
uniform float blink = 0.0;    // far heads only: the near ones really close
uniform vec2 gaze = vec2(0.0);
uniform float shade = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float part;
varying vec3 pos;
void vertex() {
	part = floor(UV2.x + 0.5); pos = VERTEX;
	if (part > 2.5) {
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		if (part == 5.0) VERTEX.xy += gaze * vec2(0.006, 0.004);
		VERTEX += normalize(eye - VERTEX) * (part == 5.0 ? 0.0008 : (part == 6.0 ? 0.0016 : (part == 7.0 ? 0.0022 : 0.0)));
	}
}
void fragment() {
	vec3 c = skin.rgb; AO = 1.0; ROUGHNESS = 1.0; vec3 em = vec3(0.0); vec3 deep = c * mix(vec3(0.46, 0.24, 0.22), vec3(0.40, 0.30, 0.30), 1.0 - c.r);
	if (part < 2.5) {
		if (part < 0.5) {
			vec3 a = texture(marks, vec2(UV.x, UV.y * 0.5)).rgb, b = texture(marks, vec2(UV.x, UV.y * 0.5 + 0.5)).rgb;
			c = mix(c, c * vec3(1.02, 0.80, 0.76), a.g * 0.9);
			c = mix(c, c * vec3(0.93, 0.70, 0.66), a.b * 0.55); c = mix(c, lip.rgb, a.b * lipstick);
			c = mix(c, c * vec3(0.72, 0.50, 0.42), smoothstep(0.25, 0.6, b.b) * freckles);
			c = mix(c, mix(c * 0.72, brow_col.rgb, 0.30), b.g * stubble * 0.62);
			c = mix(c, deep, clamp(a.r * 0.85 + b.r * age * 0.62, 0.0, 1.0));
			vec2 e = vec2(abs(pos.x) - 0.0335, 0.0); 
			if (bruise > 0.0) c = mix(c, vec3(0.28, 0.10, 0.30), bruise * 0.5 * smoothstep(0.030, 0.012, length(vec2(pos.x - 0.034, (UV.y - 0.60) * 0.23))));
			if (eyeshadow > 0.0) c = mix(c, shadow_col.rgb, eyeshadow * 0.62 * smoothstep(0.026, 0.012, abs(e.x)) * smoothstep(0.485, 0.525, UV.y) * smoothstep(0.62, 0.57, UV.y));
			if (scar > 0.0) { float x = pos.x + 0.034 + (UV.y - 0.55) * 0.05; c = mix(c, c * vec3(1.02, 0.60, 0.55), scar * smoothstep(0.0016, 0.0008, abs(x)) * smoothstep(0.40, 0.42, UV.y) * smoothstep(0.70, 0.68, UV.y)); }
		} else if (part > 1.5 && buzz > 0.0) c = mix(c, hair_col.rgb, buzz);
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 K = key_dir((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float k = dot(wn, K) + (part < 0.5 ? 0.22 : 0.0);
		if (part < 0.5) { k -= smoothstep(brow_sh + 0.012, brow_sh - 0.012, UV.y - abs(pos.x) * 0.5 + 0.007 * sin(pos.x * 260.0)) * 0.8 * fringe; } // the fringe throws a soft shadow over the brow
		em = rim(c, wn, K, nv, 1.0) * 0.45 * (part < 0.5 ? smoothstep(0.034, 0.052, abs(pos.x)) : 1.0); float f = form(k, 0.02, 0.60); float lum = dot(c, vec3(0.3, 0.6, 0.1)); c = skin_tone(c, f, k, 0.02);
		if (part < 0.5) { vec3 h = normalize(K + (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float sp = pow(clamp(dot(wn, h), 0.0, 1.0), 26.0); c += (vec3(0.10, 0.075, 0.06) * (1.0 - lum) + 0.02) * smoothstep(0.25, 0.75, sp) * f * 0.55; } // a sheen that keeps deep skin rich, not flat
	} else {
		vec4 t = texture(eyes, UV); if (t.a < 0.42 || (part == 4.0 && gape < 0.04)) discard;
		if (blink > 0.5 && (part == 3.0 || part == 5.0)) discard;
		c = t.rgb;
		if (part == 5.0) { c = mix(iris.rgb * 0.20, iris.rgb * 1.30 + 0.06, t.r); c = mix(c, iris.rgb * 0.10, t.b * 0.9); c = mix(c, vec3(1.0), t.g); c *= 1.22; em = c * mix(0.08, 0.40, night); }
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
	else {
		float nl = dot(NORMAL, LIGHT); float l = smoothstep(-0.02, 0.10, nl);
		vec3 warm = vec3(0.30, 0.07, 0.04) * smoothstep(-0.30, 0.02, nl) * (1.0 - smoothstep(0.02, 0.22, nl));
		DIFFUSE_LIGHT += (vec3(l) * mix(0.90, 1.04, smoothstep(0.2, 0.9, nl)) + warm * 0.55) * LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
	}
}
