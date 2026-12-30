shader_type spatial;
// The card in a shop door. Lit by the shop behind it when there is one, by the street when there is not.
render_mode cull_disabled, shadows_disabled;
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic;
instance uniform float row = 0.0;
global uniform float night;
void fragment() {
	vec3 c; float shut = step(0.5, mod(row, 2.0));
	if (UV.x > 1.5) { vec2 q = vec2(abs(UV.x - 2.5), UV.y); float d = abs(q.x - 0.46 * q.y) ; if (d > 0.022) discard; c = vec3(0.05, 0.05, 0.06); }
	else c = texture(pic, vec2(UV.x, (UV.y + row) * 0.25)).rgb;
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = c * night * mix(0.75, 0.14, shut);
}
