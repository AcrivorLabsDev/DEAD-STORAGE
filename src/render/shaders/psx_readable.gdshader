shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_always;

uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear, repeat_enable;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform bool use_vertex_color = false;
uniform bool vertex_color_srgb = false;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform float alpha_cutoff = -1.0;
uniform bool two_sided = false;

void vertex() {
	UV = UV * uv_scale + uv_offset;
	if (use_vertex_color && vertex_color_srgb && !OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)),
			step(vec3(0.04045), COLOR.rgb));
	}
}

void fragment() {
	if (!two_sided && !FRONT_FACING) {
		discard;
	}
	vec4 base = texture(albedo_texture, UV) * albedo_color;
	if (use_vertex_color) {
		base *= COLOR;
	}
	if (alpha_cutoff >= 0.0 && base.a < alpha_cutoff) {
		discard;
	}
	ALBEDO = base.rgb;
	// The readable pass follows the colour pass and still tests against scene depth.
	ALPHA = 1.0;
}
