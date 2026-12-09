// Stepped toon lighting for matte world surfaces. Pixel-painted textures are point-sampled.
shader_type spatial;
render_mode cull_back, specular_disabled;

#include "res://assets/shaders/pixel_common.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform vec2 uv_scale = vec2(1.0);
uniform int light_bands : hint_range(1, 8) = 3;
uniform vec3 emission : source_color = vec3(0.0);
// 0 none, 1 terrain (silhouette), 2 prop (silhouette + form), 3 actor (silhouette + form).
uniform int outline_class : hint_range(0, 3) = 3;
// Marks this surface as a gradient that the post-process may Bayer-dither.
uniform bool gradient_dither = false;
// Palette ramp (0-7, art-bible order) whose step-1 swatch outlines this surface; -1 takes it
// per texel from the unlit albedo, so lighting and fog never change the outline ramp.
uniform int outline_ramp : hint_range(-1, 7) = -1;
uniform bool vertical_gradient = false;
uniform vec4 gradient_bottom : source_color = vec4(1.0);
uniform vec4 gradient_top : source_color = vec4(1.0);
uniform vec2 gradient_height_range = vec2(0.0, 4.0);

varying float world_height;

void vertex() {
	world_height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	UV *= uv_scale;
}

void fragment() {
	vec3 color = albedo.rgb * texture(albedo_texture, UV).rgb;
	if (vertical_gradient) {
		float span = max(gradient_height_range.y - gradient_height_range.x, 0.001);
		float t = clamp((world_height - gradient_height_range.x) / span, 0.0, 1.0);
		color *= mix(gradient_bottom.rgb, gradient_top.rgb, t);
	}
	ALBEDO = color;
	EMISSION = emission;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	int ramp = outline_ramp >= 0 ? outline_ramp : palette_index(linear_to_srgb(color)) / 8;
	ROUGHNESS = encode_surface(outline_class, gradient_dither, ramp);
}

void light() {
	float lit = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = float(light_bands);
	DIFFUSE_LIGHT += floor(lit * bands + 0.5) / bands * LIGHT_COLOR / PI;
}
