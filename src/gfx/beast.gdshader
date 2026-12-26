shader_type spatial;
render_mode specular_disabled;
// Dogs and cats: painted coat with brushed fur, soft two-step light, a wet nose and bright eyes.
global uniform float night;
uniform sampler2DArray surf : filter_linear_mipmap, repeat_enable;
varying vec3 op;
varying float ao;
void vertex() { op = VERTEX; ao = COLOR.a; }
vec3 lin(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
void fragment() {
	vec3 c = lin(COLOR.rgb); float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); ROUGHNESS = 1.0; SPECULAR = 0.0; vec3 e = vec3(0.0);
	if (ao > 0.997) { e = c * 0.30; } // eyes and nose stay clear
	else {
		float a = texture(surf, vec3(op.zy * vec2(2.2, 7.0), 1.0)).r - 0.5, b = texture(surf, vec3(op.xz * vec2(7.0, 2.2) + 0.3, 1.0)).r - 0.5; float f = mix(a, b, smoothstep(0.4, 0.8, abs(NORMAL.y)));
		c *= 1.0 + f * 0.42; c *= mix(vec3(0.52, 0.52, 0.60), vec3(1.0), smoothstep(0.05, 0.85, ao)); e = (c * 0.7 + 0.012) * pow(1.0 - nv, 3.0) * 0.42 * ao * mix(1.0, 0.3, night);
	}
	ALBEDO = c; EMISSION = e;
}
void light() {
	float nl = dot(NORMAL, LIGHT) - (1.0 - ao) * 0.45; float aa = fwidth(nl) + 0.03; float l = smoothstep(0.05 - aa, 0.05 + aa, nl) * 0.72 + smoothstep(0.1, 0.8, nl) * 0.32;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * l;
}
