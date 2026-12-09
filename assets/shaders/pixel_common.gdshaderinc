// Shared by toon.gdshader (writes), pixel_post.gdshader and pixel_present.gdshader (read).
// Materials tag each pixel through ROUGHNESS, which the normal-roughness buffer keeps at 8 bits
// (the screen-space roughness limiter is off in project.godot so the tag survives):
// tag = (outline_class * 2 + (gradient_dither ? 0 : 1)) * 8 + outline_ramp, stored (tag + 0.5) / 64.
// The default roughness 1.0 decodes to OUTLINE_ACTOR without dither on the Clay ramp.

// Project shader globals (project.godot [shader_globals]), baked by tools/bake_palette_lut.gd.
global uniform sampler2D palette_lut;
global uniform sampler2D master_palette;
const int PALETTE_LUT_SIZE = 32;

const int OUTLINE_NONE = 0;
const int OUTLINE_TERRAIN = 1; // silhouette only
const int OUTLINE_PROP = 2; // silhouette + form edges
const int OUTLINE_ACTOR = 3; // silhouette + form edges, never dithered (characters, mobs, cars)

float encode_surface(int outline_class, bool gradient_dither, int ramp) {
	int code = clamp(outline_class, 0, 3) * 2 + (gradient_dither ? 0 : 1);
	return (float(code * 8 + clamp(ramp, 0, 7)) + 0.5) / 64.0;
}

// Returns the 6-bit tag: surface code = tag / 8, outline ramp = tag % 8.
int decode_surface(float roughness) {
	return clamp(int(roughness * 64.0), 0, 63);
}

// Nearest master-palette index for an sRGB color, through the baked 32^3 LUT.
int palette_index(vec3 srgb) {
	ivec3 cell = ivec3(round(clamp(srgb, 0.0, 1.0) * float(PALETTE_LUT_SIZE - 1)));
	float encoded = texelFetch(palette_lut, ivec2(cell.b * PALETTE_LUT_SIZE + cell.r, cell.g), 0).r;
	return int(round(encoded * 255.0 / 4.0));
}

// Master-palette swatch as stored (sRGB).
vec3 palette_color(int index) {
	return texelFetch(master_palette, ivec2(index % 8, index / 8), 0).rgb;
}

vec3 linear_to_srgb(vec3 color) {
	vec3 c = clamp(color, 0.0, 1.0);
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

vec3 srgb_to_linear(vec3 color) {
	return mix(color / 12.92, pow((color + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), color));
}
