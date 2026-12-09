extends GdUnitTestSuite

const TEXEL: float = 11.25 / 360.0


func _view_basis() -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(-30.0), deg_to_rad(45.0), 0.0))


func test_snap_lands_on_the_screen_plane_texel_grid() -> void:
	var view: Basis = _view_basis()
	var snapped: Vector3 = PixelCamera.snap_to_texel_grid(Vector3(3.217, 1.05, -2.4), view, TEXEL)
	var local: Vector3 = view.inverse() * snapped
	assert_float(fposmod(local.x / TEXEL + 0.5, 1.0) - 0.5).is_equal_approx(0.0, 0.0001)
	assert_float(fposmod(local.y / TEXEL + 0.5, 1.0) - 0.5).is_equal_approx(0.0, 0.0001)


func test_snap_keeps_depth_and_moves_less_than_half_a_texel_per_axis() -> void:
	var view: Basis = _view_basis()
	var desired: Vector3 = Vector3(-7.31, 4.2, 9.06)
	var offset: Vector3 = (
		view.inverse() * (PixelCamera.snap_to_texel_grid(desired, view, TEXEL) - desired)
	)
	assert_float(offset.z).is_equal_approx(0.0, 0.0001)
	assert_float(absf(offset.x)).is_less_equal(TEXEL * 0.5 + 0.00001)
	assert_float(absf(offset.y)).is_less_equal(TEXEL * 0.5 + 0.00001)


func test_camera_follows_in_simulation_and_snaps_only_the_render_position() -> void:
	var target: Node3D = auto_free(Node3D.new()) as Node3D
	add_child(target)
	var camera: PixelCamera = auto_free(PixelCamera.new()) as PixelCamera
	camera.size = 11.25
	camera.rotation = Vector3(deg_to_rad(-30.0), deg_to_rad(45.0), 0.0)
	camera.target = target
	camera.follow_rate = 0.0
	add_child(camera)
	target.global_position = Vector3(0.013, 0.0, 0.0)
	camera._process(0.016)
	assert_vector(target.global_position).is_equal(Vector3(0.013, 0.0, 0.0))
	var expected: Vector3 = target.global_position + camera.global_basis.z * camera.follow_distance
	assert_vector(camera.desired_position).is_equal_approx(expected, Vector3.ONE * 0.0001)
	assert_vector(camera.global_position).is_equal_approx(
		PixelCamera.snap_to_texel_grid(expected, camera.global_basis, camera.texel_size()),
		Vector3.ONE * 0.0001
	)
	assert_float(absf(camera.texel_residual.x)).is_less_equal(0.5001)
