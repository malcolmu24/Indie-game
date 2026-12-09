// Full-screen post-process for the 640x360 world SubViewport. Order per docs/art-tech-spec.md:
// depth fog -> 1px colored depth/normal outlines -> 4x4 Bayer dither (gradient/fog masks only)
// -> 64-color master palette LUT.
// Lives on a 2x2 QuadMesh under the camera. It reads the opaque pass, so world VFX should use
// opaque or alpha-scissor materials to be quantized.
shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;

#include "res://assets/shaders/pixel_common.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, filter_nearest;
// Baked by tools/bake_palette_lut.gd from MasterPalette. Raw (non-color) data.
uniform sampler2D palette_lut : filter_nearest;
uniform sampler2D master_palette : filter_nearest;
uniform int lut_size = 32;

uniform bool outlines_enabled = true;
// World units a neighbor must be farther than this pixel for a silhouette edge.
uniform float depth_threshold : hint_range(0.0, 10.0) = 0.3;
// Neighbor normals with a dot product below this make a form edge.
uniform float normal_threshold : hint_range(-1.0, 1.0) = 0.7;

uniform bool dither_enabled = true;
uniform float dither_spread : hint_range(0.0, 0.5) = 0.08;

// Depth fog in the low-res stack so fogged pixels can be dither-masked. sRGB color.
uniform vec3 fog_color = vec3(0.106, 0.133, 0.188);
uniform float fog_start = 18.0;
uniform float fog_end = 40.0;
uniform float fog_max : hint_range(0.0, 1.0) = 0.0;

// 0 final, 1 view depth, 2 surface code, 3 outline mask, 4 dither mask.
uniform int debug_view : hint_range(0, 4) = 0;

const int BAYER_4X4[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
const ivec2 NEIGHBORS[4] = ivec2[](ivec2(-1, 0), ivec2(0, -1), ivec2(1, 0), ivec2(0, 1));

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float raw_depth(ivec2 pixel, ivec2 size) {
	return texelFetch(depth_texture, clamp(pixel, ivec2(0), size - 1), 0).r;
}

float view_depth(float depth, ivec2 pixel, ivec2 size, mat4 inv_projection) {
	vec2 ndc = (vec2(pixel) + 0.5) / vec2(size) * 2.0 - 1.0;
	vec4 view = inv_projection * vec4(ndc, depth, 1.0);
	return -view.z / view.w;
}

vec4 normal_roughness(ivec2 pixel, ivec2 size) {
	vec4 packed = texelFetch(normal_roughness_texture, clamp(pixel, ivec2(0), size - 1), 0);
	// Godot 4.7 Forward+ stores material roughness unpacked in the alpha channel.
	return vec4(normalize(packed.xyz * 2.0 - 1.0), packed.w);
}

int palette_index(vec3 srgb) {
	ivec3 cell = ivec3(round(clamp(srgb, 0.0, 1.0) * float(lut_size - 1)));
	float encoded = texelFetch(palette_lut, ivec2(cell.b * lut_size + cell.r, cell.g), 0).r;
	return int(round(encoded * 255.0 / 4.0));
}

void fragment() {
	ivec2 pixel = ivec2(FRAGCOORD.xy);
	ivec2 size = textureSize(screen_texture, 0);
	vec3 srgb = linear_to_srgb(texelFetch(screen_texture, pixel, 0).rgb);

	float depth_raw = raw_depth(pixel, size);
	bool sky = depth_raw <= 0.0;
	float depth = view_depth(depth_raw, pixel, size, INV_PROJECTION_MATRIX);
	vec4 surface = normal_roughness(pixel, size);
	int code = sky ? 2 : decode_surface(surface.w);
	int outline_class = code / 2;
	bool gradient_mask = !sky && (code % 2) == 0;

	float fog = 0.0;
	if (!sky && fog_max > 0.0) {
		fog = clamp((depth - fog_start) / max(fog_end - fog_start, 0.001), 0.0, 1.0) * fog_max;
		srgb = mix(srgb, fog_color, fog);
	}

	bool edge = false;
	if (outlines_enabled && !sky && outline_class > OUTLINE_NONE) {
		for (int i = 0; i < 4; i++) {
			ivec2 neighbor = pixel + NEIGHBORS[i];
			float neighbor_raw = raw_depth(neighbor, size);
			// This pixel owns a silhouette edge when it is the nearer side.
			if (neighbor_raw <= 0.0
					|| view_depth(neighbor_raw, neighbor, size, INV_PROJECTION_MATRIX) - depth
							> depth_threshold) {
				edge = true;
			}
			// Form edges only look left and up so each crease is one pixel wide.
			if (outline_class >= OUTLINE_PROP && i < 2 && neighbor_raw > 0.0) {
				vec3 neighbor_normal = normal_roughness(neighbor, size).xyz;
				float neighbor_depth =
						view_depth(neighbor_raw, neighbor, size, INV_PROJECTION_MATRIX);
				if (abs(neighbor_depth - depth) <= depth_threshold
						&& dot(surface.xyz, neighbor_normal) < normal_threshold) {
					edge = true;
				}
			}
		}
	}

	bool dither_mask = !edge && (gradient_mask || (fog > 0.0 && outline_class != OUTLINE_ACTOR));
	int index;
	if (edge) {
		int owner = palette_index(srgb);
		index = owner - owner % 8;
	} else {
		if (dither_enabled && dither_mask) {
			float threshold = (float(BAYER_4X4[(pixel.y % 4) * 4 + pixel.x % 4]) + 0.5) / 16.0;
			srgb += (threshold - 0.5) * dither_spread;
		}
		index = palette_index(srgb);
	}
	vec3 color = srgb_to_linear(texelFetch(master_palette, ivec2(index % 8, index / 8), 0).rgb);
	if (debug_view == 1) {
		color = vec3(fract(depth / 10.0));
	} else if (debug_view == 2) {
		color = vec3(float(code) / 7.0);
	} else if (debug_view == 3) {
		color = vec3(edge ? 1.0 : 0.0);
	} else if (debug_view == 4) {
		color = vec3(dither_mask ? 1.0 : 0.0);
	}
	ALBEDO = color;
}
