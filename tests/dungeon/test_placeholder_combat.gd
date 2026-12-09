extends GdUnitTestSuite

const PLAYER_SCENE: PackedScene = preload("res://src/player/placeholder_player.tscn")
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
	player.sword.strike()
	assert_int(nearby.health.current).is_equal(30)
	assert_int(distant.health.current).is_equal(90)
	player.sword.strike()
	assert_bool(nearby.is_queued_for_deletion()).is_true()


func _add_mob(arena: Node3D, definition: MobDef, position: Vector3) -> Mob:
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = position
	arena.add_child(mob)
	return mob
