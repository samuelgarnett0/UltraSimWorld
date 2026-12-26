// Shade from drifting cloud and from trees out of sight: big soft patches with smaller ones along their edges, following the light down walls.
global uniform vec3 sunward;
global uniform float drift;
float veil_at(sampler2DArray tx, vec3 p) {
	vec2 q = p.xz - sunward.xz / max(sunward.y, 0.25) * p.y;
	float a = texture(tx, vec3(q / 64.0 + vec2(drift * 0.0045, drift * 0.0018), 1.0)).g, b = texture(tx, vec3(q.yx / 11.0 + vec2(drift * 0.004, 0.3), 1.0)).b;
	return mix(0.56, 1.0, smoothstep(-0.035, 0.05, (a - 0.47) + (b - 0.5) * 0.34));
}
