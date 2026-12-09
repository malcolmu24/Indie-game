extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const SKITTER: MobDef = preload("res://data/mobs/skitter.tres")


func test_dungeon_player_mounts_the_dressed_slayer_at_the_feet() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var mount: Node3D = dungeon.get_node("Player/Visual") as Node3D
	var placeholder: Node3D = mount.get_node("Placeholder") as Node3D
	var slayer: Node3D = mount.get_node_or_null("SlayerVisual") as Node3D
	assert_bool(placeholder.visible).is_false()
	assert_object(slayer).is_not_null()
	assert_bool(slayer.is_visible_in_tree()).is_true()
	assert_bool(slayer.transform.is_equal_approx(Transform3D.IDENTITY)).is_true()
	for slot: String in ["Head", "Outerwear", "Legs", "Footwear"]:
		var base: Node3D = slayer.get_node(slot + "/Base") as Node3D
		var equipped: Node3D = slayer.get_node(slot + "/Equipped") as Node3D
		assert_bool(base.is_visible_in_tree()).is_false()
		assert_bool(equipped.is_visible_in_tree()).is_true()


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
	var wall: MeshInstance3D = dungeon.get_node("Wall/Mesh") as MeshInstance3D
	assert_bool(camera.is_current()).is_true()
	assert_int(camera.projection).is_equal(Camera3D.PROJECTION_PERSPECTIVE)
	assert_float(camera.fov).is_equal_approx(55.0, 0.001)
	assert_float(arm.spring_length).is_equal_approx(4.5, 0.001)
	assert_float(camera.global_rotation_degrees.x).is_equal_approx(-25.0, 0.001)

	player.position.x = -6.0
	orbit.rotation.y = -PI / 2.0
	await _physics_frames(12)
	assert_float(arm.get_hit_length()).is_less(arm.spring_length)
	assert_float(wall.transparency).is_greater(0.5)

	orbit.rotation.y = 0.0
	await _physics_frames(12)
	assert_float(arm.get_hit_length()).is_equal_approx(arm.spring_length, 0.001)
	assert_float(wall.transparency).is_equal_approx(0.0, 0.001)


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

	await _physics_frames(20)
	assert_array(cooldown).is_equal([true, false])
	_press(&"dodge")
	await _physics_frames(3)
	assert_array(cooldown).is_equal([true, false, true])


func test_attack_input_emits_hook_and_preserves_scaffold_strike() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player") as Player
	var attacks: Array[bool] = []
	player.attack_requested.connect(func() -> void: attacks.append(true))
	var mob: Mob = SKITTER.scene.instantiate() as Mob
	mob.definition = SKITTER
	mob.position = player.position + Vector3(1.0, 0.0, 0.0)
	dungeon.add_child(mob)
	await _physics_frames(3)

	_press(&"attack")
	await _physics_frames(3)
	assert_array(attacks).is_equal([true])
	assert_int(mob.health.current).is_equal(30)


func _make_dungeon() -> Dungeon:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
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
