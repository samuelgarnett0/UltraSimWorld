shader_type spatial;
// Pen lines over the whole picture: silhouettes and hard folds, read from depth. Flat surfaces never trip it. This one is for his skin alone: warm brown lines with his second face, the same as everyone's with his first.
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode read, compare_equal, 1;
#define SKIN
#include "res://src/gfx/ink.gdshaderinc"
