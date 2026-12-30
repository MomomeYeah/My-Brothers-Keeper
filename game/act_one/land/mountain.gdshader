shader_type spatial;
// The far mountains. As stone_real.gdshader, plus their own haze (a shader that sets FOG must do so everywhere). Same inputs as shared/stone.gdshader, plus a scanned surface.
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
uniform vec3 air = vec3(0.6);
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
	// seen from three sides at once and blended: picking one side drew a hard line wherever the choice changed
	vec3 an = pow(abs(n), vec3(4.0));
	an /= an.x + an.y + an.z;
	vec2 ux = vec2(lp.z, -lp.y) / size;
	vec2 uy = lp.xz / size;
	vec2 uz = vec2(lp.x, -lp.y) / size;
	vec3 c = texture(tex_c, ux).rgb * an.x + texture(tex_c, uy).rgb * an.y + texture(tex_c, uz).rgb * an.z;
	vec3 arm = texture(tex_a, ux).rgb * an.x + texture(tex_a, uy).rgb * an.y + texture(tex_a, uz).rgb * an.z;
	vec2 bx = texture(tex_n, ux).xy * 2.0 - 1.0;
	vec2 by = texture(tex_n, uy).xy * 2.0 - 1.0;
	vec2 bz = texture(tex_n, uz).xy * 2.0 - 1.0;
	float v = texture(noise, lp.xz * 0.00042 + lp.y * 0.0002).r;
	float v2 = texture(noise, lp.xz * 0.0021 + lp.y * 0.0009 + 0.4).r;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))), grey);
	c *= (0.62 + 0.75 * v) * (0.85 + 0.3 * v2) * level * mix(vec3(1.0), color * 2.0, 0.3);
	float sn = snow * smoothstep(0.35, 0.6, n.y + (v2 - 0.5) * 0.6) * smoothstep(120.0, 330.0, lp.y + v * 120.0);
	ALBEDO = mix(c, vec3(0.8, 0.83, 0.87), sn);
	vec3 nn = normalize(n + 0.6 * (vec3(0.0, bx.y, bx.x) * an.x + vec3(by.x, 0.0, -by.y) * an.y + vec3(bz.x, bz.y, 0.0) * an.z) * (1.0 - sn));
	vec3 vn = world ? nn : MODEL_NORMAL_MATRIX * nn;
	NORMAL = normalize((VIEW_MATRIX * vec4(vn, 0.0)).xyz);
	AO = arm.r;
	ROUGHNESS = arm.g;
	SPECULAR = 0.35;
	{          // haze thick in the valleys, thin at the peaks
		float far = clamp((length(VERTEX) - 1700.0) / 2200.0, 0.0, 1.0);
		FOG = vec4(air, mix(0.90, 0.42 + 0.22 * far, smoothstep(-60.0, 420.0, lp.y)));
	}
}
