shader_type spatial;
// The body, its arms, the mountain behind it and the trees on it. Where it is carved it is worn pale stone in great fitted pieces,
// elsewhere turf where it is flat and rock where it is steep. COLOR says which: red carved, green iron, blue cracks and hollows.
// It has its own haze, thick enough to hide all of it until the ride thins it out.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform mat4 home = mat4(1.0);              // from the world as it is now back to where it all stood before the hand moved
uniform vec3 air = vec3(0.6);
uniform float thick = 0.02;                 // haze to the metre
uniform float front = 0.0;
uniform float carved = 0.0;                 // 1 if COLOR means anything
uniform float plain = 0.0;                  // 1 for trees
uniform float iron = 0.0;
uniform float hole = 0.0;                   // 1 for the inside of the opening, which is simply black
uniform float lamp = 0.0;                   // 1 for the broken light round its edge
uniform sampler2D traces : repeat_disable, filter_linear;      // the pathways cut into the chest: metres from the nearest, and how far that place is from the opening
uniform float tracks = 0.0;                 // 1 where there are any
uniform vec3 wrist = vec3(0.0);             // for the arms: the cloud draws back along them from here
uniform float gone = 0.0;
uniform float still = 0.0;                  // 1 for the arms: what has grown on them does not change as they turn
uniform float on = 0.0;                     // how far the light has run in along them
uniform float ring = 0.0;                   // and round the edge
uniform float beat = 0.0;                   // seconds, for the pulses
uniform float inside = 0.0;                 // how far the haze has gone from in there
uniform float low = 2.5;                    // how much is lost in the cloud at its foot
uniform float shade = 1.0;
varying vec3 hp;                            // where it is, for haze and cloud
varying vec3 op;                            // where it is on the thing itself, so that its surface goes with it
varying vec3 hn;
void vertex() {
	op = VERTEX;
	hp = (home * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	hn = still > 0.5 ? NORMAL : mat3(home) * normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
const vec3 AMBER = vec3(1.0, 0.30, 0.035);
const float EVERY = 3.2;                    // seconds between pulses
const float APART = 230.0;                  // and metres
float speck(vec2 p) { return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
float tri(vec3 an, float s) { return texture(noise, op.zy * s).r * an.x + texture(noise, op.xz * s).r * an.y + texture(noise, op.xy * s).r * an.z; }
void fragment() {
	vec3 n = normalize(hn);
	vec3 an = pow(abs(n), vec3(4.0)); an /= an.x + an.y + an.z;
	float a = tri(an, 0.0021); float b = tri(an, 0.013); float c = tri(an, 0.09);
	float strata = texture(noise, vec2(op.y * 0.012 + a * 0.5, 0.3)).r;
	vec3 rock = mix(vec3(0.045, 0.042, 0.04), vec3(0.14, 0.125, 0.11), smoothstep(0.3, 0.7, strata * 0.6 + b * 0.4)) * (0.55 + 0.9 * c);
	vec3 turf = mix(vec3(0.036, 0.068, 0.012), vec3(0.15, 0.14, 0.03), smoothstep(0.35, 0.7, a)) * (0.5 + 0.55 * c + 0.4 * b);
	vec3 col = rock;
	vec3 light = vec3(0.0);
	float grown = smoothstep(0.40, 0.62, n.y + (a - 0.5) * 0.5 + (b - 0.5) * 0.35);
	float metal = iron;
	if (carved > 0.5) {
		float worn = smoothstep(0.30, 0.62, COLOR.r - 0.12 + (a - 0.5) * 1.1 + (b - 0.5) * 0.5);
		vec2 uv = (op.xy + 22.0 * (vec2(b, a) - 0.5)) / vec2(118.0, 74.0); uv.x += 0.5 * mod(floor(uv.y), 2.0);
		vec2 f = (0.5 - abs(fract(uv) - 0.5)) * vec2(118.0, 74.0);
		float seam = smoothstep(0.25, 1.0 + fwidth(op.y), min(f.x, f.y));
		float each = fract(sin(dot(floor(uv), vec2(12.99, 78.23))) * 43758.5);
		vec3 stone = mix(vec3(0.15, 0.14, 0.125), vec3(0.27, 0.255, 0.225), 0.35 * each + 0.65 * b) * (0.62 + 0.6 * c) * mix(0.5, 1.0, seam);
		stone = mix(stone, vec3(0.15, 0.075, 0.04), 0.45 * smoothstep(0.52, 0.72, texture(noise, vec2(op.x * 0.03, op.y * 0.003)).r));      // rust that has run down it
		col = mix(col, stone, worn);
		float soil = smoothstep(0.25, 0.8, COLOR.b + (b - 0.5) * 0.9);
		grown = max(grown * (1.0 - 0.75 * worn), soil * 0.9);
		metal = max(metal, smoothstep(0.35, 0.6, COLOR.g + (b - 0.5) * 0.3));
	}
	col = mix(col, turf, grown * (1.0 - metal));
	if (tracks > 0.5 && op.z < 1080.0) {
		vec2 q = texture(traces, UV).rg;
		float bare = (1.0 - 0.9 * smoothstep(0.35, 0.8, grown)) * smoothstep(0.30, 0.42, b + 0.25 * (1.0 - q.g / 500.0));      // the land has grown over it in places
		bare *= smoothstep(0.12, 0.55, -n.z);                      // and where the stone turns away they would smear
		float soft = max(fwidth(q.r), 0.5);
		col *= mix(1.0, 0.22, smoothstep(2.6, 0.8, q.r) * bare);
		float start = mix(760.0, -60.0, on);
		float lit = smoothstep(start, start + 50.0, q.g);
		float p = fract(q.g / APART + beat / EVERY);               // it is 0 where a pulse has just got to, and grows behind it
		float pulse = exp(-p * 5.0) + smoothstep(0.93, 1.0, p);
		float first = lit * exp(-max(q.g - start, 0.0) / 70.0) * (1.0 - smoothstep(0.9, 1.0, on));
		float much = lit * (0.09 + 2.0 * pulse) + 1.3 * first;
		light = AMBER * much * bare * (smoothstep(soft, -soft, q.r) * 1.9 + 0.09 * exp(-max(q.r, 0.0) / 3.5));
	}
	vec3 rust = mix(vec3(0.035, 0.036, 0.04), vec3(0.15, 0.06, 0.028), smoothstep(0.42, 0.62, b * 0.7 + c * 0.3)) * (0.6 + 0.8 * c);
	col = mix(col, rust, metal);
	ALBEDO = mix(col, vec3(0.016, 0.032, 0.012) * (0.6 + 0.9 * c), plain) * shade;
	ROUGHNESS = mix(0.95, 0.6, metal); SPECULAR = 0.2 * shade;
	if (lamp > 0.5) light = AMBER * smoothstep(0.0, 0.15, ring * 1.2 - (1.0 - op.y / 460.0)) * (0.55 + 2.1 * exp(-fract(beat / EVERY) * 4.0));      // from the top down, and brighter as each pulse gets there
	if (hole > 0.5) { ALBEDO = vec3(0.0); SPECULAR = 0.0; }
	ALBEDO *= 1.0 - 0.9 * min(light.r, 1.0);
	EMISSION = light;
	float tau = length(VERTEX) * thick + 0.75 * smoothstep(800.0, 930.0, hp.y + (a - 0.5) * 160.0) + 3.6 * smoothstep(1180.0, 1540.0, hp.y + (a - 0.5) * 200.0) + 9.0 * gone * gone * smoothstep(0.0, 260.0, distance(hp, wrist)) + low * smoothstep(60.0, -60.0, hp.y);
	float seen = exp(-tau);
	if (seen * 12.0 < speck(FRAGCOORD.xy) + 0.02) discard;            // hazed right over, it is not there at all, so it leaves no shape against the sky
	FOG = vec4(air * (1.0 - inside * hole), (1.0 - seen) * (1.0 - 0.8 * min(light.r, 1.0)));      // light carries through it
}
