shader_type spatial;
// Machinery: what is behind the brain's blocks and along the walls of the skull. One mesh, with its cogs turned here.
// COLOR: the metal. COLOR.a below 0.5 glows. UV: the middle of the cog a point is on. UV2.x: how fast that one turns, and which way. UV2.y: how big it is.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float spin = 0.0;
uniform float lit = 1.0;
varying vec3 lp;
varying vec2 on;
varying vec3 ln;
void vertex() {
	lp = VERTEX; on = VERTEX.xz - UV; ln = NORMAL;
	float a = spin * UV2.x; mat2 r = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	if (UV2.y > 0.0) { VERTEX.xz = r * on + UV; NORMAL.xz = r * NORMAL.xz; }
}
void fragment() {
	float a = texture(noise, lp.xz * 0.013 + lp.y * 0.02).r;
	float b = texture(noise, lp.xz * 0.11).r;
	vec3 c = COLOR.rgb * (0.45 + 1.0 * b);
	c = mix(c, vec3(0.10, 0.038, 0.016), smoothstep(0.52, 0.72, a) * 0.55);                  // rust
	float flat_ = smoothstep(0.8, 0.95, abs(ln.y));
	if (UV2.y > 0.0) {                                                                       // five openings in a cog, and a polished rim
		float r = length(on) / UV2.y;
		float q = abs(fract(atan(on.y, on.x) / 6.28318 * 5.0) - 0.5);
		float hole = smoothstep(0.40, 0.42, r) * (1.0 - smoothstep(0.70, 0.72, r)) * (1.0 - smoothstep(0.33, 0.35, q)) * flat_;
		c = mix(c, vec3(0.004), hole);
		c *= 1.0 + 0.7 * smoothstep(0.80, 0.83, r) * flat_;
	}
	ALBEDO = c; METALLIC = 0.55; ROUGHNESS = 0.42 + 0.3 * b;
	EMISSION = COLOR.a < 0.5 ? COLOR.rgb * 2.2 * lit * (0.8 + 0.2 * sin(TIME * 4.0 - length(lp.xz) * 0.3)) : vec3(0.0);
}
