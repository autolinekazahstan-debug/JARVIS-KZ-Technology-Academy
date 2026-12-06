shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D background_texture : source_color, filter_linear_mipmap;
uniform float texture_aspect = 0.5625;
uniform float viewport_aspect = 0.5625;
uniform bool animate_flow = true;
uniform float flow_amount : hint_range(0.0, 0.04, 0.0005) = 0.012;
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
		// Broad, slow-moving gas currents. No particles, dots, stars or geometric overlays.
		vec2 flow_a = vec2(
			sin(uv.y * 3.8 + t * 0.11),
			cos(uv.x * 3.1 - t * 0.085)
		) * flow_amount;
		vec2 flow_b = vec2(
			cos(uv.y * 2.2 - t * 0.065),
			sin(uv.x * 2.7 + t * 0.075)
		) * flow_amount * 0.52;
		vec3 cloud_a = texture(background_texture, clamp(uv + flow_a, vec2(0.001), vec2(0.999))).rgb;
		vec3 cloud_b = texture(background_texture, clamp(uv - flow_b, vec2(0.001), vec2(0.999))).rgb;
		nebula = mix(cloud_a, cloud_b, 0.22);
	} else {
		nebula = texture(background_texture, clamp(uv, vec2(0.001), vec2(0.999))).rgb;
	}
	ALBEDO = nebula;
	EMISSION = nebula * emission_strength;
}
