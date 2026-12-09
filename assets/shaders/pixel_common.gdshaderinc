// Shared by toon.gdshader (writes) and pixel_post.gdshader (reads).
// Materials tag each pixel through ROUGHNESS, which the normal-roughness buffer keeps at 8 bits.
// Surface code = outline_class * 2 + (gradient_dither ? 0 : 1), stored as (code + 0.5) / 8.
// The default roughness 1.0 decodes to OUTLINE_ACTOR without dither.

const int OUTLINE_NONE = 0;
const int OUTLINE_TERRAIN = 1; // silhouette only
const int OUTLINE_PROP = 2; // silhouette + form edges
const int OUTLINE_ACTOR = 3; // silhouette + form edges, never dithered (characters, mobs, cars)

float encode_surface(int outline_class, bool gradient_dither) {
	int code = clamp(outline_class, 0, 3) * 2 + (gradient_dither ? 0 : 1);
	return (float(code) + 0.5) / 8.0;
}

int decode_surface(float roughness) {
	return clamp(int(roughness * 8.0), 0, 7);
}

vec3 linear_to_srgb(vec3 color) {
	vec3 c = clamp(color, 0.0, 1.0);
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

vec3 srgb_to_linear(vec3 color) {
	return mix(color / 12.92, pow((color + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), color));
}
