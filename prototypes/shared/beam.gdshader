shader_type spatial;
render_mode unshaded, shadows_disabled;
// Keeps a light beam visible at any distance without looking fat up close.
uniform vec3 color : source_color = vec3(0.45, 0.9, 1.0);
uniform float width = 0.02;
void vertex() {
	vec3 axis = (MODEL_MATRIX * vec4(0.0, VERTEX.y, 0.0, 1.0)).xyz;
	vec3 out_dir = normalize((MODEL_MATRIX * vec4(VERTEX.x, 0.0, VERTEX.z, 0.0)).xyz);
	float d = distance(axis, CAMERA_POSITION_WORLD);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(axis + out_dir * (width + d * 0.0016), 1.0);
}
void fragment() { ALBEDO = color * 3.5; }
