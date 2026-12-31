shader_type spatial;
// Trees on the far hills: a round crown, lit from above, in the same air as the hill it stands on.
render_mode cull_back, shadows_disabled, specular_disabled;
uniform vec4 haze : source_color = vec4(0.78, 0.87, 0.92, 0.5);
void vertex() { float d = distance(MODEL_MATRIX[3].xz, CAMERA_POSITION_WORLD.xz); VERTEX *= smoothstep(300.0, 345.0, d); }
void fragment() { ALBEDO = pow(COLOR.rgb, vec3(2.2)); ROUGHNESS = 1.0; FOG = vec4(haze.rgb, haze.a * mix(0.55, 1.12, smoothstep(220.0, 1300.0, -VERTEX.z))); }
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.34, 1.0, smoothstep(0.05, 0.35, dot(NORMAL, LIGHT))) * ATTENUATION; }
