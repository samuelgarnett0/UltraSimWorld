shader_type spatial;
// Everybody in the distance: one drawing call for each body shape, legs moved by a table of poses, clothes coloured from a sheet with a row for each person.
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform sampler2D vat : filter_nearest, repeat_disable; // across: vertex. down: poses, then the normals for them
uniform sampler2D looks : filter_nearest, repeat_disable, source_color; // across: palette slot. down: person
uniform int frames = 12;
uniform int poses = 14; // the last two are standing about
varying flat vec3 tone;
varying flat float skin_;
varying flat float gone; // thinning out, or coming in
void vertex() {
	float cyc = fract(INSTANCE_CUSTOM.x + TIME * INSTANCE_CUSTOM.z) * float(frames); int a = int(cyc) % frames, b = (a + 1) % frames; float m = fract(cyc);
	if (INSTANCE_CUSTOM.w > 0.5) { a = frames + int(INSTANCE_CUSTOM.w > 1.5); b = a; m = 0.0; }
	VERTEX = mix(texelFetch(vat, ivec2(VERTEX_ID, a), 0).xyz, texelFetch(vat, ivec2(VERTEX_ID, b), 0).xyz, m);
	NORMAL = normalize(texelFetch(vat, ivec2(VERTEX_ID, a + poses), 0).xyz);
	gone = fract(INSTANCE_CUSTOM.w + 0.0005) * 2.5; int slot = int(UV.x + 0.5); tone = texelFetch(looks, ivec2(slot, int(INSTANCE_CUSTOM.y + 0.5)), 0).rgb; skin_ = float(slot == 9);
}
void fragment() {
	if (gone > 0.01 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < gone) discard;
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float k = dot(wn, key_dir(vw)); ALBEDO = skin_ > 0.5 ? skin_flat(min(tone * vec3(1.055, 1.10, 1.18), vec3(1.0)), smoothstep(-0.1, 0.1, k), 0.0) : cloth_tone(tone, form(k, 0.02, 0.8));
	float nv = abs(dot(NORMAL, VIEW)); ALBEDO *= mix(0.62, 1.0, smoothstep(0.10, 0.34, nv)); // the pen line round them, as near as can be seen from here
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += vec3(LIGHT_IS_DIRECTIONAL ? mix(0.72, 1.0, smoothstep(-0.55, 0.35, nl)) : mix(0.42, 0.62, smoothstep(-0.3, 0.55, nl))) * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION) * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0);
}
