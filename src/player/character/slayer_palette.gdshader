shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform sampler2D palette_atlas : source_color, filter_nearest, repeat_disable;
uniform int skin_offset = 0;
uniform int head_ramp = 0;
uniform int outerwear_ramp = 0;
uniform int legs_ramp = 0;
uniform int footwear_ramp = 0;

void fragment() {
	ivec2 swatch = ivec2(clamp(floor(UV * 8.0), vec2(0.0), vec2(7.0)));
	int shade = swatch.x;
	int ramp = 0;
	switch (swatch.y) {
		case 0: ramp = 7; shade = clamp(shade + skin_offset, 0, 7); break;
		case 2: ramp = head_ramp; break;
		case 3: ramp = outerwear_ramp; break;
		case 4: ramp = legs_ramp; break;
		case 5: ramp = footwear_ramp; break;
		case 7: ramp = 2; break;
	}
	ALBEDO = texture(palette_atlas, (vec2(float(shade), float(ramp)) + 0.5) / 8.0).rgb;
}
