shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0, 0.82, 0.25, 1.0);
void fragment() { float v = 1.0 - UV.y; float s = step(0.5, fract(UV.x * 10.0 + UV.y * 3.0 - TIME * 0.5)); ALBEDO = col.rgb; ALPHA = col.a * pow(1.0 - v, 1.6) * (0.35 + 0.45 * s); }
