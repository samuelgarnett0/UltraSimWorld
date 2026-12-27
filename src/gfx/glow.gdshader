shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Light lying on the ground, and (UV2.x 1) the bloom round a lamp, which always faces the camera; UV2.y is how wide it is.
global uniform float night;
global uniform float wet;
uniform float always = 0.0;
varying flat float halo;
varying float fade;
void vertex() {
	halo = step(0.5, UV2.x); vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); fade = 1.0;
	if (halo > 0.5) { float d = -v.z; fade = smoothstep(210.0, 90.0, d) * smoothstep(0.5, 2.5, d); if (UV2.x > 1.5) { vec3 f = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, UV2.x > 2.5 ? 1.0 : -1.0, 0.0)).xyz); fade *= smoothstep(0.05, 0.75, dot(f, normalize(-v.xyz))); } v.xyz += normalize(-v.xyz) * 0.25; v.xy += (UV - 0.5) * UV2.y * (1.0 + d * 0.010); }
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float d = length(q); float g = clamp(1.0 - d, 0.0, 1.0); float k = g * g * (3.0 - 2.0 * g) * 0.80;
	if (halo > 0.5) k = pow(g, 3.2) * 0.62 + smoothstep(0.16, 0.05, d) * 0.60 + (1.0 - smoothstep(0.0, 0.030, abs(q.y))) * pow(g, 2.0) * 0.16 * (1.0 + wet);
	ALBEDO = COLOR.rgb * k * max(night, always) * fade; ALPHA = 1.0;
}
