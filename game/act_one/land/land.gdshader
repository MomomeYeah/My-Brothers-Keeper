shader_type spatial;
// Grass where it is flat, rock where it is steep, silt below the waterline.
// `mach` lets the machine underneath show through once the ground starts to move.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 grass : source_color = vec3(0.21, 0.29, 0.11);
uniform vec3 grass2 : source_color = vec3(0.45, 0.42, 0.19);
uniform vec3 rock : source_color = vec3(0.37, 0.35, 0.32);
uniform vec3 rock2 : source_color = vec3(0.24, 0.23, 0.22);
uniform vec3 metal : source_color = vec3(0.30, 0.31, 0.32);
uniform vec3 rust : source_color = vec3(0.36, 0.19, 0.10);
uniform vec3 silt : source_color = vec3(0.25, 0.225, 0.18);
uniform float silt_y = -1000.0;
uniform float line = 0.72;
uniform float mach = 0.0;
uniform vec3 well = vec3(0.0);                // a round hole in it: where (x, z), and how wide
varying vec3 lp;
varying vec3 wp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (wp.y < 8.0 && distance(wp.xz, well.xy) < well.z) discard;
	vec3 n = normalize(ln);
	vec3 an = abs(n);
	vec2 uv = an.y > max(an.x, an.z) ? lp.xz : (an.x > an.z ? lp.zy : lp.xy);
	float a = texture(noise, uv * 0.011).r;
	float b = texture(noise, uv * 0.07).r;
	float c = texture(noise, uv * 0.5).r;
	float g = smoothstep(line - 0.08, line + 0.08, n.y + (a - 0.5) * 0.45 + (b - 0.5) * 0.3);
	float strata = texture(noise, vec2(lp.y * 0.09 + a * 0.5, 0.3)).r;
	vec3 r = mix(rock2, rock, smoothstep(0.3, 0.7, strata * 0.6 + b * 0.4)) * (0.55 + 0.8 * c);
	vec2 bl = vec2(9.0, 6.0);
	vec2 f = (0.5 - abs(fract(uv / bl) - 0.5)) * bl;
	vec2 w = fwidth(uv) + 0.0001;
	float seam = smoothstep(0.08, 0.16 + max(w.x, w.y), min(f.x, f.y));
	vec3 m = mix(metal, rust, smoothstep(0.45, 0.7, a * 0.6 + b * 0.4)) * (0.6 + 0.7 * c) * mix(0.3, 1.0, seam);
	float show = mach * smoothstep(0.62 - mach * 0.4, 0.72 - mach * 0.4, b * 0.5 + a * 0.5 + 0.1);
	r = mix(r, m, show);
	vec3 gr = mix(grass, grass2, smoothstep(0.35, 0.7, a)) * (0.5 + 0.55 * c + 0.4 * b);
	float wet = 1.0 - smoothstep(silt_y - 0.4, silt_y + 0.5, lp.y + (b - 0.5));
	gr = mix(gr, silt * (0.55 + 0.7 * c), wet);
	ALBEDO = mix(r, gr, g);
	METALLIC = 0.45 * (1.0 - g) * show;
	ROUGHNESS = mix(mix(0.9, 0.5, show), mix(1.0, 0.62, wet * (1.0 - b)), g);
}
