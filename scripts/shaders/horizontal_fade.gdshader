shader_type canvas_item;

uniform float fade_start : hint_range(0.0, 1.0) = 0.0;
uniform float fade_end : hint_range(0.0, 1.0) = 0.55;

void fragment() {
	float mask = smoothstep(fade_start, fade_end, UV.x);
	COLOR.a *= mask;
}
