shader_type spatial;
render_mode cull_disabled;
varying float h;
varying float r;
void vertex() {
	h = UV.y;
	r = INSTANCE_CUSTOM.x;
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float s = sin(TIME * 1.6 + wp.x * 0.15 + wp.z * 0.2) * 0.12 + sin(TIME * 3.7 + wp.x * 0.7) * 0.04;
	VERTEX.x += s * h * h;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	ALBEDO = mix(vec3(0.05, 0.09, 0.025), mix(vec3(0.22, 0.32, 0.09), vec3(0.45, 0.42, 0.16), r), h);
	ROUGHNESS = 1.0;
	BACKLIGHT = vec3(0.12, 0.15, 0.04) * h;
}
