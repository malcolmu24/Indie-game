extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const DEFINITION: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")


func test_health_and_tonic_slot_show_live_run_state() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player")
	var hud: DungeonHUD = dungeon.get_node("%HUD")
	var health_text: Label = hud.get_node("%HealthText")
	var tonic_count: Label = hud.get_node("%TonicCount")
	assert_str(health_text.text).is_equal("100 / 100 HP")
	assert_str(tonic_count.text).is_equal("x1")
	assert_bool(dungeon.use_tonic()).is_false()
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 47
	player.health.damage(damage)
	assert_str(health_text.text).is_equal("53 / 100 HP")
	assert_bool(dungeon.use_tonic()).is_true()
	assert_str(health_text.text).is_equal("88 / 100 HP")
	assert_str(tonic_count.text).is_equal("x0")
	assert_bool(dungeon.use_tonic()).is_false()


func test_sword_reports_only_real_damage_and_uses_the_lost_hp() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("Player")
	var mob: Mob = DEFINITION.spawn_table.mobs[0].scene.instantiate() as Mob
	mob.definition = DEFINITION.spawn_table.mobs[0]
	mob.position = player.position + Vector3.RIGHT
	dungeon.get_node("Mobs").add_child(mob)
	var amounts: Array[int] = []
	player.sword.hit_confirmed.connect(
		func(_at: Vector3, _direction: Vector3, amount: int, _lethal: bool) -> void:
			amounts.append(amount)
	)
	await get_tree().physics_frame
	await get_tree().physics_frame
	mob.health.invulnerable = true
	player.sword.strike()
	assert_array(amounts).is_empty()
	mob.health.invulnerable = false
	mob.health.current = 5
	player.sword.strike()
	assert_array(amounts).is_equal([5])


func test_spawn_cue_leads_the_same_seeded_mobs() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var mobs: Node3D = dungeon.get_node("Mobs")
	var expected: Array[MobDef] = MobSpawner.new().enter_room(
		42, DEFINITION.room_ids[0], DEFINITION.spawn_table, DEFINITION.mobs_per_room
	)
	(dungeon.get_node("%NextRoom") as Button).pressed.emit()
	assert_int(mobs.get_child_count()).is_equal(0)
	await get_tree().create_timer(Dungeon.SPAWN_LEAD + 0.05).timeout
	assert_int(mobs.get_child_count()).is_equal(expected.size())
	for index: int in range(expected.size()):
		assert_object((mobs.get_child(index) as Mob).definition).is_same(expected[index])


func test_outcomes_have_distinct_labels_and_ignore_repeated_exit() -> void:
	var alive: Dungeon = _make_dungeon()
	var dead: Dungeon = _make_dungeon()
	alive.finish(true)
	alive.finish(false)
	var player: Player = dead.get_node("Player")
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 100
	player.health.damage(damage)
	var extraction: Label = alive.get_node("%HUD").get_node("%Outcome")
	var defeat: Label = dead.get_node("%HUD").get_node("%Outcome")
	assert_str(extraction.text).starts_with("EXTRACTED")
	assert_str(defeat.text).starts_with("RUN LOST")
	assert_bool(extraction.visible and defeat.visible).is_true()
	assert_bool((alive.get_node("%Extract") as Button).disabled).is_true()
	assert_bool(dead.use_tonic()).is_false()


func _make_dungeon() -> Dungeon:
	var config: RunConfig = RunConfig.new()
	config.dungeon = DEFINITION
	config.seed = 42
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	dungeon.configure(config)
	add_child(dungeon)
	return dungeon
