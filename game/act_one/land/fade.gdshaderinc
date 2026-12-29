// One version of a plant hands over to the next speck by speck, using the same distance for both,
// so nothing ever vanishes or appears at once.
uniform vec3 eye = vec3(0.0);
uniform vec2 lod = vec2(0.0, 1e7);          // drawn between these two distances
float hand(vec2 p) { return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
bool gone(float d, vec2 p) {
	float h = hand(p);
	float into = lod.x > 0.0 ? smoothstep(lod.x * 0.8, lod.x, d) : 1.0;
	float out_of = smoothstep(lod.y * 0.8, lod.y, d);
	return h >= into || h < out_of;
}
