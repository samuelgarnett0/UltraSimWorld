shader_type spatial;
// One shader for characters, cars and props. Vertex colour = base colour (linear).
// UV2.x = kind: 0 matte, 1 skin, 2 hair, 3 gloss, 4 lamp (glows at night), 5 always glows
render_mode cull_disabled;
#include "bedsoft.gdshaderinc"
global uniform float night;
uniform float halftone = 1.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float kind;
varying vec3 wpos;
void vertex() { vec3 v_ = VERTEX; vec3 n_ = NORMAL; soften(v_, n_); VERTEX = v_; NORMAL = n_; kind = floor(UV2.x + 0.5); wpos = VERTEX; }
void fragment() {
	vec3 c = COLOR.rgb;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ROUGHNESS = 1.0; SPECULAR = 0.0;
	if (kind == 2.0) {
		float band = smoothstep(0.62, 0.7, NORMAL.y) * (1.0 - smoothstep(0.8, 0.86, NORMAL.y));
		c += (c * 1.3 + 0.03) * band;
	} else if (kind == 3.0) {
		vec3 r = reflect(-VIEW, NORMAL);
		vec3 wr = (INV_VIEW_MATRIX * vec4(r, 0.0)).xyz;
		float sky = smoothstep(0.12, 0.2, wr.y) * 0.22 + smoothstep(0.55, 0.6, wr.y) * 0.22;
		c = mix(c, vec3(0.75, 0.86, 1.0) * mix(1.0, 0.12, night), sky * (0.5 + fres));
	}
	ALBEDO = c;
	vec3 e = c * fres * mix(0.25, 0.35, night);
	if (kind == 4.0) e += COLOR.rgb * night * 2.6;
	if (kind == 5.0) e += COLOR.rgb * 1.6;
	EMISSION = mix(e, flash.rgb, flash.a);
	if (flash.a > 0.0) ALBEDO = mix(ALBEDO, vec3(0.0), flash.a);
}
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float a = ATTENUATION;
	float px = max(3.5, VIEWPORT_SIZE.y / 200.0);
	mat2 rot = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707));
	vec2 g = fract(rot * FRAGCOORD.xy / px) - 0.5;
	float dotr = length(g);
	float lit = smoothstep(0.02, 0.06, ndl);
	float tone = clamp(1.0 - (ndl - 0.03) / 0.28, 0.0, 1.0);
	float dots = 1.0 - smoothstep(tone * 0.62 - 0.08, tone * 0.62, dotr);
	float l = lit * (1.0 - dots * 0.55 * halftone * step(0.03, ndl));
	vec3 col = LIGHT_COLOR / PI * l * a * mix(0.9, 0.32, smoothstep(0.08, 0.7, ndl)); // white linen in full sun would burn out
	if (kind == 1.0) col += LIGHT_COLOR / PI * a * vec3(0.32, 0.09, 0.06) * smoothstep(-0.25, 0.03, ndl) * (1.0 - lit);
	DIFFUSE_LIGHT += col;
	if (kind == 3.0) {
		vec3 h = normalize(LIGHT + VIEW);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * a * smoothstep(0.985, 0.99, dot(NORMAL, h)) * 0.9;
	}
}
