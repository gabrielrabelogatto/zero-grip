shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 boost_color : source_color = vec4(0.15, 0.88, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(0.92, 0.99, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 2.5) = 1.0;
uniform float flow_speed : hint_range(1.0, 30.0) = 14.0;

varying vec3 local_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i + vec2(0.0, 0.0)), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	local_pos = VERTEX;
	float along = clamp(VERTEX.z / 0.85, 0.0, 1.0);
	float flutter = sin(TIME * 38.0 + VERTEX.z * 18.0 + VERTEX.x * 12.0) * 0.018 * along * intensity;
	VERTEX.x += flutter;
	VERTEX.y += cos(TIME * 34.0 + VERTEX.z * 16.0) * 0.014 * along * intensity;
}

void fragment() {
	float along = clamp(abs(local_pos.z) / 0.85, 0.0, 1.0);
	float n1 = noise(vec2(local_pos.x * 9.0, local_pos.z * 7.5 - TIME * flow_speed));
	float n2 = noise(vec2(local_pos.y * 14.0, local_pos.z * 13.0 - TIME * flow_speed * 1.45));
	float plasma = n1 * 0.65 + n2 * 0.35;

	float fresnel = pow(clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 1.35);
	float tip_fade = smoothstep(1.0, 0.12, along);
	float mach_wave = 0.78 + 0.22 * sin(along * 22.0 - TIME * flow_speed * 1.6);

	float core_mask = smoothstep(0.42, 0.92, fresnel * (1.0 - along * 0.55) + plasma * 0.25);
	vec3 col = mix(boost_color.rgb, core_color.rgb, core_mask);

	float alpha = tip_fade * (0.45 + 0.55 * plasma) * mach_wave * (0.35 + 0.65 * fresnel) * clamp(intensity, 0.0, 1.5);
	ALBEDO = col * (1.8 + intensity * 1.4);
	ALPHA = clamp(alpha, 0.0, 0.95);
}
