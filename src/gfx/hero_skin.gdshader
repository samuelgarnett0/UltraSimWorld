shader_type spatial;
// Aethel's face, neck and hands. CUSTOM0.x: 0 painted face, 1 neck, 2 hand.
render_mode cull_back, specular_disabled;
global uniform float night;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 skin : source_color = vec4(0.965, 0.835, 0.735, 1.0);
uniform vec3 sh3 = vec3(0.0);
uniform float y0 = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float part;
varying float ao;
varying vec3 wpos;
void vertex() { part = CUSTOM0.x; ao = CUSTOM0.y; }
void fragment() {
	wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 c = part < 0.5 ? texture(tex, UV).rgb : skin.rgb;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = c; ROUGHNESS = 1.0; AO = mix(0.62, 1.0, smoothstep(0.25, 0.85, ao)); AO_LIGHT_AFFECT = 0.0;
	vec3 e = c * vec3(0.95, 0.42, 0.34) * pow(1.0 - nv, 2.5) * 0.10 * ao;
	EMISSION = mix(e * mix(1.0, 0.4, night), flash.rgb, flash.a);
}
void light() {
	float at = ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) { float h = wpos.y - y0; at = 1.0 - mix(mix(sh3.x, sh3.y, clamp(h / 0.95, 0.0, 1.0)), sh3.z, clamp((h - 0.95) / 0.75, 0.0, 1.0)); }
	float nl = dot(NORMAL, LIGHT) - (1.0 - ao) * (part < 0.5 ? 1.15 : 0.85);
	float l = smoothstep(-0.02, 0.10, nl);
	vec3 warm = vec3(0.30, 0.07, 0.04) * smoothstep(-0.30, 0.02, nl) * (1.0 - smoothstep(0.02, 0.22, nl)); // light bleeding through skin at the edge of shade
	DIFFUSE_LIGHT += (vec3(l) * mix(0.90, 1.04, smoothstep(0.2, 0.9, nl)) + warm * 0.55) * LIGHT_COLOR / PI * at * (1.0 - flash.a);
}
