shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform sampler2D palette_atlas : source_color, filter_nearest, repeat_disable;
uniform int skin_offset = 0;
uniform int skin_ramp = 7;
uniform int outfit_ramp = 0;

void fragment() {
	ivec2 swatch = ivec2(clamp(floor(UV * 8.0), vec2(0.0), vec2(7.0)));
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
	ALBEDO = texture(palette_atlas, (vec2(float(shade), float(ramp)) + 0.5) / 8.0).rgb;
}
