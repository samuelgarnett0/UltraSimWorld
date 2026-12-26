shader_type spatial;
// Pen lines over the whole picture: silhouettes and hard folds, read from depth. Flat surfaces never trip it.
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode read, compare_equal, 0;
#include "res://src/gfx/ink.gdshaderinc"
