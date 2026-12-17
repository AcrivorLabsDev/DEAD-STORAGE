shader_type spatial;
render_mode vertex_lighting, diffuse_lambert, specular_disabled, cull_disabled;

#define PSX_CUTOUT
#define PSX_MANUAL_CULL
#include "psx_surface.gdshaderinc"
