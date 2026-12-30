shader_type spatial;
// Aethel's face, neck and hands. CUSTOM0.x: 0 painted face, 1 neck, 2 hand.
render_mode cull_back, specular_disabled;
stencil_mode write, compare_always, 1; // so his outlines can have an ink of their own, see ink_skin.gdshader
#include "res://src/gfx/people.gdshaderinc"
#include "res://src/gfx/second_face.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 skin : source_color = vec4(0.985, 0.895, 0.800, 1.0);
uniform vec3 sh3 = vec3(0.0);
uniform float y0 = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
uniform sampler2D fringe : filter_linear, repeat_disable; // the shade of whatever haircut he has, see tools/art/hero/cutpack.py
uniform sampler2D shade_map : filter_linear, repeat_disable; // see tools/art/hero/faceshade.py
uniform sampler2D stubble : filter_linear_mipmap, repeat_disable; // R how thick it grows, G drawn hairs (tools/art/hero/beards.py)
uniform float growth = 0.0; // 0 shaved, 1 a week without a razor
uniform vec4 hairc : source_color = vec4(0.205, 0.230, 0.315, 1.0);
uniform vec3 hf = vec3(0.0, 0.0, -1.0); // which way the face points, and his right
uniform vec3 hr = vec3(1.0, 0.0, 0.0);
uniform sampler2D makeup : filter_linear_mipmap, repeat_disable, hint_default_transparent; // R lips, G lids, B blush, A freckles upside down (tools/art/hero/girl.py)
uniform vec4 lips : source_color = vec4(0.0); // how strong is in the last number
uniform vec4 lids : source_color = vec4(0.0);
uniform vec4 rouge : source_color = vec4(0.0);
uniform float freckles = 0.0;
uniform vec4 varnish : source_color = vec4(0.0);
uniform float second = 0.0; // 1: the second face, drawn by tools/art/hero/face_b.py
varying flat float part;
varying float ao;
varying float deep; // the neck: how far inside the jaw's shadow
varying vec4 nk; // the neck proper: where on it this is, and 1
varying vec3 wpos;
void vertex() { nk = vec4(UV, UV2.x, CUSTOM0.w); part = CUSTOM0.x; ao = CUSTOM0.y; deep = CUSTOM0.z;
	if (second > 0.5 && CUSTOM0.x < 0.5) { // nose, lips and cheeks a little further forward, as in that drawing
		vec2 a = second_face(UV); VERTEX += normalize((inverse(MODEL_MATRIX) * vec4(hf, 0.0)).xyz) * a.x + normalize((inverse(MODEL_MATRIX) * vec4(cross(hr, hf), 0.0)).xyz) * a.y;
	}
}
void fragment() {
	wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; if (part > 1.5 && in_pocket(wpos)) discard;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 K = key_dir(vw); vec3 c = skin.rgb; float k, e, dk = 1.0;
	if (part < 0.5) { // the face: the shape of the shade was drawn beforehand for every direction of light
		c = min(texture(tex, UV).rgb * vec3(1.055, 1.115, 1.215), vec3(1.0)); vec3 L = normalize((dot(own_key, own_key) > 0.01 ? own_key : sunward) + vw * 0.75); float az = atan(dot(L, hr), dot(L, hf)); float u = min(abs(az) / 1.5708, 1.0) * 0.74; vec3 m = texture(shade_map, UV).rgb;
		if (second > 0.5) { c = texture(tex, UV).rgb / 0.9 * skin.rgb; dk = (m.b - 0.5) * 2.0; }
		if (lips.a + lids.a + rouge.a + freckles > 0.0) { vec4 mk = texture(makeup, UV); float g = dot(c, vec3(0.3, 0.6, 0.1)); c = mix(c, c * vec3(0.74, 0.50, 0.36), (1.0 - mk.a) * freckles); c = mix(c, c * rouge.rgb, mk.b * rouge.a); c = mix(c, mix(c * lids.rgb, lids.rgb, 0.45), mk.g * lids.a); c = mix(c, lips.rgb * (0.45 + g * 0.80), mk.r * lips.a); }
		if (growth > 0.0) { vec2 st = texture(stubble, UV).rg; c = mix(c, c * mix(vec3(0.74, 0.78, 0.86), hairc.rgb * 2.2, 0.25), smoothstep(0.05, 0.95, st.r) * min(growth, 1.0) * 0.55); c = mix(c, hairc.rgb * 0.85, smoothstep(0.75 - growth * 0.55, 0.95 - growth * 0.35, st.g) * smoothstep(0.15, 0.5, st.r) * 0.80 * (1.0 - smoothstep(0.006, 0.020, fwidth(UV.x)))); }
		float side = (az > 0.0 ? m.r : m.g) - u; float fr = (texture(fringe, UV + vec2(clamp(az, -0.9, 0.9) * 0.010, 0.0)).r - 0.5) * 0.45; k = min(side, fr); e = fwidth(k) * 0.8 + 0.004;
	} else { if (second > 0.5 && part < 1.5) { dk = (deep - 0.5) * 2.0; if (nk.w > 0.99) { float az = degrees(atan(abs(nk.x), -nk.y)); dk = (-0.019 + 0.00001 * az * az + 0.085 * smoothstep(62.0, 86.0, az) + 0.15 * smoothstep(84.0, 120.0, az) - nk.z) / 0.04; } } if (part > 1.5) c = nails(c, UV, varnish); k = min(dot(wn, K) - 0.10, (ao - 0.50) * 1.4); e = fwidth(k) * 0.8 + 0.012; }
	float lit = smoothstep(-e, e, k); float ed = smoothstep(-e * 2.0 - 0.012, 0.0, k) * (1.0 - smoothstep(0.0, e * 2.0 + 0.012, k));
	ALBEDO = skin_flat(c, lit, ed * 0.55);
	if (second > 0.5) { ALBEDO = c * mix(vec3(0.80, 0.685, 0.725), vec3(1.0), lit); if (dk < 0.9) { float de = fwidth(dk) * 0.8 + 0.004; ALBEDO = mix(c * vec3(0.575, 0.405, 0.43), ALBEDO, smoothstep(-de, de, dk)); } }
	ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0;
	EMISSION = mix(rim(c, wn, K, nv, 1.0) * (part < 0.5 ? 0.20 : 0.35) * mix(1.0, 0.35, night), flash.rgb, flash.a);
}
void light() { // the drawing already holds the light and shade, so the sun only sets how bright and what colour it is
	float at = ATTENUATION * smoothstep(-0.35, 0.45, dot(NORMAL, LIGHT));
	if (LIGHT_IS_DIRECTIONAL) { float h = wpos.y - y0; at = 1.0 - mix(mix(sh3.x, sh3.y, clamp(h / 0.95, 0.0, 1.0)), sh3.z, clamp((h - 0.95) / 0.75, 0.0, 1.0)); }
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (1.0 - flash.a);
}
