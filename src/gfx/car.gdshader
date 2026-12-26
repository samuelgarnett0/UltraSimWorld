shader_type spatial;
render_mode cull_disabled;
// Cars. One painted sheet per model (shut lines, lamps, grilles) over a flat body colour, with hard-edged reflections like a cel.
// CUSTOM0 = colour + baked shade. CUSTOM1.x: 0 shell (sheet) 1 paint 2 plain 3 bright metal 4 rubber 5 head lamp 6 tail lamp 7 plate 8 lettering 9 light bar
global uniform float night;
global uniform float wet;
uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
uniform sampler2D glyph : filter_linear_mipmap, repeat_disable;
uniform float far = 0.0; // the light version keeps its glass in this pass
uniform vec4 arch = vec4(-1.3, 1.3, 0.3, 0.37); // front axle, rear axle, axle height, arch radius
instance uniform vec4 col : source_color = vec4(0.3, 0.4, 0.5, 1.0);
instance uniform vec4 lamp = vec4(0.0); // lights on, braking, siren phase (0 off, 1 left, 2 right), plate number
varying flat float kind;
varying vec3 paint;
varying float shade;
varying vec3 wn;
varying vec3 op;
float h11(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
vec3 lin(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
void vertex() { op = VERTEX; kind = floor(CUSTOM1.x * 255.0 + 0.5); paint = lin(CUSTOM0.rgb); shade = CUSTOM0.a; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
varying float gloss;
void fragment() {
	vec3 c = paint; vec3 em = vec3(0.0); ROUGHNESS = 1.0; SPECULAR = 0.0; gloss = 0.0; float sh = shade;
	vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); float day = 1.0 - night;
	if (kind == 0.0) {
		if (abs(op.x) > 0.42) { float d = min(distance(op.zy, arch.xz), distance(op.zy, arch.yz)); if (d < arch.w) discard; }
		vec4 t = texture(sheet, UV); vec3 m = texture(mask, UV).rgb; c = mix(col.rgb, t.rgb, t.a); gloss = 1.0 - t.a;
		if (m.r > 0.5) {
			if (far < 0.5) discard;
			float s = fract(UV.x * 5.0 + UV.y * 3.0 + rv.x * 0.6); c = vec3(0.020, 0.032, 0.045) + vec3(0.10, 0.14, 0.17) * (smoothstep(0.35, 0.42, s) * smoothstep(0.72, 0.64, s) * 0.5 + fres) * mix(0.15, 1.0, day); sh = 1.0; gloss = 0.0;
		}
		if (m.g > 0.25) { em += vec3(1.0, 0.96, 0.86) * lamp.x * (0.35 + 2.4 * night) * m.g; sh = 1.0; }
		if (m.b > 0.4) { em += vec3(1.0, 0.035, 0.03) * (0.05 + lamp.x * 0.8 * night + lamp.y * 1.7); sh = 1.0; }
	} else if (kind == 1.0) { c = col.rgb; gloss = 1.0;
	} else if (kind == 3.0) { c *= mix(0.62, 1.25, smoothstep(-0.05, 0.05, rv.y)) + 0.45 * smoothstep(0.55, 0.62, rv.y) * day;
	} else if (kind == 5.0) { em += c * (0.12 + 0.9 * night) * max(lamp.x, 0.25);
	} else if (kind == 7.0) {
		float i = floor(UV.x * 7.6 - 0.05); float f = fract(UV.x * 7.6 - 0.05); float w = 0.0;
		if (i != 4.0 && i >= 0.0 && i < 8.0 && UV.y > 0.14 && UV.y < 0.88) { float q = h11(lamp.w * 7.3 + i * 13.7); float id = (i == 2.0 || i == 3.0) ? 26.0 + floor(q * 10.0) : floor(q * 26.0); w = texture(glyph, vec2((id + clamp(f, 0.03, 0.97)) / 36.0, (UV.y - 0.14) / 0.74)).r; }
		c = mix(c, vec3(0.012), smoothstep(0.35, 0.6, w)); em += c * 0.35 * night;
	} else if (kind == 8.0) { c = texture(sheet, UV).rgb;
	} else if (kind == 9.0) { float on = lamp.z < 0.5 ? 0.0 : (step(0.0, wn.x) == step(1.5, lamp.z) ? 1.0 : 0.25); c = mix(vec3(0.02, 0.08, 0.30), vec3(0.10, 0.28, 0.95), on); em += vec3(0.05, 0.22, 1.0) * on * 3.0; }
	if (gloss > 0.4) { // the sky lies along the top of every curve, the street along the bottom
		vec3 up = mix(vec3(0.62, 0.74, 0.82), vec3(0.05, 0.08, 0.16), night); float hz = smoothstep(0.02, 0.07, rv.y);
		c *= mix(0.80, 1.0, hz); c = mix(c, up, (0.10 * hz + 0.17 * smoothstep(0.60, 0.66, rv.y) + 0.34 * fres * hz) * mix(0.55, 1.0, day)); c = mix(c, c * 0.72 + up * 0.10, wet * 0.5);
	}
	c *= mix(vec3(0.40, 0.42, 0.50), vec3(1.0), smoothstep(0.10, 0.95, sh));
	if (!FRONT_FACING && kind > 6.5) NORMAL = -NORMAL;
	else if (!FRONT_FACING) { c = vec3(0.022, 0.025, 0.031); em = vec3(0.0); gloss = 0.0; NORMAL = -NORMAL; } // headlining and door cards
	ALBEDO = c; EMISSION = em;
}
void light() {
	float n = dot(NORMAL, LIGHT); float lit = smoothstep(0.0, 0.08, n) * ATTENUATION; DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * mix(0.80, 1.05, smoothstep(0.18, 0.62, n));
	if (gloss > 0.4) { float s = dot(reflect(-LIGHT, NORMAL), VIEW); SPECULAR_LIGHT += LIGHT_COLOR / PI * (smoothstep(0.965, 0.975, s) * 0.75 + smoothstep(0.86, 0.88, s) * 0.10) * ATTENUATION; }
}
