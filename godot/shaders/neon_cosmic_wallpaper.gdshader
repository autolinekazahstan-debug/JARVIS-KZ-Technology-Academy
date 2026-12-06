shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D background_texture : source_color, filter_linear_mipmap;
uniform float texture_aspect = 0.5625;
uniform float viewport_aspect = 0.5625;
uniform bool animate_flow = true;
uniform float flow_amount : hint_range(0.0, 0.02, 0.0005) = 0.0035;
uniform float emission_strength : hint_range(0.0, 0.5, 0.01) = 0.12;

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

	if (animate_flow) {
		float t = TIME;
		vec2 drift = vec2(
			sin(uv.y * 5.2 + t * 0.032),
			cos(uv.x * 4.3 - t * 0.025)
		) * flow_amount;
		uv += drift;
	}

	vec3 nebula = texture(background_texture, clamp(uv, vec2(0.001), vec2(0.999))).rgb;
	ALBEDO = nebula;
	EMISSION = nebula * emission_strength;
}
