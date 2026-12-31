shader_type canvas_item;

// Cheerful Fall-Guys-inspired vibrant purple/blue/yellow animated background (100% procedural, zero PNGs)
uniform vec4 color_top : source_color = vec4(0.36, 0.16, 0.88, 1.0);
uniform vec4 color_mid : source_color = vec4(0.18, 0.42, 0.96, 1.0);
uniform vec4 color_bottom : source_color = vec4(0.05, 0.72, 0.98, 1.0);
uniform vec4 stripe_color : source_color = vec4(1.0, 0.86, 0.18, 0.14);
uniform vec4 dot_color : source_color = vec4(1.0, 1.0, 1.0, 0.13);

void fragment() {
	vec2 uv = UV;

	// Smooth 3-stop vertical gradient (vivid purple -> electric blue -> bright sky cyan)
	vec3 bg = mix(color_top.rgb, color_mid.rgb, smoothstep(0.0, 0.55, uv.y));
	bg = mix(bg, color_bottom.rgb, smoothstep(0.45, 1.0, uv.y));

	// Playful animated diagonal candy stripes
	float diag = (uv.x * 1.4 + uv.y * 0.9) * 8.0 - TIME * 0.35;
	float stripe = smoothstep(0.35, 0.45, sin(diag));
	bg = mix(bg, stripe_color.rgb, stripe * stripe_color.a);

	// Floating bubbly polka-dot pattern
	vec2 aspect_uv = vec2(uv.x * 1.777, uv.y);
	vec2 grid_uv = aspect_uv * 6.5 + vec2(TIME * 0.12, -TIME * 0.18);
	vec2 cell = fract(grid_uv) - 0.5;
	float radius = 0.14 + 0.04 * sin(floor(grid_uv.x) * 2.1 + floor(grid_uv.y) * 3.7 + TIME * 1.4);
	float dot_mask = 1.0 - smoothstep(radius - 0.02, radius + 0.02, length(cell));
	bg = mix(bg, dot_color.rgb, dot_mask * dot_color.a);

	// Soft golden glow halo behind center UI
	float center_dist = length((uv - vec2(0.5, 0.42)) * vec2(1.4, 1.0));
	float halo = smoothstep(0.75, 0.0, center_dist);
	bg += vec3(0.18, 0.14, 0.03) * halo * 0.45;

	COLOR = vec4(bg, 1.0);
}
