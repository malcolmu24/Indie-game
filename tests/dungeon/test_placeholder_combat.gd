extends GdUnitTestSuite

const PLAYER_SCENE: PackedScene = preload("res://src/player/placeholder_player.tscn")
const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const SKITTER: MobDef = preload("res://data/mobs/skitter.tres")
const BRUTE: MobDef = preload("res://data/mobs/brute.tres")
const ENTRANCE_INNER_HALF: float = 3.85


func test_placeholder_sword_hits_nearby_mob_only() -> void:
	var arena: Node3D = auto_free(Node3D.new()) as Node3D
	add_child(arena)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	arena.add_child(player)
	var nearby: Mob = _add_mob(arena, SKITTER, Vector3(1, 0, 0))
	var distant: Mob = _add_mob(arena, BRUTE, Vector3(4, 0, 0))
	await get_tree().physics_frame
	await get_tree().physics_frame
	var impact: AudioStreamPlayer = AudioManager.get_node("CombatImpact") as AudioStreamPlayer
	impact.stop()
	player.sword.strike()
	assert_int(nearby.health.current).is_equal(30)
	assert_int(distant.health.current).is_equal(90)
	assert_bool(impact.playing).is_true()
	assert_str(impact.bus).is_equal("SFX")
	player.sword.strike()
	assert_bool(nearby.is_queued_for_deletion()).is_true()
	impact.stop()
	player.sword.strike()
	assert_bool(impact.playing).is_false()


func test_dungeon_player_stays_on_floor_when_moving_into_the_edge() -> void:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	add_child(dungeon)
	var player: Player = dungeon.get_node("%Player") as Player
	var entrance: Node3D = dungeon.get_node("%Level/Entrance") as Node3D
	player.global_position = entrance.global_position + Vector3(3.0, 0.0, 3.0)
	Input.action_press(&"move_right")
	Input.action_press(&"move_back")
	for frame: int in range(12):
		await get_tree().physics_frame
	Input.action_release(&"move_right")
	Input.action_release(&"move_back")
	var local: Vector3 = entrance.to_local(player.global_position)
	assert_float(local.x).is_less(ENTRANCE_INNER_HALF)
	assert_float(local.z).is_less(ENTRANCE_INNER_HALF)
	assert_float(player.global_position.y).is_equal_approx(0.0, 0.05)


func test_sword_whiffs_behind_the_player() -> void:
	var arena: Node3D = auto_free(Node3D.new()) as Node3D
	add_child(arena)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	arena.add_child(player)
	player.set_physics_process(false)
	var mob: Mob = _add_mob(arena, SKITTER, Vector3.BACK)
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.sword.strike(Vector3.FORWARD)
	assert_int(mob.health.current).is_equal(60)


func test_both_enemies_telegraph_then_strike_for_their_own_damage() -> void:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	add_child(dungeon)
	var player: Player = dungeon.get_node("%Player")
	var skitter: Mob = _add_mob(
		dungeon.get_node("%Mobs"), SKITTER, player.position + Vector3.FORWARD
	)
	skitter.target = player
	for frame: int in range(15):
		await get_tree().physics_frame
	assert_int(player.health.current).is_equal(100)
	for frame: int in range(20):
		await get_tree().physics_frame
	assert_int(player.health.current).is_equal(85)
	skitter.queue_free()

	var brute: Mob = _add_mob(dungeon.get_node("%Mobs"), BRUTE, player.position + Vector3.FORWARD)
	brute.target = player
	for frame: int in range(30):
		await get_tree().physics_frame
	assert_int(player.health.current).is_equal(85)
	for frame: int in range(31):
		await get_tree().physics_frame
	assert_int(player.health.current).is_equal(60)


func test_brute_slam_can_connect_just_outside_its_chase_boundary() -> void:
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	add_child(dungeon)
	var player: Player = dungeon.get_node("%Player")
	player.position.z = 2.5
	var brute: Mob = _add_mob(dungeon.get_node("%Mobs"), BRUTE, Vector3(0, 0, 1.5))
	brute.chase_bounds = Rect2(-2, 0, 4, 3.0)
	brute.target = player
	for frame: int in range(15):
		await get_tree().physics_frame
	player.position.z = 3.02
	for frame: int in range(45):
		await get_tree().physics_frame
	assert_float(brute.position.z).is_equal_approx(1.5, 0.001)
	assert_int(player.health.current).is_equal(75)


func _add_mob(arena: Node3D, definition: MobDef, position: Vector3) -> Mob:
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = position
	arena.add_child(mob)
	return mob
