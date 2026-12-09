extends GdUnitTestSuite

const RIG_SCENE := preload("res://src/player/character/modular_character.tscn")


func test_default_outfit_uses_one_rig_and_fits_the_art_budget() -> void:
	var rig := _add_rig()
	var skeleton: Skeleton3D = rig.get_node("Skeleton3D")
	var shared_skin: Skin = rig.get_node("Skeleton3D/Base/face").skin
	var triangles := 0
	var bounds := AABB()
	for group: Node3D in [rig.get_node("Skeleton3D/Base"), rig.get_node("Skeleton3D/Outfit")]:
		for part: MeshInstance3D in group.get_children():
			if not part.visible:
				continue
			assert_object(part.get_node(part.skeleton)).is_same(skeleton)
			assert_object(part.skin).is_same(shared_skin)
			var arrays := part.mesh.surface_get_arrays(0)
			assert_int(arrays[Mesh.ARRAY_BONES].size()).is_greater(0)
			triangles += floori(arrays[Mesh.ARRAY_INDEX].size() / 3.0)
			bounds = bounds.merge(part.mesh.get_aabb())
	assert_int(triangles).is_less_equal(1500)
	assert_float(bounds.position.y).is_equal_approx(0.0, 0.001)
	assert_float(bounds.end.y).is_equal_approx(1.75, 0.001)
	var material: ShaderMaterial = rig.get_node("Skeleton3D/Base/face").material_override
	var atlas: Texture2D = material.get_shader_parameter(&"palette_atlas")
	assert_int(atlas.get_width()).is_equal(128)
	assert_int(atlas.get_height()).is_equal(128)


func test_appearance_swaps_meshes_hides_base_and_keeps_palette_per_instance() -> void:
	var rig := _add_rig()
	var other := _add_rig()
	var torso: MeshInstance3D = rig.get_node("Skeleton3D/Base/torso")
	var arms: MeshInstance3D = rig.get_node("Skeleton3D/Base/arms")
	var hands: MeshInstance3D = rig.get_node("Skeleton3D/Base/hands")
	var scalp: MeshInstance3D = rig.get_node("Skeleton3D/Base/scalp")
	var coat: MeshInstance3D = rig.get_node("Skeleton3D/Outfit/outerwear")
	assert_bool(torso.visible).is_false()
	assert_bool(arms.visible).is_false()
	assert_bool(hands.visible).is_true()
	assert_bool(scalp.visible).is_false()
	var old_coat_bounds := coat.mesh.get_aabb()
	var appearance := (
		CharacterAppearance
		. from_dict(
			{
				"body_type": "body_broad",
				"outerwear_id": "outer_margin_coat",
				"palette_id": "palette_cobalt",
				"head_id": "",
				"skin_tone": "skin_clay_deep",
			}
		)
	)
	rig.apply_appearance(appearance)
	var skeleton: Skeleton3D = rig.get_node("Skeleton3D")
	assert_float(skeleton.scale.x).is_equal_approx(1.09, 0.001)
	assert_float(coat.mesh.get_aabb().position.y).is_less(old_coat_bounds.position.y)
	assert_bool(scalp.visible).is_true()
	var palette := coat.material_override as ShaderMaterial
	var other_palette := other.get_node("Skeleton3D/Base/torso").material_override as ShaderMaterial
	assert_int(palette.get_shader_parameter(&"outfit_ramp")).is_equal(5)
	assert_int(other_palette.get_shader_parameter(&"outfit_ramp")).is_equal(0)
	assert_int(palette.get_shader_parameter(&"skin_offset")).is_equal(-2)
	appearance.outerwear_id = ""
	appearance.legs_id = ""
	appearance.footwear_id = ""
	rig.apply_appearance(appearance)
	assert_bool(coat.visible).is_false()
	assert_bool(torso.visible).is_true()
	assert_bool(arms.visible).is_true()
	assert_bool(rig.get_node("Skeleton3D/Base/legs").visible).is_true()
	assert_bool(rig.get_node("Skeleton3D/Base/feet").visible).is_true()


func test_locomotion_and_one_shot_signals() -> void:
	var rig := _add_rig()
	var tree: AnimationTree = rig.get_node("AnimationTree")
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	await get_tree().process_frame
	rig.set_locomotion(1.8)
	assert_float(tree.get("parameters/locomotion/blend_position")).is_equal(1.0)
	var skeleton: Skeleton3D = rig.get_node("Skeleton3D")
	var thigh := skeleton.find_bone(&"thigh_l")
	_advance_frames(tree, 9)
	(
		assert_bool(skeleton.get_bone_pose_rotation(thigh).is_equal_approx(Quaternion.IDENTITY))
		. is_false()
	)
	var windows: Array[bool] = []
	var finished: Array[StringName] = []
	rig.attack_hit_window.connect(func(active: bool) -> void: windows.append(active))
	rig.action_finished.connect(func(action: StringName) -> void: finished.append(action))
	rig.play_attack()
	assert_int(tree.get("parameters/attack/request")).is_equal(
		AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	)
	_advance_frames(tree, 15)
	await get_tree().process_frame
	assert_array(windows).contains_exactly([true])
	_advance_frames(tree, 20)
	await get_tree().process_frame
	assert_array(windows).contains_exactly([true, false])
	assert_array(finished).contains_exactly([&"attack"])
	rig.play_hit()
	_advance_frames(tree, 24)
	await get_tree().process_frame
	rig.play_dodge()
	_advance_frames(tree, 30)
	await get_tree().process_frame
	assert_array(finished).contains_exactly([&"attack", &"hit", &"dodge"])
	rig.play_attack()
	_advance_frames(tree, 15)
	await get_tree().process_frame
	rig.play_hit()
	assert_array(windows).contains_exactly([true, false, true, false])


func test_repeated_attack_requests_do_not_restart_the_windup() -> void:
	var rig := _add_rig()
	var tree: AnimationTree = rig.get_node("AnimationTree")
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	await get_tree().process_frame
	_advance_frames(tree, 1)
	var windows: Array[bool] = []
	rig.attack_hit_window.connect(func(active: bool) -> void: windows.append(active))

	for press: int in 3:
		rig.play_attack()
		_advance_frames(tree, 5)
	await get_tree().process_frame
	assert_array(windows).contains_exactly([true])

	_advance_frames(tree, 24)
	await get_tree().process_frame
	rig.play_attack()
	_advance_frames(tree, 15)
	await get_tree().process_frame
	assert_array(windows).contains_exactly([true, false, true])


func _advance_frames(tree: AnimationTree, frames: int) -> void:
	for frame: int in frames:
		tree.advance(1.0 / 60.0)


func _add_rig() -> ModularCharacter:
	var rig := auto_free(RIG_SCENE.instantiate()) as ModularCharacter
	add_child(rig)
	return rig
