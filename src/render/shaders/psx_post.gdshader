shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;

global uniform float psx_dither_strength;
global uniform float psx_color_strength;
uniform sampler2D world_color : hint_screen_texture, filter_nearest, repeat_disable;

const int BAYER_4X4[16] = int[16](
	0, 8, 2, 10,
	12, 4, 14, 6,
	3, 11, 1, 9,
	15, 7, 13, 5
);

void vertex() {
	// Place the quad directly in the world viewport's reverse-Z clip space.
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	if (psx_color_strength == 0.0) {
		discard;
	}
	vec3 world = texture(world_color, SCREEN_UV).rgb;
	// Quantize perceptual colour steps. Quantizing linear light crushes dark detail.
	vec3 srgb = mix(world * 12.92, 1.055 * pow(max(world, vec3(0.0)),
		vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), world));
	ivec2 pixel = ivec2(FRAGCOORD.xy) % 4;
	float threshold = (float(BAYER_4X4[pixel.y * 4 + pixel.x]) + 0.5) / 16.0;
	float bias = mix(0.5, threshold, psx_dither_strength);
	vec3 rgb555 = floor(clamp(srgb, 0.0, 1.0) * 31.0 + bias) / 31.0;
	vec3 linear_rgb = mix(rgb555 / 12.92, pow((rgb555 + 0.055) / 1.055, vec3(2.4)),
		step(vec3(0.04045), rgb555));
	ALBEDO = mix(world, linear_rgb, psx_color_strength);
	ALPHA = 1.0;
}
