shader_type spatial;
// Forward+ 4.8 applies shadow maps to vertex lighting from its first directional light.
render_mode vertex_lighting, diffuse_lambert, specular_disabled;

#include "psx_surface.gdshaderinc"
