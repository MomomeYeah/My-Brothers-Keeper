shader_type spatial;
// Noise-tinted surface with optional block or panel seams, projected along the main axis.
uniform vec3 color : source_color = vec3(0.7);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float tile = 0.15;
uniform float rough = 0.9;
uniform float metal = 0.0;
uniform vec2 block = vec2(0.0);
uniform float seam = 0.02;
uniform float vary = 0.12;
uniform float contrast = 0.35;
uniform bool world = true;
uniform vec3 glow = vec3(0.0);
varying vec3 lp;
varying vec3 ln;
void vertex() {
	lp = world ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
	ln = world ? normalize(MODEL_NORMAL_MATRIX * NORMAL) : NORMAL;
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec3 n = abs(ln);
	vec2 uv = n.y > n.x && n.y > n.z ? lp.xz : (n.x > n.z ? lp.zy : lp.xy);
	float a = texture(noise, uv * tile).r;
	float b = texture(noise, uv * tile * 5.3 + 0.37).r;
	float k = mix(1.0, (a * 0.6 + b * 0.4) * 1.5, contrast);
	if (block.x > 0.0) {
		vec2 q = uv / block;
		q.x += 0.5 * mod(floor(q.y), 2.0);
		vec2 id = floor(q);
		vec2 f = (0.5 - abs(fract(q) - 0.5)) * block;
		vec2 w = fwidth(uv) + 0.0001;
		float edge = min(smoothstep(seam * 0.5, seam * 0.5 + w.x + seam * 0.4, f.x), smoothstep(seam * 0.5, seam * 0.5 + w.y + seam * 0.4, f.y));
		float fade = clamp(1.0 - max(w.x, w.y) / (block.y * 0.4), 0.0, 1.0);
		k *= mix(1.0, (0.45 + 0.55 * edge) * (1.0 - vary * h2(id)), fade);
	}
	ALBEDO = color * k;
	ROUGHNESS = clamp(rough + (b - 0.5) * 0.25, 0.05, 1.0);
	METALLIC = metal;
	EMISSION = glow;
}
