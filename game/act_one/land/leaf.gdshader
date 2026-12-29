shader_type spatial;
render_mode cull_disabled;
// Leaves and grass from scanned textures on a black background: black is cut away.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float flat_only = 0.0;
uniform vec3 tint = vec3(1.0);
#include "res://act_one/land/fade.gdshaderinc"
varying flat float away;
void vertex() {
	away = distance(MODEL_MATRIX[3].xyz, eye);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.x += (1.0 - flat_only) * sin(TIME * 1.3 + wp.x * 0.4 + wp.y * 0.7) * 0.012 * length(VERTEX.xz);
}
void fragment() {
	if (gone(away, FRAGCOORD.xy)) discard;
	vec4 q = texture(tex, UV);
	vec2 w = fwidth(UV) * vec2(textureSize(tex, 0));
	if (q.a < 0.5 / sqrt(max(1.0, max(w.x, w.y)))) discard;
	vec3 c = q.rgb;
	ALBEDO = c * tint;
	EMISSION = c * flat_only;
	ALBEDO *= 1.0 - flat_only;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25 * (1.0 - flat_only);
	BACKLIGHT = c * tint * 0.6 * (1.0 - flat_only);
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
