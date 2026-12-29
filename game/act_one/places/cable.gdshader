shader_type spatial;
// A stranded cable: steel wires laid in a twist, with one glass strand that lights when current runs through it.
// Bent along 49 points, or left as it was made when it is wound on a spool.
uniform vec3 pts[49];
uniform vec3 sides[49];
uniform bool bent = true;
uniform float radius = 0.07;
uniform float len = 1.0;            // metres from one end to the other
uniform float lay = 0.42;           // metres for one full twist
uniform float glow = 0.0;
uniform vec3 light : source_color = vec3(1.0, 0.62, 0.26);
varying vec3 along;
varying float metres;
vec3 curve(vec3 a, vec3 b, vec3 c, vec3 d, float t) { return 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t); }
void vertex() {
	metres = UV.x * len;
	along = TANGENT;
	if (bent) {
		float u = UV.x * 48.0;
		int i = int(min(floor(u), 47.0));
		float t = u - float(i);
		vec3 a = pts[max(i - 1, 0)];
		vec3 b = pts[i];
		vec3 c = pts[i + 1];
		vec3 d = pts[min(i + 2, 48)];
		vec3 p = curve(a, b, c, d, t);
		along = normalize(curve(a, b, c, d, min(t + 0.02, 1.0)) - curve(a, b, c, d, max(t - 0.02, 0.0)));
		vec3 side = normalize(mix(sides[i], sides[i + 1], t));
		side = normalize(side - along * dot(side, along));
		vec3 other = cross(along, side);
		NORMAL = side * cos(UV.y * TAU) + other * sin(UV.y * TAU);
		VERTEX = p + NORMAL * radius;
	}
	along = normalize(mat3(MODELVIEW_MATRIX) * along);
}
void fragment() {
	float a = (UV.y + metres / lay) * 7.0;
	float f = fract(a) - 0.5;
	float w = fwidth(a);
	float near = clamp(1.3 - w * 1.6, 0.0, 1.0);          // single strands melt together with distance
	float which = mod(floor(a), 7.0);
	float lit = which < 0.5 ? 1.0 : 0.0;
	lit = mix(1.0 / 7.0, lit, near);
	float round_ = sqrt(max(0.0, 1.0 - 4.0 * f * f));
	vec3 around = normalize(cross(along, NORMAL));
	NORMAL = normalize(NORMAL + around * f * 1.7 * near);
	float dark = mix(0.7, 0.25 + 0.75 * round_, near);
	float worn = fract(sin(which * 12.99) * 43758.5);
	vec3 steel = mix(vec3(0.20, 0.19, 0.18), vec3(0.34, 0.31, 0.28), worn);
	ALBEDO = mix(steel, vec3(0.42, 0.22, 0.10), lit) * dark;
	METALLIC = 0.55 * (1.0 - lit);
	ROUGHNESS = mix(0.45, 0.25, lit);
	float beat = fract(metres * 0.22 - TIME * 0.45);
	float pulse = 0.55 + 1.3 * smoothstep(0.75, 0.97, beat) * smoothstep(1.0, 0.97, beat);
	EMISSION = light * glow * pulse * (lit * 3.2 + 0.05) * mix(1.0, 0.4 + 0.6 * round_, near);
}
