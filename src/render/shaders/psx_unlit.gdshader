shader_type spatial;
render_mode unshaded, cull_disabled;

#define PSX_UNLIT
#define PSX_MANUAL_CULL
#include "psx_surface.gdshaderinc"
