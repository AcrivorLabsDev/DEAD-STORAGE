shader_type spatial;
render_mode unshaded, shadows_disabled;

void fragment() {
	vec2 edge = min(UV, 1.0 - UV);
	float border = 1.0 - smoothstep(0.018, 0.035, min(edge.x, edge.y));
	ALBEDO = vec3(0.60, 0.86, 0.77);
	ALPHA = mix(0.29, 0.78, border);
}
