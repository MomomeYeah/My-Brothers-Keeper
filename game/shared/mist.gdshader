shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 tint : source_color = vec3(0.8);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture;
uniform float scale = 0.002;
uniform float density = 1.0;
uniform float cover = 0.35;
uniform float soft = 25.0;
uniform mat4 home = mat4(1.0);          // for a world that turns: back to where this stood at first, so that the pattern stays on it
varying vec3 wp;
void vertex() { wp = (home * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(noise, wp.xz * scale + TIME * 0.004).r;
	float b = texture(noise, wp.xz * scale * 2.7 - TIME * 0.006).r;
	float n = smoothstep(cover - 0.25, cover + 0.35, a * 0.65 + b * 0.35);
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float gap = abs(v.z / v.w - VERTEX.z);
	ALBEDO = tint * (0.86 + 0.2 * a);
	ALPHA = n * density * clamp(gap / soft, 0.0, 1.0);
}
