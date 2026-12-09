extends GdUnitTestSuite

const TABLE: SpawnTable = preload("res://data/dungeons/demo_spawn_table.tres")
const DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")


func test_same_dungeon_seed_with_or_without_a_contract() -> void:
	var config: RunConfig = RunConfig.new()
	config.seed = 12345
	config.dungeon = DUNGEON
	var free_hunt: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	free_hunt.configure(config)
	var contract_run: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	var contract_config: RunConfig = RunConfig.new()
	contract_config.seed = config.seed
	contract_config.dungeon = config.dungeon
	contract_config.contract = CLEAR
	contract_run.configure(contract_config)
	for room_id: int in DUNGEON.room_ids:
		assert_array(contract_run.enter_room(room_id)).is_equal(free_hunt.enter_room(room_id))


func test_first_entry_is_repeatable_without_room_order_or_rerolls() -> void:
	var first: MobSpawner = MobSpawner.new()
	var second: MobSpawner = MobSpawner.new()
	var room_two: Array[MobDef] = first.enter_room(19, 2, TABLE, 2)
	var room_one: Array[MobDef] = first.enter_room(19, 1, TABLE, 2)
	assert_array(second.enter_room(19, 1, TABLE, 2)).is_equal(room_one)
	assert_array(second.enter_room(19, 2, TABLE, 2)).is_equal(room_two)
	assert_array(first.enter_room(19, 2, TABLE, 2)).is_empty()


func test_uniform_pool_allows_either_mob_to_fill_both_slots() -> void:
	var same_mob: Dictionary[StringName, bool] = {}
	for run_seed: int in range(128):
		var spawner: MobSpawner = MobSpawner.new()
		var picks: Array[MobDef] = spawner.enter_room(run_seed, 1, TABLE, 2)
		if picks[0] == picks[1]:
			same_mob[picks[0].mob_id] = true
	assert_bool(same_mob.has(&"skitter")).is_true()
	assert_bool(same_mob.has(&"brute")).is_true()
