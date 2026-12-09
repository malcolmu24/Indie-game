// Presents the world SubViewport on the integer pixel grid. Re-snaps the composite to the master
// palette so alpha-blended VFX drawn after the post-process are on-palette too; pixels the
// post-process already quantized map to themselves. No dither here.
// texel_offset moves the quad in the vertex stage (fractions of a texel, whole output pixels)
// because 2D transform snapping would round a Control position to whole texels.
shader_type canvas_item;

#include "res://assets/shaders/pixel_common.gdshaderinc"

uniform bool quantize = true;
uniform vec2 texel_offset = vec2(0.0);

void vertex() {
	VERTEX += texel_offset;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	COLOR = vec4(quantize ? palette_color(palette_index(texel.rgb)) : texel.rgb, 1.0);
}
