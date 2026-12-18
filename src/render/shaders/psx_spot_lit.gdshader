shader_type spatial;
// Spot and omni shadow reception requires per-pixel lighting in Forward+.
render_mode diffuse_lambert, specular_disabled;

#include "psx_surface.gdshaderinc"
