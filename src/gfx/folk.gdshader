shader_type spatial;
// Townspeople's heads, drawn to sit beside Aethel. UV2.x: 0 face 1 ears 2 skull 3 white 4 mouth 5 iris 6 lash 7 brow.
render_mode cull_disabled, specular_disabled;
global uniform float night;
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
		float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); em = c * vec3(0.95, 0.42, 0.34) * pow(1.0 - nv, 2.5) * 0.10;
	} else {
		vec4 t = texture(eyes, UV); if (t.a < 0.42) discard;
		if (blink > 0.5 && (part == 3.0 || part == 5.0)) discard;
		c = t.rgb;
		if (part == 5.0) { c = mix(iris.rgb * 0.20, iris.rgb * 1.30 + 0.06, t.r); c = mix(c, iris.rgb * 0.10, t.b * 0.9); c = mix(c, vec3(1.0), t.g); c *= 0.92; em = c * mix(0.06, 0.40, night); }
		else if (part == 6.0) c = mix(vec3(0.075, 0.055, 0.060), brow_col.rgb * 0.45, 0.35);
		else if (part == 7.0) c = brow_col.rgb;
		else c *= 0.94;
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.3, 0.0, 0.0)).xyz + VIEW);
	}
	ALBEDO = c; EMISSION = mix(em * mix(1.0, 0.4, night), flash.rgb, flash.a);
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? 1.0 - shade : ATTENUATION;
	if (part > 2.5) DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? mix(0.86, 0.30, shade) : ATTENUATION * 0.7) * (1.0 - flash.a);
	else {
		float nl = dot(NORMAL, LIGHT); float l = smoothstep(-0.02, 0.10, nl);
		vec3 warm = vec3(0.30, 0.07, 0.04) * smoothstep(-0.30, 0.02, nl) * (1.0 - smoothstep(0.02, 0.22, nl));
		DIFFUSE_LIGHT += (vec3(l) * mix(0.90, 1.04, smoothstep(0.2, 0.9, nl)) + warm * 0.55) * LIGHT_COLOR / PI * at * (1.0 - flash.a);
	}
}
