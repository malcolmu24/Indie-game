extends GdUnitTestSuite

const VIEWPORT_SCENE: PackedScene = preload("res://scenes/render/PixelViewport.tscn")
const TEST_WORLD: PackedScene = preload("res://scenes/render/RenderTestScene.tscn")


func _spawn() -> PixelViewport:
	var view: PixelViewport = auto_free(VIEWPORT_SCENE.instantiate()) as PixelViewport
	view.world_scene = TEST_WORLD
	add_child(view)
	return view


func test_world_renders_a_640x360_frame_with_one_texel_overscan() -> void:
	var view: PixelViewport = _spawn()
	assert_vector(Vector2(view.world.size)).is_equal(Vector2(642, 362))
	assert_vector(view.frame.size).is_equal(Vector2(640, 360))
	assert_bool(view.frame.clip_contents).is_true()
	assert_int(view.camera.virtual_height).is_equal(362)
	assert_bool(view.world.own_world_3d).is_true()
	assert_int(view.world.msaa_3d).is_equal(Viewport.MSAA_DISABLED)
	assert_int(view.world.screen_space_aa).is_equal(Viewport.SCREEN_SPACE_AA_DISABLED)
	assert_bool(view.world.use_taa).is_false()
	assert_float(view.world.scaling_3d_scale).is_equal(1.0)
	assert_int(view.content.get_child_count()).is_equal(1)


func test_playable_scenes_render_the_chase_camera_below_the_window_ui() -> void:
	for path: String in ["res://scenes/Hub.tscn", "res://scenes/Dungeon.tscn"]:
		var level: Node = auto_free((load(path) as PackedScene).instantiate())
		add_child(level)
		var view: PixelViewport = level.get_node("%PixelViewport")
		var player: Player = level.get_node("%Player")
		var chase: Camera3D = player.get_node("CameraOrbit/Pitch/SpringArm3D/Camera3D")
		var ui: CanvasLayer = level.get_node("UI")
		assert_object(player.get_viewport()).is_same(view.world)
		assert_object(view.world.get_camera_3d()).is_same(chase)
		assert_object(view.post_process.get_parent()).is_same(chase)
		assert_object(ui.get_viewport()).is_same(get_viewport())
		assert_bool(ui.transform == (view.frame.get_parent() as CanvasLayer).transform).is_true()
		if level is Dungeon:
			var feedback: CombatFeedback = level.get_node("%CombatFeedback")
			assert_object(feedback.camera).is_same(chase)
		remove_child(level)


func test_presenter_is_nearest_neighbor_on_the_hud_grid() -> void:
	var view: PixelViewport = _spawn()
	assert_object(view.presenter.texture).is_same(view.world.get_texture())
	assert_int(view.presenter.texture_filter).is_equal(CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_vector(view.presenter.size).is_equal(Vector2(642, 362))
	var present: ShaderMaterial = view.presenter.material as ShaderMaterial
	assert_str(present.shader.resource_path).is_equal("res://assets/shaders/pixel_present.gdshader")
	var layer: CanvasLayer = view.frame.get_parent() as CanvasLayer
	assert_object(layer).is_instanceof(PixelGridCanvas)
	var window: Vector2i = Vector2i(get_viewport().get_visible_rect().size)
	assert_vector(layer.transform.get_scale()).is_equal(
		PixelGridCanvas.grid_transform(window).get_scale()
	)


func test_camera_is_fixed_angle_orthographic_with_32_texels_per_metre() -> void:
	var view: PixelViewport = _spawn()
	assert_int(view.camera.projection).is_equal(Camera3D.PROJECTION_ORTHOGONAL)
	assert_float(1.0 / view.camera.texel_size()).is_equal_approx(32.0, 0.0001)
	assert_vector(view.camera.global_basis.z).is_equal_approx(
		Vector3(0.612372, 0.5, 0.612372), Vector3.ONE * 0.001
	)


func test_post_process_reads_depth_normals_and_palette() -> void:
	var view: PixelViewport = _spawn()
	var material: ShaderMaterial = view.post_material()
	var names: Array[String] = []
	for uniform: Dictionary in material.shader.get_shader_uniform_list():
		names.append(String(uniform["name"]))
	assert_array(names).contains(["fog_max", "dither_spread", "depth_threshold"])
	# Drawn first in the transparent pass so alpha-blended VFX composite over it.
	assert_int(material.render_priority).is_equal(Material.RENDER_PRIORITY_MIN)
	for global_name: String in ["palette_lut", "master_palette"]:
		var setting: Dictionary = ProjectSettings.get_setting("shader_globals/" + global_name)
		assert_str(String(setting["type"])).is_equal("sampler2D")
	(
		assert_bool(
			ProjectSettings.get_setting(
				"rendering/anti_aliasing/screen_space_roughness_limiter/enabled"
			)
		)
		. is_false()
	)
	var code: String = material.shader.code
	assert_str(code).contains("hint_depth_texture")
	assert_str(code).contains("hint_normal_roughness_texture")


func test_presenter_offset_keeps_a_fixed_point_within_half_an_output_pixel() -> void:
	for multiplier: int in [2, 3, 4]:
		for hundredths: int in 201:
			var desired: float = hundredths / 100.0
			var snapped: float = roundf(desired)
			var offset: Vector2 = PixelViewport.presenter_offset(
				Vector2(desired - snapped, 0.0), multiplier
			)
			var shown: float = (320.0 - snapped + offset.x) * multiplier
			assert_float(absf(shown - (320.0 - desired) * multiplier)).is_less_equal(0.5001)
			var pixels: float = offset.x * multiplier
			assert_float(pixels).is_equal_approx(roundf(pixels), 0.0001)


func test_presenter_offset_is_zero_at_1x_and_follows_screen_up() -> void:
	assert_vector(PixelViewport.presenter_offset(Vector2(0.49, -0.49), 1)).is_equal(Vector2.ZERO)
	assert_vector(PixelViewport.presenter_offset(Vector2(0.25, 0.25), 2)).is_equal(
		Vector2(-0.5, 0.5)
	)


func test_presenter_moves_by_the_residual_only_when_compensating() -> void:
	var view: PixelViewport = _spawn()
	view.camera.texel_residual = Vector2(0.4, -0.3)
	view.place_presenter()
	var expected: Vector2 = PixelViewport.presenter_offset(
		view.camera.texel_residual, view.grid_multiplier()
	)
	assert_vector(view.presenter.position).is_equal(-Vector2.ONE)
	assert_vector(view.presenter_texel_offset()).is_equal(expected)
	view.residual_compensation = false
	view.place_presenter()
	assert_vector(view.presenter_texel_offset()).is_equal(Vector2.ZERO)


func test_debug_views_skip_presenter_palette_snapping() -> void:
	var view: PixelViewport = _spawn()
	var present: ShaderMaterial = view.presenter.material as ShaderMaterial
	view.place_presenter()
	assert_bool(present.get_shader_parameter("quantize")).is_true()
	view.post_material().set_shader_parameter("debug_view", 2)
	view.place_presenter()
	assert_bool(present.get_shader_parameter("quantize")).is_false()
	view.post_material().set_shader_parameter("debug_view", 0)
