extends GdUnitTestSuite


func test_integer_scale_at_target_resolutions() -> void:
	assert_vector(PixelGridCanvas.grid_transform(Vector2i(1280, 720)).get_scale()).is_equal(
		Vector2(2, 2)
	)
	assert_vector(PixelGridCanvas.grid_transform(Vector2i(1920, 1080)).get_scale()).is_equal(
		Vector2(3, 3)
	)
	assert_vector(PixelGridCanvas.grid_transform(Vector2i(2560, 1440)).get_scale()).is_equal(
		Vector2(4, 4)
	)
	assert_vector(PixelGridCanvas.grid_transform(Vector2i(3840, 2160)).get_scale()).is_equal(
		Vector2(6, 6)
	)


func test_odd_sized_window_keeps_a_whole_pixel_origin() -> void:
	var grid: Transform2D = PixelGridCanvas.grid_transform(Vector2i(1367, 769))
	assert_vector(grid.get_scale()).is_equal(Vector2(2, 2))
	assert_vector(grid.origin).is_equal(Vector2(43, 24))
