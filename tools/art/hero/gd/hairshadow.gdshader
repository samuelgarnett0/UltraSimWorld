shader_type spatial;
// Hair drawn a second time, slid down the light, darkening only the face behind it.
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
stencil_mode read, compare_equal, 1;
uniform sampler2D scr : hint_screen_texture, filter_nearest;
uniform vec4 tint : source_color = vec4(0.93, 0.76, 0.75, 1.0);
void vertex() { vec3 o = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(-0.005, -0.012, 0.0); POSITION = PROJECTION_MATRIX * vec4(o, 1.0); }
void fragment() { ALBEDO = texture(scr, SCREEN_UV).rgb * tint.rgb; ALPHA = 1.0; }
