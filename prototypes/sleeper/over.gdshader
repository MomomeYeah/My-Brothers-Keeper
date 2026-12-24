shader_type spatial;
// Overgrown machine: grass where it is flat, plated metal where it is steep.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 grass : source_color = vec3(0.21, 0.30, 0.10);
uniform vec3 grass2 : source_color = vec3(0.42, 0.42, 0.17);
uniform vec3 metal : source_color = vec3(0.30, 0.31, 0.32);
uniform vec3 rust : source_color = vec3(0.36, 0.19, 0.10);
uniform float scale = 1.0;
uniform float line = 0.68;
varying vec3 lp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; }
void fragment() {
	vec3 n = normalize(ln);
	vec3 p = lp / scale;
	vec3 an = abs(n);
	vec2 uv = an.y > max(an.x, an.z) ? p.xz : (an.x > an.z ? p.zy : p.xy);
	float a = texture(noise, uv * 0.017).r;
	float b = texture(noise, uv * 0.11).r;
	float c = texture(noise, uv * 0.6).r;
	float g = smoothstep(line - 0.08, line + 0.08, n.y + (a - 0.5) * 0.5 + (b - 0.5) * 0.25);
	vec2 bl = vec2(6.0, 4.0);
	vec2 f = (0.5 - abs(fract(uv / bl) - 0.5)) * bl;
	vec2 w = fwidth(uv) + 0.0001;
	float seam = smoothstep(0.05, 0.1 + max(w.x, w.y), min(f.x, f.y));
	vec3 m = mix(metal, rust, smoothstep(0.45, 0.7, a * 0.6 + b * 0.4)) * (0.6 + 0.7 * c) * mix(0.35, 1.0, seam);
	vec3 gr = mix(grass, grass2, smoothstep(0.35, 0.7, a)) * (0.55 + 0.9 * c * b * 1.6);
	ALBEDO = mix(m, gr, g);
	METALLIC = 0.45 * (1.0 - g);
	ROUGHNESS = mix(0.55, 1.0, g);
}
