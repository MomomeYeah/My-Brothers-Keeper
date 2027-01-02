shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A soft upright shaft of light: brightest through the middle, fading towards the top.
uniform vec3 color : source_color = vec3(1.0, 0.6, 0.2);
uniform float power = 1.0;
uniform float near = 0.0;            // fades out closer than this, so that it marks a place without getting in the way
varying float up;
void vertex() { up = 1.0 - UV.y * 2.0; }
void fragment() {
	float face = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = color * power * pow(face, 2.5) * smoothstep(1.0, 0.0, clamp(up, 0.0, 1.0))
		* (near > 0.0 ? smoothstep(near * 0.25, near, length(VERTEX)) : 1.0);
}
