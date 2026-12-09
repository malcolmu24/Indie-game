extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const CREATOR_SCENE: PackedScene = preload("res://scenes/ui/CharacterCreator.tscn")
const SKITTER: MobDef = preload("res://data/mobs/skitter.tres")
const STATIC_SLAYER: PackedScene = preload("res://assets/models/slayer/slayer_visual.tscn")


func test_dungeon_player_mounts_the_dressed_slayer_at_the_feet() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var mount: Node3D = dungeon.get_node("Player/Visual") as Node3D
	var placeholder: Node3D = mount.get_node("Placeholder") as Node3D
	var slayer: ModularCharacter = mount.get_node_or_null("ModularCharacter") as ModularCharacter
	assert_bool(placeholder.visible).is_false()
	assert_object(slayer).is_not_null()
	assert_bool(slayer.is_visible_in_tree()).is_true()
	assert_bool(slayer.transform.is_equal_approx(Transform3D.IDENTITY)).is_true()
	var skeleton: Skeleton3D = slayer.get_node("Skeleton3D") as Skeleton3D
	for region: String in ["scalp", "torso", "arms", "legs", "feet"]:
		var base: MeshInstance3D = skeleton.get_node("Base/" + region) as MeshInstance3D
		assert_bool(base.is_visible_in_tree()).is_false()
	for slot: String in ["head", "outerwear", "legs", "footwear"]:
		var equipped := skeleton.get_node("Outfit/" + slot) as MeshInstance3D
		assert_bool(equipped.is_visible_in_tree()).is_true()
		var material: ShaderMaterial = equipped.material_override as ShaderMaterial
		assert_bool(material.get_shader_parameter(&"use_asset_atlas")).is_true()


func test_creator_preview_and_dungeon_use_the_confirmed_appearance_after_reload() -> void:
	var original: CharacterAppearance = GameState.appearance.duplicate_appearance()
	GameState.set_appearance(GameState.APPEARANCE_CATALOG.default_appearance())
	var creator: CharacterCreator = auto_free(CREATOR_SCENE.instantiate()) as CharacterCreator
	creator.auto_route = false
	add_child(creator)
	creator.step_option(&"palette_id", 1)
	var expected: CharacterAppearance = creator.get_draft()
	var preview_rig: ModularCharacter = creator.get_preview_mount().find_child("PreviewCharacter")
	var preview: ShaderMaterial = _coat_material(preview_rig)
	var preview_ramp: int = preview.get_shader_parameter(&"outfit_ramp")
	assert_int(preview_ramp).is_not_equal(0)
	assert_bool(GameState.appearance.equals(expected)).is_false()

	var save_path: String = "user://test_creator_integration.json"
	creator.confirm(save_path)
	GameState.set_appearance(GameState.APPEARANCE_CATALOG.default_appearance())
	assert_int(SaveManager.load_from_path(save_path)).is_equal(OK)
	assert_bool(GameState.appearance.equals(expected)).is_true()
	var dungeon: Dungeon = _make_dungeon()
	var rig: ModularCharacter = dungeon.get_node("Player/Visual/ModularCharacter")
	assert_int(_coat_material(rig).get_shader_parameter(&"outfit_ramp")).is_equal(preview_ramp)

	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	GameState.set_appearance(original)


func test_movement_is_camera_relative_but_player_facing_does_not_turn_the_camera() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var orbit: Node3D = player.get_node("CameraOrbit") as Node3D
	var visual: Node3D = player.get_node("Visual") as Node3D
	var start: Vector3 = player.position
	orbit.rotation.y = PI / 2.0
	Input.action_press(&"move_forward")
	await _physics_frames(6)
	Input.action_release(&"move_forward")
	assert_float(player.position.x).is_less(start.x - 0.1)
	assert_float(player.position.z).is_equal_approx(start.z, 0.001)
	assert_float(visual.global_basis.z.dot(Vector3.RIGHT)).is_equal_approx(1.0, 0.001)
	assert_float(orbit.rotation.y).is_equal_approx(PI / 2.0, 0.001)


func test_chase_camera_collides_and_fades_wall_then_restores() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var orbit: Node3D = player.get_node("CameraOrbit") as Node3D
	var arm: SpringArm3D = orbit.get_node("Pitch/SpringArm3D") as SpringArm3D
	var camera: Camera3D = arm.get_node("Camera3D") as Camera3D
	var wall: MeshInstance3D = dungeon.get_node("Level/Entrance/WallWest/Mesh") as MeshInstance3D
	assert_bool(camera.is_current()).is_true()
	assert_int(camera.projection).is_equal(Camera3D.PROJECTION_PERSPECTIVE)
	assert_float(camera.fov).is_equal_approx(55.0, 0.001)
	assert_float(arm.spring_length).is_equal_approx(4.5, 0.001)
	assert_float(camera.global_rotation_degrees.x).is_equal_approx(-25.0, 0.001)

	player.position = Vector3(-2.0, 0.0, 2.0)
	orbit.rotation.y = -PI / 2.0
	await _physics_frames(12)
	assert_float(arm.get_hit_length()).is_less(arm.spring_length)
	assert_float(wall.transparency).is_greater(0.5)

	orbit.rotation.y = 0.0
	await _physics_frames(12)
	assert_float(arm.get_hit_length()).is_equal_approx(arm.spring_length, 0.001)
	assert_float(wall.transparency).is_equal_approx(0.0, 0.001)


func test_camera_keeps_its_length_at_cover_in_both_side_rooms() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var arm: SpringArm3D = player.get_node("CameraOrbit/Pitch/SpringArm3D") as SpringArm3D
	for room: String in ["Room2", "Room3"]:
		var side_room: Node3D = dungeon.get_node("Level/Rooms/" + room)
		var cover: MeshInstance3D = side_room.get_node("Cover1/Mesh")
		player.get_node("CameraOrbit").rotation.y = side_room.rotation.y
		player.global_position = cover.global_position - Vector3.UP * 1.2 - side_room.global_basis.z
		await _physics_frames(12)
		assert_float(arm.get_hit_length()).is_equal_approx(arm.spring_length, 0.001)
		assert_float(cover.transparency).is_greater(0.5)


func test_dodge_protects_health_and_cannot_repeat_until_cooldown_expires() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var protection: Array[bool] = []
	var cooldown: Array[bool] = []
	player.dodge_invulnerability_changed.connect(protection.append)
	player.dodge_cooldown_changed.connect(cooldown.append)
	var hit: DamageInfo = DamageInfo.new()
	hit.amount = 20
	var start: Vector3 = player.position

	Input.action_press(&"move_right")
	_press(&"dodge")
	await _physics_frames(3)
	Input.action_release(&"move_right")
	assert_float(player.position.x).is_greater(start.x + 0.1)
	assert_str(player.state_machine.state).is_equal("dodge")
	player.health.damage(hit)
	assert_int(player.health.current).is_equal(100)

	await _physics_frames(17)
	_press(&"dodge")
	await _physics_frames(3)
	assert_str(player.state_machine.state).is_equal("idle")
	assert_array(protection).is_equal([true, false])
	assert_array(cooldown).is_equal([true])
	player.health.damage(hit)
	assert_int(player.health.current).is_equal(80)

	await _physics_frames(44)
	assert_array(cooldown).is_equal([true, false])
	_press(&"dodge")
	await _physics_frames(3)
	assert_array(cooldown).is_equal([true, false, true])


func test_attack_input_emits_hook_and_strikes_once_at_the_animation_window() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var attacks: Array[bool] = []
	player.attack_requested.connect(func() -> void: attacks.append(true))
	var mob: Mob = SKITTER.scene.instantiate() as Mob
	mob.definition = SKITTER
	mob.position = player.position + Vector3.FORWARD
	dungeon.add_child(mob)
	await _physics_frames(3)

	_press(&"attack")
	await _physics_frames(3)
	assert_array(attacks).is_equal([true])
	assert_int(mob.health.current).is_equal(60)
	await _physics_frames(35)
	assert_int(mob.health.current).is_equal(30)


func test_hit_stop_does_not_charge_recovery_for_a_rejected_attack() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player")
	var rig: ModularCharacter = player.get_node("Visual/ModularCharacter")
	var tree: AnimationTree = rig.get_node("AnimationTree")
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var attacks: Array[bool] = []
	player.attack_requested.connect(func() -> void: attacks.append(true))
	var mob: Mob = SKITTER.scene.instantiate() as Mob
	mob.definition = SKITTER
	mob.position = player.position + Vector3.FORWARD
	dungeon.add_child(mob)
	await _physics_frames(3)

	_press(&"attack")
	await _physics_frames(2)
	_advance_animation(tree, 15)
	await _physics_frames(33)
	assert_int(mob.health.current).is_equal(30)
	assert_float(player._attack_remaining).is_equal(0.0)
	assert_bool(rig._attack_in_progress).is_true()
	_press(&"attack")
	await _physics_frames(2)
	assert_array(attacks).is_equal([true])

	_advance_animation(tree, 22)
	await get_tree().process_frame
	assert_bool(rig._attack_in_progress).is_false()
	_press(&"attack")
	await _physics_frames(2)
	assert_array(attacks).is_equal([true, true])
	_advance_animation(tree, 15)
	await _physics_frames(2)
	assert_bool(not is_instance_valid(mob)).is_true()


func test_attack_input_emits_hook_and_preserves_scaffold_strike() -> void:
	var dungeon: Dungeon = _make_dungeon(STATIC_SLAYER)
	var player: Player = dungeon.get_node("Player") as Player
	var attacks: Array[bool] = []
	player.attack_requested.connect(func() -> void: attacks.append(true))
	var mob: Mob = SKITTER.scene.instantiate() as Mob
	mob.definition = SKITTER
	mob.position = player.position + Vector3.FORWARD
	dungeon.add_child(mob)
	await _physics_frames(3)

	_press(&"attack")
	await _physics_frames(3)
	assert_array(attacks).is_equal([true])
	assert_int(mob.health.current).is_equal(30)


func test_walk_counter_swings_arms_and_legs_then_blends_back_to_idle() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var rig: ModularCharacter = dungeon.get_node("Player/Visual/ModularCharacter")
	var tree: AnimationTree = rig.get_node("AnimationTree")
	var skeleton: Skeleton3D = rig.get_node("Skeleton3D")
	Input.action_press(&"move_forward")
	await _physics_frames(10)
	assert_float(tree.get("parameters/locomotion/blend_position")).is_equal_approx(0.5, 0.001)
	assert_float(tree.get("parameters/stride_rate/scale")).is_equal_approx(1.0, 0.001)
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_advance_animation(tree, 9)
	var leg: float = _pitch(skeleton, &"thigh_l")
	var arm: float = _pitch(skeleton, &"upper_arm_l")
	assert_float(leg * arm).is_less(0.0)
	assert_float(leg * _pitch(skeleton, &"thigh_r")).is_less(0.0)
	_advance_animation(tree, 26)
	assert_float(leg * _pitch(skeleton, &"thigh_l")).is_less(0.0)
	assert_float(arm * _pitch(skeleton, &"upper_arm_l")).is_less(0.0)

	Input.action_release(&"move_forward")
	await _physics_frames(10)
	assert_float(tree.get("parameters/locomotion/blend_position")).is_equal_approx(0.0, 0.001)


func _pitch(skeleton: Skeleton3D, bone: StringName) -> float:
	return skeleton.get_bone_pose_rotation(skeleton.find_bone(bone)).get_euler().x


func _advance_animation(tree: AnimationTree, frames: int) -> void:
	for frame: int in range(frames):
		tree.advance(1.0 / 60.0)


func _coat_material(rig: ModularCharacter) -> ShaderMaterial:
	var coat: MeshInstance3D = rig.get_node("Skeleton3D/Outfit/outerwear")
	return coat.material_override as ShaderMaterial


func _make_dungeon(character_scene: PackedScene = null) -> Dungeon:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	if character_scene != null:
		var player := dungeon.get_node("Player") as Player
		player.character_scene = character_scene
	add_child(dungeon)
	return dungeon


func _physics_frames(count: int) -> void:
	for frame: int in range(count):
		await get_tree().physics_frame


func _press(action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	var release: InputEventAction = InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	Input.flush_buffered_events()
