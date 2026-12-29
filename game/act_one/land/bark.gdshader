shader_type spatial;
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://act_one/land/fade.gdshaderinc"
varying flat float away;
void vertex() { away = distance(MODEL_MATRIX[3].xyz, eye); }
void fragment() {
	if (gone(away, FRAGCOORD.xy)) discard;
	ALBEDO = texture(tex, UV).rgb;
	NORMAL_MAP = texture(nor, UV).xyz;
	ROUGHNESS = 0.95;
	SPECULAR = 0.3;
}
