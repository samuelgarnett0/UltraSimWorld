// The second face, drawn by tools/art/hero/face_b.py: how far a spot of the skin moves forward (x) and up (y), by its place on the face drawing.
vec2 second_face(vec2 uv) {
	vec2 q = vec2(uv.x - 0.5, uv.y); float a = 0.0022 * smoothstep(0.53, 0.61, q.y) * smoothstep(0.90, 0.80, q.y) * smoothstep(0.26, 0.10, abs(q.x)) + 0.0018 * exp(-pow((q.y - 0.56) / 0.045, 2.0) - pow(q.x / 0.030, 2.0));
	return vec2(a, 0.00042 * step(0.7575, q.y) * smoothstep(0.780, 0.760, q.y) * smoothstep(0.085, 0.066, abs(q.x))); // and the lips meet
}
