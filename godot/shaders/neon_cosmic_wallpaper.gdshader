shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D background_texture : source_color, filter_linear_mipmap;
uniform float texture_aspect = 0.5625;
uniform float viewport_aspect = 0.5625;
uniform bool animate_flow = true;
uniform float flow_amount : hint_range(0.0, 0.05, 0.0005) = 0.026;
uniform float emission_strength : hint_range(0.0, 0.5, 0.01) = 0.16;

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	float source_ratio = max(texture_aspect, 0.01);
	float view_ratio = max(viewport_aspect, 0.01);

	// Cover the viewport without letterboxing or stretching the source image.
	if (view_ratio > source_ratio) {
		float crop = source_ratio / view_ratio;
		uv.y = (uv.y - 0.5) * crop + 0.5;
	} else {
		float crop = view_ratio / source_ratio;
		uv.x = (uv.x - 0.5) * crop + 0.5;
	}

	vec3 nebula;
	if (animate_flow) {
		float t = TIME;
		// Slow, clearly perceptible gas-cloud drift across three broad scales.
		// The source artwork remains intact: no procedural stars, dots or particles.
		vec2 current_a = vec2(
			sin(uv.y * 2.4 + t * 0.075),
			cos(uv.x * 2.0 - t * 0.061)
		) * flow_amount;
		vec2 current_b = vec2(
			cos(uv.y * 1.35 - t * 0.048),
			sin(uv.x * 1.7 + t * 0.054)
		) * flow_amount * 0.58;
		vec2 current_c = vec2(
			sin((uv.x + uv.y) * 1.1 + t * 0.032),
			cos((uv.x - uv.y) * 1.25 - t * 0.039)
		) * flow_amount * 0.24;
		vec2 drift = current_a + current_b + current_c;
		vec3 cloud_near = texture(background_texture, clamp(uv + drift, vec2(0.001), vec2(0.999))).rgb;
		vec3 cloud_far = texture(background_texture, clamp(uv - drift * 0.62, vec2(0.001), vec2(0.999))).rgb;
		nebula = mix(cloud_near, cloud_far, 0.24);
	} else {
		nebula = texture(background_texture, clamp(uv, vec2(0.001), vec2(0.999))).rgb;
	}
	ALBEDO = nebula;
	EMISSION = nebula * emission_strength;
}
