shader_type spatial;
// Aethel's outfit in one draw. Each vertex names its material; the atlas carries seams, stitching, piping and panels.
render_mode cull_back, specular_disabled;
global uniform float night;
uniform vec4 base[16] : source_color;   // lit colour
uniform vec4 prop[16];                  // x weave scale (0 none), y weave strength, z sheen, w kind: 0 cloth 1 metal 2 glow
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 cap_a[8]; // limbs that throw shadows, world space, w radius
uniform vec4 cap_b[8]; // w: which limb's own cloth ignores it
uniform vec3 sh3 = vec3(0.0); // how much of the sun is blocked at his feet, waist and head
uniform float y0 = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
varying flat float mat;
varying flat float limb;
varying float ao;
varying vec3 wpos;
varying float spec;
varying float kind;
varying float glow;
void vertex() { mat = CUSTOM0.x; ao = CUSTOM0.y; limb = CUSTOM0.w; }
float caps(vec3 p, vec3 L) { // shadows of arms, legs and head: smooth at any distance
	float s = 1.0;
	for (int i = 0; i < 8; i++) {
		if (cap_a[i].w <= 0.0 || abs(cap_b[i].w - limb) < 0.5) continue;
		vec3 a = cap_a[i].xyz - p, ba = cap_b[i].xyz - cap_a[i].xyz;
		float baL = dot(ba, L), bb = dot(ba, ba), aL = dot(a, L), aba = dot(a, ba);
		float u = clamp((baL * aL - aba) / max(bb - baL * baL, 1e-5), 0.0, 1.0);
		vec3 c = a + ba * u; float t = dot(c, L);
		if (t < 0.0) continue;
		float soft = 0.004 + t * 0.045;
		s = min(s, smoothstep(-soft, soft, length(c - L * t) - cap_a[i].w));
	}
	return s;
}
void fragment() {
	int m = int(mat + 0.5); vec4 q = prop[m];
	wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(NORMAL); vec3 c = base[m].rgb; kind = q.w; spec = q.z; glow = kind == 2.0 ? 1.0 : 0.0;
	if (UV.x >= 0.0) { vec4 t = texture(atlas, UV); c = mix(c, t.rgb, t.a); glow = max(glow, smoothstep(0.10, 0.25, min(t.g, t.b) - t.r) * t.a); }
	if (q.x > 0.0) { // twill, faded out before it can shimmer
		vec2 uv = UV2 * q.x; float px = max(length(dFdx(uv)), length(dFdy(uv))); float k = (1.0 - smoothstep(0.15, 0.45, px)) * q.y;
		float tw = abs(fract(uv.x + uv.y * 0.6) - 0.5) * 2.0; float th = abs(fract(uv.y * 2.2 - uv.x * 0.3) - 0.5) * 2.0;
		c *= 1.0 + (tw * 0.65 + th * 0.35 - 0.5) * k;
	}
	ALBEDO = c; ROUGHNESS = 1.0; METALLIC = 0.0; NORMAL = n;
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	AO = mix(0.40, 1.0, smoothstep(0.12, 0.85, ao)) * mix(0.80, 1.04, wn.y * 0.5 + 0.5); AO_LIGHT_AFFECT = 0.0;
	float day = mix(1.0, 0.35, night);
	vec3 e = (c * 0.50 + 0.010) * pow(1.0 - nv, 3.5) * 0.55 * ao * day;
	e += c * glow * mix(0.08, 1.35, night);
	if (kind == 1.0) { vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; e += c * day * (smoothstep(-0.05, 0.02, r.y) * 0.30 + smoothstep(0.55, 0.60, r.y) * 0.45); }
	EMISSION = mix(e, flash.rgb, flash.a);
}
void light() {
	float at = ATTENUATION; float cs = 1.0;
	if (LIGHT_IS_DIRECTIONAL) { float h = wpos.y - y0; at = 1.0 - mix(mix(sh3.x, sh3.y, clamp(h / 0.95, 0.0, 1.0)), sh3.z, clamp((h - 0.95) / 0.75, 0.0, 1.0)); cs = caps(wpos, (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz); }
	float nl = dot(NORMAL, LIGHT) - (1.0 - ao) * 0.55;
	float aa = fwidth(nl) + 0.02;
	float l1 = smoothstep(0.05 - aa, 0.05 + aa, nl) * cs; // the drawn edge
	float l2 = smoothstep(0.05, 0.75, nl) * cs;           // painted roll-off inside it
	vec3 col = vec3(mix(l1, l2, 0.45) * 1.10);
	float nh = clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0);
	col += (0.8 + 0.035 / max(ALBEDO, vec3(0.02))) * spec * smoothstep(0.55, 0.95, pow(nh, kind == 1.0 ? 60.0 : 10.0)) * l1;
	DIFFUSE_LIGHT += col * LIGHT_COLOR / PI * at * (1.0 - flash.a);
}
