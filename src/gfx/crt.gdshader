shader_type spatial;
render_mode unshaded, cull_back;
// an old tube: bulged glass, scan lines, a bit of bloom, colours that don't quite line up
uniform sampler2D tex : source_color, filter_linear, repeat_disable;
uniform vec2 px = vec2(224.0, 256.0);
void fragment() {
	vec2 u = UV * 2.0 - 1.0; u *= 1.0 + 0.045 * dot(u.yx, u.yx); vec2 v = u * 0.5 + 0.5;
	float inb = step(abs(u.x), 1.0) * step(abs(u.y), 1.0); vec2 q = (floor(v * px) + 0.5) / px; vec2 f = fract(v * px);
	vec3 c = vec3(texture(tex, q + vec2(0.35 / px.x, 0.0)).r, texture(tex, q).g, texture(tex, q - vec2(0.35 / px.x, 0.0)).b);
	vec3 g = texture(tex, v + vec2(1.6, 0.0) / px).rgb + texture(tex, v - vec2(1.6, 0.0) / px).rgb + texture(tex, v + vec2(0.0, 1.8) / px).rgb + texture(tex, v - vec2(0.0, 1.8) / px).rgb;
	float a = fwidth(v.y * px.y); float sl = mix(1.0, 0.74 + 0.36 * sin(f.y * 3.14159), clamp(1.4 - a * 2.0, 0.0, 1.0));
	c = c * sl * 1.08 + g * 0.085 + vec3(0.012, 0.014, 0.028); c *= 1.0 - 0.34 * pow(dot(u, u) * 0.5, 2.0);
	float sh = smoothstep(0.24, 0.0, abs(u.x * 0.6 + u.y - 0.92)) * 0.022; ALBEDO = (c + sh) * inb;
}
