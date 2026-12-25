shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
global uniform float night;
uniform float always = 0.0;
void fragment() { float d = length(UV - 0.5) * 2.0; float g = smoothstep(1.0, 0.0, d); ALBEDO = COLOR.rgb * g * (0.35 + 0.35 * step(0.45, g)) * max(night, always); ALPHA = 1.0; }
