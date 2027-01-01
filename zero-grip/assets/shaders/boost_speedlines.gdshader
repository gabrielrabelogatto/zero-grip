shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 tint_color : source_color = vec4(0.18, 0.88, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 1.5) = 0.0;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	if (intensity <= 0.005) {
		COLOR = vec4(0.0);
	} else {
		vec2 centered = UV - vec2(0.5);
		float dist = length(centered);
		float angle = atan(centered.y, centered.x);

		// Quantized high-speed radial rays around screen perimeter
		float sector = floor((angle + 3.14159265) / 6.2831853 * 110.0);
		float t_step = floor(TIME * 26.0);
		float rnd = hash11(sector * 17.3 + t_step * 0.73);
		float ray_mask = smoothstep(0.66, 0.96, rnd);

		// Radial streak length modulated by intensity
		float inner_edge = mix(0.46, 0.28, clamp(intensity, 0.0, 1.0));
		float radial_fade = smoothstep(inner_edge, 0.72, dist);
		float streaks = ray_mask * radial_fade * (0.45 + 0.55 * sin(dist * 24.0 - TIME * 42.0));

		// Subtle edge plasma vignette
		float vignette = smoothstep(0.42, 0.86, dist) * 0.26;
		float alpha = (streaks * 0.52 + vignette) * clamp(intensity, 0.0, 1.2);

		vec3 col = mix(tint_color.rgb, vec3(1.0), streaks * 0.55);
		COLOR = vec4(col, clamp(alpha, 0.0, 0.75));
	}
}
