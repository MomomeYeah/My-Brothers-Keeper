shader_type spatial;
// The new look: scanned meadow, soil, cliff and mud, blended by slope and height. Same inputs as land.gdshader.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grass_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grass_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D soil_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D soil_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rock_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rock_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rock_a : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mud_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mud_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 metal : source_color = vec3(0.30, 0.31, 0.32);
uniform vec3 rust : source_color = vec3(0.36, 0.19, 0.10);
uniform float silt_y = -1000.0;
uniform float line = 0.74;
uniform float mach = 0.0;
uniform vec3 well = vec3(0.0);                // a round hole in it: where (x, z), and how wide
varying vec3 lp;
varying vec3 wp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 bump(sampler2D t, vec2 uv, float k) { vec3 n = texture(t, uv).xyz * 2.0 - 1.0; return vec3(n.xy * k, 1.0); }
void fragment() {
	if (wp.y < 8.0 && distance(wp.xz, well.xy) < well.z) discard;
	vec3 n = normalize(ln);
	vec3 an = pow(abs(n), vec3(3.5));
	an /= an.x + an.y + an.z;
	float a = texture(noise, lp.xz * 0.009 + lp.y * 0.004).r;
	float b = texture(noise, lp.xz * 0.05 + lp.y * 0.03).r;
	// cliff, from three sides, at two sizes so it never repeats visibly
	vec2 ux = vec2(lp.z, -lp.y) / 9.0;
	vec2 uy = lp.xz / 9.0;
	vec2 uz = vec2(lp.x, -lp.y) / 9.0;
	vec3 r = texture(rock_c, ux).rgb * an.x + texture(rock_c, uy).rgb * an.y + texture(rock_c, uz).rgb * an.z;
	vec3 r2 = texture(rock_c, ux * 0.21 + 0.3).rgb * an.x + texture(rock_c, uy * 0.21).rgb * an.y + texture(rock_c, uz * 0.21 + 0.6).rgb * an.z;
	r = r * (0.35 + r2 * 2.6);
	r = mix(vec3(dot(r, vec3(0.3, 0.6, 0.1))), r, 0.42) * vec3(0.98, 1.0, 1.0) * 1.15;
	float strata = texture(noise, vec2(lp.y * 0.05 + a * 0.4, 0.3 + lp.x * 0.001)).r;
	r *= 0.6 + 0.75 * strata;
	vec3 arm = texture(rock_a, ux).rgb * an.x + texture(rock_a, uy).rgb * an.y + texture(rock_a, uz).rgb * an.z;
	vec3 bx = bump(rock_n, ux, 1.0) + vec3(bump(rock_n, ux * 0.21 + 0.3, 1.2).xy, 0.0);
	vec3 by = bump(rock_n, uy, 1.0);
	vec3 bz = bump(rock_n, uz, 1.0) + vec3(bump(rock_n, uz * 0.21 + 0.6, 1.2).xy, 0.0);
	vec3 rn = normalize(n + vec3(0.0, bx.y, bx.x) * an.x + vec3(by.x, 0.0, -by.y) * an.y + vec3(bz.x, bz.y, 0.0) * an.z);
	// meadow over soil
	vec3 g = texture(grass_c, lp.xz / 11.0).rgb;
	vec3 g2 = texture(grass_c, lp.zx / 37.0 + 0.4).rgb;
	g = mix(g, g2, 0.45);
	g = mix(vec3(dot(g, vec3(0.3, 0.6, 0.1))), g, 0.8) * mix(vec3(0.42, 0.66, 0.40), vec3(0.72, 0.78, 0.52), smoothstep(0.35, 0.7, a));
	vec3 s = (texture(soil_c, lp.xz / 3.5).rgb * an.y + texture(soil_c, lp.zy / 3.5).rgb * an.x + texture(soil_c, lp.xy / 3.5).rgb * an.z) * 0.8;
	float bare = smoothstep(0.64, 0.76, b * 0.7 + a * 0.3 + (1.0 - n.y) * 0.5);
	g = mix(g, s, bare * 0.8);
	vec3 gn = mix(bump(grass_n, lp.xz / 11.0, 0.8), bump(soil_n, lp.xz / 3.5, 1.0), bare);
	float wet = 1.0 - smoothstep(silt_y - 0.4, silt_y + 0.5, lp.y + (b - 0.5));
	vec3 mud = texture(mud_c, lp.xz / 5.0).rgb * an.y + texture(mud_c, lp.zy / 5.0).rgb * an.x + texture(mud_c, lp.xy / 5.0).rgb * an.z;
	g = mix(g, mud * vec3(1.05, 1.0, 0.92), wet);
	gn = mix(gn, bump(mud_n, lp.xz / 5.0, 1.2 * an.y), wet);
	vec3 fn = normalize(n + vec3(gn.x, 0.0, -gn.y));
	float k = smoothstep(line - 0.07, line + 0.07, n.y + (a - 0.5) * 0.35 + (b - 0.5) * 0.25 + (r2.r - 0.3) * 0.2);
	// the machine underneath
	vec2 uv = an.y > max(an.x, an.z) ? lp.xz : (an.x > an.z ? lp.zy : lp.xy);
	vec2 bl = vec2(9.0, 6.0);
	vec2 f = (0.5 - abs(fract(uv / bl) - 0.5)) * bl;
	vec2 w = fwidth(uv) + 0.0001;
	float seam = smoothstep(0.08, 0.16 + max(w.x, w.y), min(f.x, f.y));
	vec3 m = mix(metal, rust, smoothstep(0.45, 0.7, a * 0.6 + b * 0.4)) * (0.5 + 1.2 * r2.r) * mix(0.3, 1.0, seam);
	float show = mach * smoothstep(0.62 - mach * 0.4, 0.72 - mach * 0.4, b * 0.5 + a * 0.5 + 0.1);
	r = mix(r, m, show);
	ALBEDO = mix(r, g, k);
	vec3 nn = mix(normalize(mix(rn, n, show * 0.7)), fn, k);
	NORMAL = normalize((VIEW_MATRIX * vec4(MODEL_NORMAL_MATRIX * nn, 0.0)).xyz);
	AO = mix(arm.r, 1.0, k * 0.7);
	METALLIC = 0.45 * (1.0 - k) * show;
	ROUGHNESS = mix(mix(0.92, 0.5, show), mix(0.97, 0.55, wet * (1.0 - b)), k);
	SPECULAR = 0.35;
}
