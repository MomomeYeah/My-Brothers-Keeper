shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// ROUGH. Heaps of cloud: soft upright pictures that turn to face you, and thin out where they meet anything solid.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture;
uniform vec3 air = vec3(0.7);
uniform float power = 1.0;
varying float id;
void vertex() {
	id = INSTANCE_CUSTOM.x;
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), CAMERA_POSITION_WORLD - at));
	float s = length(MODEL_MATRIX[0].xyz);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + side * VERTEX.x * s + vec3(0.0, VERTEX.y * s, 0.0), 1.0)).xyz;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = texture(noise, UV * 0.55 + vec2(id * 7.3, id * 3.1) + TIME * 0.0012).r * 0.7 + texture(noise, UV * 1.9 + id * 5.0 - TIME * 0.002).r * 0.3;
	float body = smoothstep(0.05, 0.75, 1.0 - dot(p, p) + (n - 0.5) * 1.1);
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float gap = VERTEX.z - v.z / v.w;
	ALBEDO = air * mix(0.92, 1.18, smoothstep(0.7, 0.1, UV.y + (n - 0.5) * 0.6));
	ALPHA = body * power * clamp(gap / 60.0, 0.0, 1.0) * smoothstep(30.0, 160.0, -VERTEX.z);
}
