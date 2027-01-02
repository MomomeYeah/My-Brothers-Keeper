shader_type spatial;
// The brain: circuit boards (land = 0), and the land that has grown over them (land = 1), with the same lines showing through the turf.
// Each side of the whole cube has its own colour and one pattern across its nine tiles, so a tile out of place can be seen at once.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float land = 0.0;
uniform float wide = 0.8;                              // half the width of a line, in metres
uniform float small_ = 1.0;                            // the fine traces, which a model leaves out
uniform float eye = 0.0;
instance uniform vec2 cell = vec2(0.0);                // where the tile belongs on its side
instance uniform float side = 0.0;
instance uniform float glow = 0.5;
instance uniform float mark = 0.0;
varying vec3 lp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; }
vec3 tone(int s) {
	if (s == 0) return vec3(1.0, 0.50, 0.10);          // top: amber
	if (s == 1) return vec3(0.9, 0.9, 1.0);            // bottom: white
	if (s == 2) return vec3(0.10, 0.75, 1.0);          // south: blue
	if (s == 3) return vec3(1.0, 0.16, 0.30);          // north: red
	if (s == 4) return vec3(0.25, 1.0, 0.35);          // east: green
	return vec3(0.75, 0.25, 1.0);                      // west: violet
}
float ring(vec2 g, float r) { return abs(max(abs(g.x), abs(g.y)) - r); }
void fragment() {
	vec2 g = lp.xz + cell;
	vec2 ag = abs(g);
	vec2 w2 = fwidth(lp.xz);
	float px = min(max(w2.x, w2.y), 4.0);
	float d = min(ring(g, 19.0), min(ring(g, 52.0), ring(g, 90.0)));
	d = min(d, max(min(ag.x, ag.y), 19.0 - max(ag.x, ag.y)));                  // straight out from the middle, each way
	d = min(d, max(abs(ag.x - ag.y) * 0.707, 52.0 - ag.x));                    // and out to the corners
	float pad = length(vec2(min(abs(ag.x - 52.0), abs(ag.x - 90.0)), min(ag.y, abs(ag.y - ag.x)))) - wide * 2.6;
	d = min(d, max(pad, 0.0) + step(pad, 0.0) * 0.0);
	float eyes = 0.0;
	if (int(side + 0.5) == 0) {                            // two eyes, towards the forehead
		float e = length(vec2(ag.x - 70.0, g.y + 70.0));
		d = mix(abs(e - 24.0) * 0.7, d, step(25.5, e));
		eyes = 1.0 - smoothstep(19.5, 20.5, e);
	}
	float l = 1.0 - smoothstep(wide, wide + 0.3 + px, d);
	vec3 c = tone(int(side + 0.5));
	float a = texture(noise, g * 0.009).r;
	float b = texture(noise, g * 0.07).r;
	float n3 = texture(noise, g * 0.5).r;
	// fine traces: runs of parallel lines, changing direction from patch to patch
	vec2 q = floor(g / 7.0);
	float way = step(0.5, fract(sin(dot(q, vec2(12.99, 78.23))) * 43758.5));
	float run = abs(fract((way > 0.5 ? g.x : g.y) / 1.4) - 0.5) * 1.4;
	float busy = step(0.35, fract(sin(dot(q, vec2(39.3, 11.1))) * 24634.6));
	float fine = small_ * busy * (1.0 - smoothstep(0.10, 0.2 + px, run)) * clamp(1.0 - px / 0.9, 0.0, 1.0);
	vec2 chip = abs(fract(g / 21.0) - 0.5) * 21.0;
	float block = small_ * step(0.62, fract(sin(dot(floor(g / 21.0), vec2(7.1, 31.7))) * 9131.7)) * step(max(chip.x, chip.y), 5.0);
	vec3 board = mix(vec3(0.012, 0.03, 0.028), c * 0.10, 0.25) * (0.7 + 0.6 * b);
	board = mix(board, vec3(0.02), block);
	float flatness = smoothstep(0.62, 0.8, normalize(ln).y + (a - 0.5) * 0.4 + (b - 0.5) * 0.3) * (1.0 - smoothstep(0.35, 0.65, COLOR.r + (b - 0.5) * 0.5));
	vec3 turf = mix(vec3(0.039, 0.076, 0.009), vec3(0.190, 0.173, 0.029), smoothstep(0.35, 0.65, a * 0.6 + b * 0.4)) * (0.65 + 0.6 * n3);
	vec3 rock = mix(vec3(0.093, 0.099, 0.112), vec3(0.071, 0.029, 0.013), smoothstep(0.45, 0.8, a * 0.5 + b * 0.5)) * (0.6 + 0.7 * n3) * 0.8;
	float e2 = 35.0 - max(abs(lp.x), abs(lp.z));
	float lip = mark * (1.0 - smoothstep(wide * 0.7, wide * 0.7 + 0.4 + px, e2));
	ALBEDO = mix(mix(board, vec3(0.01, 0.02, 0.03), eyes), mix(rock, turf, flatness), land);
	ROUGHNESS = mix(0.6, 1.0, land);
	METALLIC = 0.3 * (1.0 - land);
	float worn = mix(1.0, smoothstep(0.40, 0.56, b * 0.6 + n3 * 0.4), land);     // it shows only here and there through the turf
	float beat = 0.85 + 0.15 * sin(length(g) * 0.12 - TIME * 3.0);
	EMISSION = c * (l * worn * mix(1.3, 0.8, land) + fine * 0.22 * (1.0 - land) * (1.0 - block)) * glow * beat * (1.0 - eyes)
		+ c * mark * 0.05 * (1.0 - land) + vec3(0.9, 1.0, 1.0) * lip * 0.9 + eyes * (1.0 - land) * vec3(0.55, 0.88, 1.0) * (eye * 3.0 + 0.05);
}
