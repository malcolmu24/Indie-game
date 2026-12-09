extends GdUnitTestSuite

const VIEWPORT_SCENE: PackedScene = preload("res://scenes/render/PixelViewport.tscn")
const TEST_WORLD: PackedScene = preload("res://scenes/render/RenderTestScene.tscn")


func _spawn() -> PixelViewport:
	var view: PixelViewport = auto_free(VIEWPORT_SCENE.instantiate()) as PixelViewport
	view.world_scene = TEST_WORLD
	add_child(view)
	return view


func test_world_renders_into_an_isolated_640x360_target() -> void:
	var view: PixelViewport = _spawn()
	assert_vector(Vector2(view.world.size)).is_equal(Vector2(640, 360))
	assert_bool(view.world.own_world_3d).is_true()
	assert_int(view.world.msaa_3d).is_equal(Viewport.MSAA_DISABLED)
	assert_int(view.world.screen_space_aa).is_equal(Viewport.SCREEN_SPACE_AA_DISABLED)
	assert_bool(view.world.use_taa).is_false()
	assert_float(view.world.scaling_3d_scale).is_equal(1.0)
	assert_int(view.content.get_child_count()).is_equal(1)


func test_presenter_is_nearest_neighbor_on_the_hud_grid() -> void:
	var view: PixelViewport = _spawn()
	assert_object(view.presenter.texture).is_same(view.world.get_texture())
	assert_int(view.presenter.texture_filter).is_equal(CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_vector(view.presenter.size).is_equal(Vector2(640, 360))
	var layer: CanvasLayer = view.presenter.get_parent() as CanvasLayer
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
	assert_array(names).contains(["palette_lut", "master_palette", "fog_max", "dither_spread"])
	assert_object(material.get_shader_parameter("palette_lut")).is_not_null()
	assert_int(material.get_shader_parameter("lut_size")).is_equal(MasterPalette.LUT_SIZE)
	var code: String = material.shader.code
	assert_str(code).contains("hint_depth_texture")
	assert_str(code).contains("hint_normal_roughness_texture")
