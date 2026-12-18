global uniform float psx_snap_strength;
global uniform float psx_affine_strength;
global uniform float psx_fog_strength;
global uniform vec4 psx_fog_color;
global uniform float psx_fog_start;
global uniform float psx_fog_end;
global uniform vec2 psx_snap_resolution;

uniform sampler2D albedo_texture : source_color, hint_default_white, filter_nearest, repeat_enable;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform bool use_vertex_color = false;
uniform bool vertex_color_srgb = false;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform float fog_distance_scale = 1.0;
instance uniform float snap_scale = 1.0;
#ifdef PSX_CUTOUT
uniform float alpha_cutoff = 0.5;
#elif defined(PSX_UNLIT)
uniform float alpha_cutoff = -1.0;
#endif
#ifdef PSX_MANUAL_CULL
uniform bool two_sided = false;
#endif

varying vec3 affine_uv;

vec3 srgb_to_linear(vec3 rgb) {
	return mix(rgb / 12.92, pow((rgb + 0.055) / 1.055, vec3(2.4)),
		step(vec3(0.04045), rgb));
}

void vertex() {
	UV = UV * uv_scale + uv_offset;
	if (use_vertex_color && vertex_color_srgb && !OUTPUT_IS_SRGB) {
		COLOR.rgb = srgb_to_linear(COLOR.rgb);
	}

	vec3 view_position = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 clip = PROJECTION_MATRIX * vec4(view_position, 1.0);
	// The rasterizer divides varyings by W. Multiplying by W here cancels that
	// correction when the interpolated UV is divided by the interpolated W.
	affine_uv = vec3(UV * clip.w, clip.w);

	// Align vertices to the display grid without moving depth or shadow casters.
	float snap = psx_snap_strength * snap_scale;
	if (snap > 0.0 && !IN_SHADOW_PASS && clip.w > 0.0) {
		vec2 half_grid = psx_snap_resolution * 0.5;
		vec2 screen_grid = clip.xy / clip.w * half_grid;
		clip.xy = mix(screen_grid, round(screen_grid), snap) / half_grid * clip.w;
	}
	POSITION = clip;
}

void fragment() {
#ifdef PSX_MANUAL_CULL
	if (!two_sided && !FRONT_FACING) {
		discard;
	}
#endif
	vec2 uv = mix(UV, affine_uv.xy / affine_uv.z, psx_affine_strength);
	vec4 base = texture(albedo_texture, uv) * albedo_color;
	if (use_vertex_color) {
		base *= COLOR;
	}
	// A hard cut keeps the surviving pixels in the opaque pass, along with their depth.
#ifdef PSX_CUTOUT
	if (base.a < alpha_cutoff) {
		discard;
	}
#elif defined(PSX_UNLIT)
	if (base.a < alpha_cutoff) {
		discard;
	}
#endif
	ALBEDO = base.rgb;
	SPECULAR = 0.0;
	// Compute fog at the surface so large triangles don't inherit their corners' distance.
	float fog_distance = length(VERTEX) * fog_distance_scale;
	float distance_fog = clamp((fog_distance - psx_fog_start) / (psx_fog_end - psx_fog_start), 0.0, 1.0);
	FOG = vec4(psx_fog_color.rgb, distance_fog * psx_fog_strength);
}
