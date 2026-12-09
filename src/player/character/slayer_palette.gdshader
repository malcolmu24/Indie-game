shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform sampler2D palette_atlas : source_color, filter_nearest, repeat_disable;
uniform sampler2D asset_atlas : source_color, filter_nearest, repeat_disable;
uniform bool use_asset_atlas = false;
uniform int skin_offset = 0;
uniform int skin_ramp = 7;
uniform int outfit_ramp = 0;

vec3 palette_color(int shade, int ramp) {
	return texture(palette_atlas, (vec2(float(shade), float(ramp)) + 0.5) / 8.0).rgb;
}

vec3 authored_color(vec2 uv) {
	vec3 color = texture(asset_atlas, uv).rgb;
	ivec2 swatch = ivec2(floor(uv * 8.0));
	if (swatch.x < 4 && swatch.y == 0) {
		return palette_color(clamp(swatch.x + 3 + skin_offset, 0, 7), skin_ramp);
	}
	if (swatch.x < 4 && swatch.y >= 1 && swatch.y <= 4 && outfit_ramp != 0) {
		return palette_color(swatch.x + int(swatch.y == 2), outfit_ramp);
	}
	if (swatch.x >= 4 && swatch.x < 6 && swatch.y < 2) {
		for (int shade = 3; shade <= 6; shade++) {
			if (distance(color, palette_color(shade, 7)) < 0.01) {
				return palette_color(clamp(shade + skin_offset, 0, 7), skin_ramp);
			}
		}
	}
	return color;
}

vec3 graybox_color(vec2 uv) {
	ivec2 swatch = ivec2(clamp(floor(uv * 8.0), vec2(0.0), vec2(7.0)));
	int shade = swatch.x;
	int ramp = 0;
	if (swatch.y == 0) {
		ramp = skin_ramp;
		shade = clamp(shade + skin_offset, 0, 7);
	} else if (swatch.y >= 2 && swatch.y <= 5) {
		ramp = outfit_ramp;
	} else if (swatch.y == 7) {
		ramp = 2;
	}
	return palette_color(shade, ramp);
}

void fragment() {
	ALBEDO = use_asset_atlas ? authored_color(UV) : graybox_color(UV);
}
