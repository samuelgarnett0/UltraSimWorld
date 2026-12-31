shader_type spatial;
// A hood: the coat's own cloth outside with its piping and drawn folds, deep dark lining inside. Shape: hood.gd
render_mode cull_disabled, specular_disabled;
#include "res://src/gfx/people.gdshaderinc"
uniform vec4 base : source_color = vec4(0.2, 0.25, 0.35, 1.0);
uniform vec4 trim : source_color = vec4(0.2, 0.75, 0.82, 1.0); // the piping, the same as the rest of the coat
uniform vec3 sh3 = vec3(0.0);
varying vec3 mn; varying float inn;
void vertex() { mn = NORMAL; }
float pen(float d, float w) { float a = fwidth(d) + 1e-5; return 1.0 - smoothstep(w, w + a, abs(d)); }
float stroke(float t, float a, float b) { return t < a || t > b ? 0.0 : sin((t - a) / (b - a) * 3.14159); } // thin at both ends
void fragment() {
	float x = abs(UV.x), y = UV.y, an = UV2.y, z = UV2.x, u = y - 1.640;
	vec3 n = NORMAL; vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz, vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, K = key_dir(vw);
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); bool lining = !FRONT_FACING, pipe = COLOR.a < 0.5; vec3 c = base.rgb;
	float sx = mix(mix(0.064, 0.056, smoothstep(-0.150, -0.06, u)), 0.047, smoothstep(0.02, 0.13, u)); float lie = sqrt(max(1.0 - mn.x * mn.x, 0.12)); // from the front edge, over the top and down to the shoulder seams
	float d = (x - sx) / lie; float on = u > 0.095 || z > 0.03 ? 1.0 : 0.0; float seam = pen(d, 0.0027) * on; float by = pen(d, 0.0042) * on;
	float t = clamp((an - 1.0) / 2.14, 0.0, 1.0); // from by the cheek round to the middle of the back
	float l1 = -0.055 - 0.045 * t + 0.012 * sin(t * 4.2), l2 = -0.108 - 0.014 * t + 0.006 * sin(t * 8.0), l3 = 0.030 - 0.12 * t;
	float ink = max(max(pen(u - l1, 0.0015 * stroke(t, 0.10, 0.86)) * step(0.01, stroke(t, 0.10, 0.86)), pen(u - l2, 0.0013 * stroke(t, 0.02, 0.62)) * step(0.01, stroke(t, 0.02, 0.62))), pen(u - l3, 0.0012 * stroke(t, 0.10, 0.42)) * step(0.01, stroke(t, 0.10, 0.42)));
	ink = max(ink, pen(y - 1.4705 - 0.019 * exp(-pow((an - 1.6) / 0.6, 2.0)), 0.0010)); ink = max(ink, by * 0.8);
	float e = fwidth(u) + 0.0004; // flat shade under the folds, with a hard edge
	float sh = smoothstep(e, -e, u - l1) * smoothstep(-e, e, u - l1 + 0.030 * stroke(t, 0.06, 0.90)); sh = max(sh, smoothstep(e, -e, u + 0.118 + 0.010 * sin(t * 9.0)) * 0.8); sh = max(sh, smoothstep(e, -e, u - l3) * smoothstep(-e, e, u - l3 + 0.022 * stroke(t, 0.08, 0.45)));
	inn = lining ? 1.0 : 0.0;
	if (lining) ALBEDO = pipe ? trim.rgb * 0.62 : base.rgb * mix(vec3(0.30, 0.31, 0.42), vec3(0.11, 0.12, 0.18), smoothstep(-0.085, 0.045, z));
	else if (pipe) { ALBEDO = cloth_tone(trim.rgb, form(dot(wn, K) * 0.5 + 0.5, 0.42, 0.5)); }
	else {
		float f = form(dot(wn, K) * 0.5 + 0.5, 0.5, 0.7); c = mix(c, c * vec3(0.36, 0.37, 0.46), clamp(ink, 0.0, 1.0)); c = mix(c, trim.rgb, seam);
		ALBEDO = cloth_tone(c, f * (1.0 - sh * 0.85)) * mix(1.0, 0.86, sh); EMISSION = rim(c, wn, K, nv, 1.0) * 0.4 * mix(1.0, 0.35, night);
	}
	ROUGHNESS = 1.0; AO = 1.0; AO_LIGHT_AFFECT = 0.0;
}
void light() {
	float at = LIGHT_IS_DIRECTIONAL ? (1.0 - sh3.z) * mix(0.72, 1.0, smoothstep(-0.55, 0.35, dot(NORMAL, LIGHT))) : ATTENUATION * smoothstep(-0.30, 0.55, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (LIGHT_IS_DIRECTIONAL ? SUN_SHARE : 1.0) * (inn > 0.5 ? 0.35 : 1.0);
}
