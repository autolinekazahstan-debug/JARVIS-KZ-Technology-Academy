shader_type sky;

uniform float animation_speed : hint_range(0.0, 0.08, 0.001) = 0.018;
uniform vec3 deep_space_color : source_color = vec3(0.003, 0.008, 0.026);
uniform vec3 blue_nebula_color : source_color = vec3(0.018, 0.075, 0.28);
uniform vec3 cyan_nebula_color : source_color = vec3(0.025, 0.28, 0.52);
uniform vec3 violet_nebula_color : source_color = vec3(0.16, 0.035, 0.25);

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 cell = floor(p);
	vec3 local = fract(p);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash31(cell + vec3(0.0, 0.0, 0.0));
	float b = hash31(cell + vec3(1.0, 0.0, 0.0));
	float c = hash31(cell + vec3(0.0, 1.0, 0.0));
	float d = hash31(cell + vec3(1.0, 1.0, 0.0));
	float e = hash31(cell + vec3(0.0, 0.0, 1.0));
	float f = hash31(cell + vec3(1.0, 0.0, 1.0));
	float g = hash31(cell + vec3(0.0, 1.0, 1.0));
	float h = hash31(cell + vec3(1.0, 1.0, 1.0));
	float low = mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
	float high = mix(mix(e, f, local.x), mix(g, h, local.x), local.y);
	return mix(low, high, local.z);
}

float fbm(vec3 p) {
	float value = 0.0;
	float amplitude = 0.52;
	for (int octave = 0; octave < 5; octave++) {
		value += noise3(p) * amplitude;
		p = p * 2.03 + vec3(13.1, 7.7, 5.9);
		amplitude *= 0.5;
	}
	return value;
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	vec2 uv = vec2(
		atan(direction.x, direction.z) / 6.2831853 + 0.5,
		asin(clamp(direction.y, -1.0, 1.0)) / 3.14159265 + 0.5
	);
	float time = TIME * animation_speed;
	vec3 domain = vec3(uv * vec2(5.4, 3.8), 0.0);
	domain.xy += vec2(time * 0.13, -time * 0.08);

	float warp_a = fbm(vec3(domain.xy * 0.72, time * 0.12));
	float warp_b = fbm(vec3(domain.yx * 0.61 + vec2(9.3, 4.1), -time * 0.09));
	vec2 warped = domain.xy + vec2(warp_a - 0.5, warp_b - 0.5) * 1.55;

	float cloud_a = fbm(vec3(warped * 1.75, time * 0.055));
	float cloud_b = fbm(vec3(warped.yx * 3.1 + vec2(3.2, 8.1), time * 0.04));
	float wisps = fbm(vec3(warped * 6.0 + vec2(-time * 0.2, time * 0.15), time * 0.025));
	float density = smoothstep(0.43, 0.72, cloud_a * 0.70 + cloud_b * 0.23 + wisps * 0.07);
	float filament = smoothstep(0.52, 0.82, cloud_b * 0.62 + wisps * 0.38);

	float color_mix = clamp(warp_a * 0.78 + warp_b * 0.22, 0.0, 1.0);
	vec3 nebula = mix(blue_nebula_color, cyan_nebula_color, color_mix);
	nebula = mix(nebula, violet_nebula_color, smoothstep(0.60, 0.94, warp_b) * 0.34);

	vec3 color = deep_space_color;
	color += nebula * density * 2.0;
	color += cyan_nebula_color * filament * density * 0.34;

	float luminous_core = pow(max(0.0, 1.0 - length((uv - vec2(0.52, 0.54)) * vec2(1.1, 1.8))), 5.0);
	color += vec3(0.014, 0.105, 0.24) * luminous_core;

	float vignette = 1.0 - smoothstep(0.22, 1.18, length((uv - 0.5) * vec2(1.0, 0.84)));
	color *= 0.74 + vignette * 0.26;
	COLOR = max(color * 1.18, vec3(0.0));
}
