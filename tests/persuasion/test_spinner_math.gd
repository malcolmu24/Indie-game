extends GdUnitTestSuite

const LEONA: PersuasionConfig = preload("res://data/factions/leona_persuasion.tres")


func test_reputation_changes_section_width() -> void:
	assert_int(SpinnerMath.target_bins(LEONA, 20)).is_equal(2000)
	assert_int(SpinnerMath.target_bins(LEONA, 60)).is_equal(4400)
	assert_float(SpinnerMath.section_degrees(2000)).is_equal_approx(72.0, 0.0001)


func test_clamps() -> void:
	assert_int(SpinnerMath.target_bins(LEONA, 0)).is_equal(1500)
	assert_int(SpinnerMath.target_bins(LEONA, 200)).is_equal(8000)


func test_draw_and_landing_agree_at_sector_boundary() -> void:
	var threshold: int = SpinnerMath.target_bins(LEONA, 20)
	var boundary: float = SpinnerMath.section_degrees(threshold)
	assert_bool(SpinnerMath.succeeds(threshold - 1, threshold)).is_true()
	assert_bool(SpinnerMath.succeeds(threshold, threshold)).is_false()
	assert_float(SpinnerMath.landed_degrees(threshold - 1)).is_less(boundary)
	assert_float(SpinnerMath.landed_degrees(threshold)).is_greater(boundary)
