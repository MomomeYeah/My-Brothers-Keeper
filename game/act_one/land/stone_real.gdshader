shader_type spatial;
// The new look for walls, floors and timber. Same inputs as shared/stone.gdshader, plus a scanned surface.
uniform vec3 color : source_color = vec3(0.7);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_a : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D flat_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D flat_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float paved = 0.0;          // walls of rubble, but floors of flagstones
uniform float size = 3.0;
uniform float grey = 0.0;
uniform float level = 1.0;
uniform float snow = 0.0;
uniform bool world = true;
instance uniform float turn = 0.0;
varying vec3 lp;
varying vec3 ln;
void vertex() {
	lp = world ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
	ln = world ? normalize(MODEL_NORMAL_MATRIX * NORMAL) : NORMAL;
}
void fragment() {
	vec3 n = normalize(ln);
	vec3 an = abs(n);
	vec3 U;
	vec3 V;
	vec2 uv;
	if (an.y > an.x && an.y > an.z) { uv = lp.xz; U = vec3(1, 0, 0); V = vec3(0, 0, 1); }
	else if (an.x > an.z) { uv = vec2(lp.z, -lp.y); U = vec3(0, 0, 1); V = vec3(0, -1, 0); }
	else { uv = vec2(lp.x, -lp.y); U = vec3(1, 0, 0); V = vec3(0, -1, 0); }
	if (turn > 0.5) { uv = uv.yx; vec3 t = U; U = V; V = t; }
	uv /= size;
	vec3 c = texture(tex_c, uv).rgb;
	vec3 arm = texture(tex_a, uv).rgb;
	vec3 b = texture(tex_n, uv).xyz * 2.0 - 1.0;
	if (paved > 0.5 && an.y > 0.7) { c = texture(flat_c, uv).rgb * vec3(1.02, 1.0, 0.94); b = texture(flat_n, uv).xyz * 2.0 - 1.0; arm = vec3(1.0, 0.85, 0.0); }
	float v = texture(noise, uv * size * 0.02).r;
	float v2 = texture(noise, uv * size * 0.11 + 0.4).r;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))), grey);
	c *= (0.62 + 0.75 * v) * (0.85 + 0.3 * v2) * level * mix(vec3(1.0), color * 2.0, 0.3);
	float sn = snow * smoothstep(0.35, 0.6, n.y + (v2 - 0.5) * 0.6) * smoothstep(120.0, 330.0, lp.y + v * 120.0);
	ALBEDO = mix(c, vec3(0.8, 0.83, 0.87), sn);
	vec3 nn = normalize(n + (U * b.x - V * b.y) * (1.0 - sn));
	vec3 vn = world ? nn : MODEL_NORMAL_MATRIX * nn;
	NORMAL = normalize((VIEW_MATRIX * vec4(vn, 0.0)).xyz);
	AO = arm.r;
	ROUGHNESS = arm.g;
	SPECULAR = 0.35;
}
