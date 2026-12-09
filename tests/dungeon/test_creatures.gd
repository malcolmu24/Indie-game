extends GdUnitTestSuite

const TABLE: SpawnTable = preload("res://data/dungeons/demo_spawn_table.tres")
const DUNGEON: PackedScene = preload("res://scenes/Dungeon.tscn")


func test_spawned_species_have_models_and_distinct_approaches() -> void:
	var arena: Dungeon = auto_free(DUNGEON.instantiate()) as Dungeon
	add_child(arena)
	var player: Player = arena.get_node("Player")
	var velocities: Array[Vector3] = []
	for definition: MobDef in TABLE.mobs:
		var mob: Mob = _create(arena, definition, Vector3(0, 0, -3))
		var model: CreatureVisual = mob.get_node("CreatureVisual")
		assert_bool(model.find_children("*", "MeshInstance3D", true, false).size() >= 10).is_true()
		assert_bool(mob.capsule.visible).is_false()
		mob._elapsed = 0.1
		var motion: Vector3 = mob._approach_velocity(Vector3.BACK * 4)
		assert_bool(velocities.has(motion)).is_false()
		velocities.append(motion)
	assert_float(absf(velocities[0].x)).is_greater(1.0)
	assert_float(velocities[1].length()).is_less(3.0)
	assert_float(absf(velocities[2].x)).is_greater(absf(velocities[2].z))
	assert_float(absf(velocities[3].x)).is_greater(absf(velocities[0].x))
	assert_float(velocities[4].x).is_equal_approx(0.0, 0.001)
	assert_float(velocities[5].x).is_equal_approx(0.0, 0.001)
	assert_int(player.health.current).is_equal(100)


func test_every_species_can_hit_and_only_goblin_retreats_after_contact() -> void:
	var arena: Dungeon = auto_free(DUNGEON.instantiate()) as Dungeon
	add_child(arena)
	var player: Player = arena.get_node("Player")
	for definition: MobDef in TABLE.mobs:
		var mob: Mob = _create(arena, definition, Vector3(0, 0, 1.7))
		mob.target = player
		for frame: int in ceili((definition.windup_seconds + 0.38) * 60.0):
			await get_tree().physics_frame
		assert_int(player.health.current).is_equal(100 - definition.attack_damage)
		if definition.movement == MobDef.Movement.SKIRMISH:
			assert_float(mob.position.z).is_less(1.5)
		mob.queue_free()
		player.health.heal(100)
		await get_tree().physics_frame


func test_sword_hits_spider_head_rat_snout_and_troll_arm_beyond_body_capsule() -> void:
	var arena: Dungeon = auto_free(DUNGEON.instantiate()) as Dungeon
	add_child(arena)
	var player: Player = arena.get_node("Player")
	for definition: MobDef in TABLE.mobs:
		if (
			definition.movement
			not in [MobDef.Movement.POUNCE, MobDef.Movement.SCURRY, MobDef.Movement.STOMP]
		):
			continue
		var mob: Mob = _create(arena, definition, player.position + Vector3.FORWARD * 1.76)
		var model: CreatureVisual = mob.get_node("CreatureVisual")
		model.rotation.y = PI / 2.0 if definition.movement == MobDef.Movement.STOMP else PI
		await get_tree().physics_frame
		await get_tree().physics_frame
		player.sword.strike(Vector3.FORWARD, player)
		(
			assert_int(mob.health.current)
			. override_failure_message(
				"Sword should hit %s outside its movement capsule" % definition.mob_id
			)
			. is_equal(definition.max_health - player.sword.damage.amount)
		)
		mob.queue_free()
		await get_tree().physics_frame


func _create(arena: Dungeon, definition: MobDef, position: Vector3) -> Mob:
	var mob: Mob = definition.scene.instantiate() as Mob
	mob.definition = definition
	mob.position = position
	arena.add_child(mob)
	return mob
