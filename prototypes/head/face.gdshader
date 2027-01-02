shader_type spatial;
// The head and the body: turf where it is flat, iron plate where it is steep or COLOR.r says so, glass for the eyes (COLOR.g),
// a worn path (COLOR.b), and the channel the light runs along. Everything is worked out from where a place is on its own part, so it moves with it.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 grass : source_color = vec3(0.23, 0.31, 0.12);
uniform vec3 grass2 : source_color = vec3(0.47, 0.45, 0.2);
uniform vec3 metal : source_color = vec3(0.34, 0.35, 0.37);
uniform vec3 rust : source_color = vec3(0.30, 0.20, 0.14);
uniform float size = 1.0;
uniform float line = 0.72;
uniform float eye = 0.0;
instance uniform float half_way = 0.0;                 // 1 where the channel runs only from the middle towards +z
instance uniform float on = 0.0;                       // light in the channel
instance uniform float channel = 0.0;                  // whether there is one
varying vec3 lp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; }
void fragment() {
	vec3 n = normalize(ln);
	vec3 p = lp / size;
	vec3 an = abs(n);
	vec2 uv = an.y > max(an.x, an.z) ? p.xz : (an.x > an.z ? p.zy : p.xy);
	float a = texture(noise, uv * 0.009).r;
	float b = texture(noise, uv * 0.07).r;
	float c = texture(noise, uv * 0.5).r;
	float g = smoothstep(line - 0.08, line + 0.08, n.y + (a - 0.5) * 0.4 + (b - 0.5) * 0.3) * (1.0 - smoothstep(0.35, 0.65, COLOR.r + (b - 0.5) * 0.5));
	vec2 bl = vec2(16.0, 13.0);
	vec2 q = uv / bl;
	q.x += 0.37 * floor(q.y);
	float one = fract(sin(dot(floor(q), vec2(12.99, 78.23))) * 43758.5);        // each plate a little different
	vec2 f = (0.5 - abs(fract(q) - 0.5)) * bl;
	vec2 w = fwidth(uv) + 0.0001;
	float far = clamp(1.0 - max(w.x, w.y) / 2.5, 0.0, 1.0);
	float seam = mix(1.0, smoothstep(0.06, 0.12 + max(w.x, w.y), min(f.x, f.y)), far) * (0.82 + 0.3 * one);
	vec3 m = mix(metal, rust, smoothstep(0.45, 0.8, a * 0.5 + b * 0.5)) * (0.6 + 0.7 * c) * mix(0.35, 1.0, seam);
	vec3 gr = mix(grass, grass2, smoothstep(0.35, 0.65, a * 0.6 + b * 0.4)) * (0.65 + 0.6 * c);
	gr = mix(gr, vec3(0.36, 0.3, 0.21) * (0.6 + 0.7 * c), smoothstep(0.35, 0.7, COLOR.b + (c - 0.5) * 0.4));
	vec3 col = mix(m, gr, g);
	float glass = smoothstep(0.42, 0.58, COLOR.g);
	col = mix(col, vec3(0.015, 0.03, 0.045), glass);
	float side = abs(lp.x);
	float soft = min(w.x, 1.0);                        // capped: land seen edge-on would otherwise glow along its crest
	float ch = channel * step(-0.5, mix(1.0, lp.z, half_way));
	float bed = ch * (1.0 - smoothstep(2.3, 2.6 + soft, side));
	float core = ch * (1.0 - smoothstep(0.9, 1.3 + soft, side));
	col = mix(col, vec3(0.07, 0.07, 0.075), bed);
	ALBEDO = col;
	METALLIC = mix(0.5 * (1.0 - g), 0.2, glass);
	ROUGHNESS = mix(mix(0.55, 1.0, g), 0.12, max(glass, core * 0.5));
	float run = 0.75 + 0.35 * sin(lp.z * 0.35 + TIME * 5.0);
	vec3 amber = vec3(1.0, 0.56, 0.16);
	EMISSION = amber * core * (0.03 + on * 1.1 * run) + amber * (bed - core) * on * 0.25
		+ glass * vec3(0.55, 0.88, 1.0) * eye * (2.0 + 1.2 * texture(noise, lp.xz * 0.02 + TIME * 0.03).r);
}
