shader_type canvas_item;

uniform float brightness = 1.0;

void fragment() {
	vec4 world = texture(TEXTURE, UV);
	COLOR = vec4(clamp(world.rgb * brightness, vec3(0.0), vec3(1.0)), world.a);
}
