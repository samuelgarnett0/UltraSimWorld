shader_type canvas_item;
// Oil on canvas: the weave shows through, and thick edges catch the light.
uniform sampler2D art : filter_linear_mipmap;
void fragment() {
	vec2 e = vec2(1.0 / 768.0, 1.0 / 576.0); vec3 c = texture(art, UV).rgb; float l = dot(c, vec3(.33)); float k = dot(texture(art, UV + e * 1.5).rgb, vec3(.33));
	float weave = .5 + .25 * sin(UV.x * 900.0) + .25 * sin(UV.y * 680.0); COLOR = vec4(c * (1.0 - weave * .035) + clamp((l - k) * .35, -.05, .06), 1.0);
}
