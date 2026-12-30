shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.58, 0.84, 0.96, 1.0);
uniform vec4 frost_color : source_color = vec4(0.88, 0.96, 1.0, 1.0);
uniform float base_roughness : hint_range(0.02, 0.6) = 0.08;
uniform float metallic_amount : hint_range(0.0, 0.6) = 0.16;
uniform float scratch_scale : hint_range(1.0, 40.0) = 12.0;
uniform float scratch_strength : hint_range(0.0, 0.4) = 0.16;
uniform float fresnel_power : hint_range(1.0, 6.0) = 3.2;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_w = world_pos.xz * 0.08;
	float streaks_a = sin((uv_w.x * scratch_scale + uv_w.y * 2.5) * 3.14159) * 0.5 + 0.5;
	float streaks_b = sin((uv_w.y * scratch_scale * 0.8 - uv_w.x * 1.7) * 3.14159) * 0.5 + 0.5;
	float grain = hash21(floor(world_pos.xz * 3.5));
	float frost_mask = clamp((streaks_a * streaks_b) * 0.75 + grain * 0.25, 0.0, 1.0);

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, fresnel_power);

	vec3 col = mix(base_color.rgb, frost_color.rgb, frost_mask * scratch_strength + fresnel * 0.35);
	ALBEDO = col;
	METALLIC = metallic_amount;
	ROUGHNESS = clamp(base_roughness + frost_mask * scratch_strength * 0.5, 0.03, 0.85);
	SPECULAR = 0.85;
}
