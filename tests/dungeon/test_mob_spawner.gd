extends GdUnitTestSuite

const TABLE: SpawnTable = preload("res://data/dungeons/demo_spawn_table.tres")
const DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")


func before_test() -> void:
	GameState.reset_state()


func after_test() -> void:
	GameState.reset_state()


func test_same_dungeon_seed_with_or_without_a_contract() -> void:
	for run_seed: int in range(1000, 1024):
		GameState.reset_state()
		var free_config: RunConfig = RunConfig.new()
		free_config.seed = run_seed
		free_config.dungeon = DUNGEON
		var free_hunt: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
		free_hunt.configure(free_config)

		GameState.xp = 315
		GameState.change_reputation(&"margin_office", 100)
		var contract_config: RunConfig = RunConfig.new()
		contract_config.seed = run_seed
		contract_config.dungeon = DUNGEON
		contract_config.contract = CLEAR
		var contract_run: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
		contract_run.configure(contract_config)

		for room_id: int in DUNGEON.room_ids:
			assert_array(contract_run.enter_room(room_id)).is_equal(free_hunt.enter_room(room_id))


func test_first_entry_is_repeatable_without_room_order_or_rerolls() -> void:
	var first: MobSpawner = MobSpawner.new()
	var second: MobSpawner = MobSpawner.new()
	var room_two: Array[MobDef] = first.enter_room(19, 2, TABLE, 2)
	var room_one: Array[MobDef] = first.enter_room(19, 1, TABLE, 2)
	assert_bool(first.has_rolled_room(1)).is_true()
	assert_bool(first.has_rolled_room(3)).is_false()
	assert_array(first.spawns_for_room(1)).is_equal(room_one)
	assert_array(second.enter_room(19, 1, TABLE, 2)).is_equal(room_one)
	assert_array(second.enter_room(19, 2, TABLE, 2)).is_equal(room_two)
	assert_array(first.enter_room(19, 2, TABLE, 2)).is_empty()


func test_uniform_pool_allows_either_mob_to_fill_both_slots() -> void:
	var same_mob: Dictionary[StringName, bool] = {}
	for run_seed: int in range(500):
		var spawner: MobSpawner = MobSpawner.new()
		var picks: Array[MobDef] = spawner.enter_room(run_seed, 1, TABLE, 2)
		if picks[0] == picks[1]:
			same_mob[picks[0].mob_id] = true
	for mob: MobDef in TABLE.mobs:
		assert_bool(same_mob.has(mob.mob_id)).is_true()


func test_uniform_six_species_distribution_across_seeds() -> void:
	var counts: Dictionary[StringName, int] = {}
	assert_int(TABLE.mobs.size()).is_equal(6)
	var total: int = 0
	for run_seed: int in range(1, 501):
		var preview: Dictionary = MobSpawner.preview_run(run_seed, DUNGEON)
		for room_id: int in DUNGEON.room_ids:
			var picks: Array[MobDef] = preview[room_id]
			assert_int(picks.size()).is_equal(DUNGEON.mobs_per_room)
			for mob: MobDef in picks:
				counts[mob.mob_id] = counts.get(mob.mob_id, 0) + 1
				total += 1
	assert_int(counts.size()).is_equal(6)
	for count: int in counts.values():
		assert_float(float(count) / float(total)).is_between(0.14, 0.19)


func test_verified_all_spider_and_all_troll_seeds() -> void:
	var skitter_run: Dictionary = MobSpawner.preview_run(11632, DUNGEON)
	for room_id: int in DUNGEON.room_ids:
		for mob: MobDef in skitter_run[room_id]:
			assert_str(String(mob.mob_id)).is_equal("spider")

	var brute_run: Dictionary = MobSpawner.preview_run(24270, DUNGEON)
	for room_id: int in DUNGEON.room_ids:
		for mob: MobDef in brute_run[room_id]:
			assert_str(String(mob.mob_id)).is_equal("troll")
