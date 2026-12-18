shader_type spatial;
render_mode unshaded, wireframe, cull_disabled, depth_test_disabled, shadows_disabled;

void fragment() {
	ALBEDO = vec3(0.12, 0.91, 1.0);
	ALPHA = 0.68;
}
