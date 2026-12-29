shader_type spatial;
render_mode cull_disabled;
// Distant firs: three crossed pictures of a real one. They fold away close up, where the full tree takes over.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
#include "res://act_one/land/fade.gdshaderinc"
varying flat float away;
uniform vec3 tint = vec3(1.0);
void vertex() {
	away = distance(MODEL_MATRIX[3].xyz, eye);
	if (away < lod.x * 0.79) VERTEX = vec3(0.0, -500.0, 0.0);
	UV.y = (UV.y + floor(INSTANCE_CUSTOM.x * 2.999)) / 3.0;
	NORMAL = normalize(vec3(VERTEX.x, 1.6, VERTEX.z));
}
void fragment() {
	if (gone(away, FRAGCOORD.xy)) discard;
	vec4 c = texture(tex, UV);
	float w = max(fwidth(UV.x) * 1536.0, 1.0);
	if (c.a < 0.5 / pow(w, 0.3)) discard;          // keeps far trees from thinning out
	ALBEDO = c.rgb * tint;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	BACKLIGHT = c.rgb * tint * 0.5;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
