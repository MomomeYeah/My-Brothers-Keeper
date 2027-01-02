shader_type spatial;
// The land as a map: plain colours, so that the line of light and the ways across stand out. Sizes are in the real land's metres.
instance uniform float half_way = 0.0;
instance uniform float on = 0.0;
instance uniform float channel = 0.0;
instance uniform float mark = 0.0;                     // what you are looking at
instance uniform float stuck = 0.0;                    // can't be turned yet
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	vec3 col = mix(vec3(0.055, 0.085, 0.08), vec3(0.10, 0.035, 0.025), stuck);
	col = mix(col, col * 2.2 + 0.05, smoothstep(0.35, 0.7, COLOR.b));
	col = mix(col, vec3(0.02, 0.05, 0.08), smoothstep(0.42, 0.58, COLOR.g));
	col = mix(col, vec3(0.20, 0.42, 0.5), mark * 0.6);
	float l = channel * step(-0.5, mix(1.0, lp.z, half_way)) * (1.0 - smoothstep(4.0, 4.6, abs(lp.x)));
	float rim = channel * step(-0.5, mix(1.0, lp.z, half_way)) * (1.0 - smoothstep(6.4, 7.0, abs(lp.x)));
	col = mix(col, vec3(0.01), rim);
	ALBEDO = mix(col, mix(vec3(0.22, 0.10, 0.04), vec3(1.0, 0.56, 0.16), on), l);
	ROUGHNESS = 0.85;
	EMISSION = col * (0.35 + mark * 0.5) * (1.0 - l) + l * mix(vec3(0.10, 0.04, 0.015), vec3(1.0, 0.5, 0.12) * 1.5, on);
}
