shader_type canvas_item;
render_mode unshaded;

float mist_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	vec4 seeds = vec4(dot(cell, vec2(127.1, 311.7))) + vec4(0.0, 127.1, 311.7, 438.8);
	vec4 corners = fract(sin(seeds) * 43758.5453);
	return mix(mix(corners.x, corners.y, blend.x), mix(corners.z, corners.w, blend.x), blend.y);
}

void fragment() {
	vec2 point = UV * vec2(4.0, 7.0);
	float drift = TIME * 0.40;
	float large_clouds = mist_noise(point + vec2(-drift, drift * 0.16));
	float fine_clouds = mist_noise(point * 2.3 + vec2(drift * 0.57, -drift * 0.31));
	float clouds = smoothstep(0.22, 0.72, large_clouds * 0.72 + fine_clouds * 0.28);
	float density = clouds * (0.30 + 0.48 * smoothstep(0.10, 0.85, UV.y));
	vec2 inset = min(UV, 1.0 - UV);
	float edge_fade = smoothstep(0.0, 0.04, min(inset.x, inset.y));
	COLOR = vec4(vec3(0.56, 0.62, 0.84), clamp(density * edge_fade, 0.0, 0.78));
}
