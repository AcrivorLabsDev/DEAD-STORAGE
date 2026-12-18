shader_type canvas_item;

uniform float brightness = 1.0;

void fragment() {
	vec2 center = vec2(UV.x < 0.5 ? 0.31 : 0.69, 0.5);
	vec2 distance_to_center = abs(UV - center);
	float symbol = step(distance_to_center.x * 8.0 + distance_to_center.y, 0.31);
	float grey = 0.018 + symbol * (UV.x < 0.5 ? 0.022 : 0.28);
	COLOR = vec4(vec3(clamp(grey * brightness, 0.0, 1.0)), 1.0);
}
