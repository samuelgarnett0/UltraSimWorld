shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Daylight through a window, lying on the floor. UV 0..1, x across.
uniform vec3 tint : source_color = vec3(1.0, 0.90, 0.70);
uniform float amt = 0.20;
void fragment() {
	vec2 p = UV; float s = 0.012 + p.y * 0.030; float e = smoothstep(0.0, s, p.x) * smoothstep(1.0, 1.0 - s, p.x) * smoothstep(0.0, s, p.y) * smoothstep(1.0, 1.0 - s * 2.0, p.y);
	float m = smoothstep(0.018, 0.018 + s, abs(p.x - 0.5)) * smoothstep(0.012, 0.012 + s, abs(p.y - 0.32)); ALBEDO = tint; ALPHA = e * m * amt * mix(1.0, 0.45, p.y);
}
