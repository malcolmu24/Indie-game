extends GdUnitTestSuite

const PLAYER_SCENE: PackedScene = preload("res://src/player/placeholder_player.tscn")
const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const SKITTER: MobDef = preload("res://data/mobs/skitter.tres")
const BRUTE: MobDef = preload("res://data/mobs/brute.tres")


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
	var player: Player = dungeon.get_node("Player") as Player
	var edge: Vector2 = player.movement_bounds.end
	player.position = Vector3(edge.x - 0.05, 0.0, edge.y - 0.05)
	Input.action_press(&"move_right")
	Input.action_press(&"move_back")
	for frame: int in range(6):
		await get_tree().physics_frame
	Input.action_release(&"move_right")
	Input.action_release(&"move_back")
	assert_float(player.position.x).is_equal_approx(edge.x, 0.001)
	assert_float(player.position.z).is_equal_approx(edge.y, 0.001)


func _add_mob(arena: Node3D, definition: MobDef, position: Vector3) -> Mob:
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = position
	arena.add_child(mob)
	return mob
