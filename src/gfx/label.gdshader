shader_type spatial;
// Printed labels on things for sale (tools/art/street/labels.py). Same light as everything else, so they sit in the paint and not on top of it.
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() { vec4 t = texture(pic, UV, -0.6); if (t.a < 0.5) discard; ALBEDO = t.rgb; ROUGHNESS = 1.0; SPECULAR = 0.0; }
void light() {
	float n = dot(NORMAL, LIGHT); float lit = smoothstep(0.0, 0.10, n) * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * mix(0.86, 1.04, smoothstep(0.15, 0.75, n));
}
