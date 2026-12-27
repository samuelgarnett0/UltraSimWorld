// Small things out of doors do not blink into view: each one grows from nothing over the last stretch of its own range.
// reach = how far off it is seen (0 = always). flat_ = 1 for what is fixed to a wall, which comes out of the wall instead.
global uniform vec3 eye_at;
uniform float reach = 0.0;
uniform float flat_ = 0.0;
vec3 grown(vec3 v, mat4 m) {
	if (reach <= 0.0) return v;
	float d = distance(m[3].xyz, eye_at); float k = smoothstep(reach, reach * 0.80, d);
	return mix(v * k, vec3(v.xy, v.z * k + 0.03 * (1.0 - k)), flat_);
}
