extends GdUnitTestSuite


func test_palette_has_64_unique_swatches_in_8_ramps() -> void:
	var palette: PackedColorArray = MasterPalette.colors()
	assert_int(palette.size()).is_equal(64)
	assert_int(MasterPalette.RAMP_NAMES.size() * MasterPalette.RAMP_SIZE).is_equal(64)
	var unique: Dictionary[String, bool] = {}
	for color: Color in palette:
		unique[color.to_html(false)] = true
	assert_int(unique.size()).is_equal(64)
	assert_str(MasterPalette.swatch(3, 6).to_html(false)).is_equal("60aa7d")


func test_outline_color_is_step_one_of_the_same_ramp() -> void:
	assert_int(MasterPalette.outline_index(0)).is_equal(0)
	assert_int(MasterPalette.outline_index(13)).is_equal(8)
	assert_int(MasterPalette.outline_index(63)).is_equal(56)


func test_every_swatch_survives_lut_lookup() -> void:
	var palette: PackedColorArray = MasterPalette.colors()
	var lut: Image = _imported(MasterPalette.LUT_PATH)
	var cells: int = MasterPalette.LUT_SIZE - 1
	for index: int in palette.size():
		var color: Color = palette[index]
		var pixel: Vector2i = MasterPalette.lut_pixel(
			roundi(color.r * cells), roundi(color.g * cells), roundi(color.b * cells)
		)
		assert_int(MasterPalette.decode_index(lut.get_pixelv(pixel))).is_equal(index)


func test_committed_lut_matches_the_palette() -> void:
	var palette: PackedColorArray = MasterPalette.colors()
	var lut: Image = _imported(MasterPalette.LUT_PATH)
	assert_vector(Vector2(lut.get_size())).is_equal(Vector2(1024, 32))
	for b: int in range(0, MasterPalette.LUT_SIZE, 3):
		for g: int in range(0, MasterPalette.LUT_SIZE, 3):
			for r: int in range(0, MasterPalette.LUT_SIZE, 3):
				var expected: int = MasterPalette.nearest_index(
					MasterPalette.lut_cell_color(r, g, b), palette
				)
				var texel: Color = lut.get_pixelv(MasterPalette.lut_pixel(r, g, b))
				assert_int(MasterPalette.decode_index(texel)).is_equal(expected)


func test_committed_palette_texture_matches_the_palette() -> void:
	var image: Image = _imported(MasterPalette.PALETTE_PATH)
	var palette: PackedColorArray = MasterPalette.colors()
	for index: int in palette.size():
		var texel: Color = image.get_pixel(index % 8, index / 8)
		assert_str(texel.to_html(false)).is_equal(palette[index].to_html(false))


func _imported(path: String) -> Image:
	var image: Image = (load(path) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	return image


func test_quantize_keeps_swatches_and_snaps_off_palette_colors() -> void:
	var palette: PackedColorArray = MasterPalette.colors()
	var image: Image = Image.create_empty(palette.size() + 1, 1, false, Image.FORMAT_RGB8)
	for index: int in palette.size():
		image.set_pixel(index, 0, palette[index])
	image.set_pixel(palette.size(), 0, Color.html("e704e7"))
	var result: Image = MasterPalette.quantize(image)
	for index: int in palette.size():
		assert_str(result.get_pixel(index, 0).to_html(false)).is_equal(
			palette[index].to_html(false)
		)
	assert_bool(palette.has(result.get_pixel(palette.size(), 0))).is_true()
