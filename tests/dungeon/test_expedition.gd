extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const DEFINITION: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")
const SIDE_ROOM_BACK: Vector3 = Vector3(0, 0, -5)

var _results: Array[RunResult] = []
var _dungeon: Dungeon
var _player: Player
var _encounters: Node3D
var _old_xp: int
var _old_gold: int


func before_test() -> void:
	_results.clear()
	_old_xp = GameState.xp
	_old_gold = GameState.gold
	GameState.xp = 30
	GameState.gold = 7


func after_test() -> void:
	GameState.xp = _old_xp
	GameState.gold = _old_gold


func test_room_gate_spawns_once_and_live_extraction_banks_rewards_once() -> void:
	var config: RunConfig = _start()
	assert_int(_dungeon.run_seed()).is_equal(config.seed)
	assert_str(_dungeon.get_node("UI/RunPanel/Rows/Status").text).contains("Seed: 19")
	await _move_to(_point("Extraction"))
	_interact()
	assert_array(_results).is_empty()

	await _move_to(_point("Level/Rooms/Room1"))
	assert_int(_encounters.get_child_count()).is_equal(2)
	_kill_encounter()
	await _move_to(_point("Level/Junction"))
	assert_object(_dungeon.get_node_or_null("JunctionGate")).is_null()
	await _move_to(_point("Level/Rooms/Room1"))
	assert_int(_encounters.get_child_count()).is_equal(0)
	_interact()
	assert_array(_results).is_empty()
	assert_int(GameState.gold).is_equal(7)
	await _move_to(_point("Extraction"))
	_interact()
	_interact()

	assert_int(_results.size()).is_equal(1)
	if _results.is_empty():
		return
	assert_bool(_results[0].survived).is_true()
	assert_int(_results[0].kills).is_equal(2)
	var recap: String = SceneRouter.settle_run(config, _results[0])
	assert_str(recap).contains("2 kills banked, +30 SXP, +25 gold")
	assert_int(GameState.xp).is_equal(60)
	assert_int(GameState.rank()).is_equal(2)
	assert_int(GameState.gold).is_equal(32)


func test_death_after_quota_discards_pending_progress_and_offers_recovery() -> void:
	var config: RunConfig = _start(CLEAR)
	await _move_to(_point("Level/Rooms/Room1"))
	_kill_encounter()
	await _move_to(_point("Level/Rooms/Room2"))
	assert_int(_encounters.get_child_count()).is_equal(2)
	_kill_encounter()
	await _move_to(_point("Extraction"))
	assert_str(_dungeon.get_node("UI/RunPanel/Rows/Status").text).contains("Clear quota: 4 / 4")
	_damage(_player.health, 100)
	assert_str(_dungeon.get_node("UI/RunPanel/Rows/Status").text).contains("Run rewards lost")
	assert_array(_results).is_empty()
	_interact()
	_interact()
	assert_int(_results.size()).is_equal(1)
	if _results.is_empty():
		return
	assert_bool(_results[0].survived).is_false()
	assert_int(_results[0].kills).is_equal(0)
	assert_object(_results[0].completed_contract).is_null()
	var recap: String = SceneRouter.settle_run(config, _results[0])
	assert_str(recap).contains("No run rewards banked.")
	assert_str(recap).contains("Clear failed.")
	assert_int(GameState.xp).is_equal(30)
	assert_int(GameState.gold).is_equal(7)


func test_tonic_restores_up_to_35_hp_once_and_updates_the_hud() -> void:
	_start()
	var voice: AudioStreamPlayer = AudioManager.get_node("SFX0")
	voice.stop()
	_player.use_tonic()
	assert_bool(voice.playing).is_false()
	_damage(_player.health, 50)
	_player.use_tonic()
	assert_int(_player.health.current).is_equal(85)
	assert_bool(voice.playing).is_true()
	assert_str(voice.stream.resource_path.get_file()).is_equal("tonic_use.wav")
	voice.stop()
	var tonic_count: Label = _dungeon.get_node("%HUD").get_node("%TonicCount")
	assert_str(tonic_count.text).is_equal("x0")
	_player.use_tonic()
	assert_int(_player.health.current).is_equal(85)
	assert_bool(voice.playing).is_false()


func test_mobs_can_reach_the_back_of_both_side_rooms() -> void:
	_start()
	await _move_to(_point("Level/Rooms/Room1"))
	_kill_encounter()
	for room_path: NodePath in [^"Level/Rooms/Room2", ^"Level/Rooms/Room3"]:
		var room: Node3D = _dungeon.get_node(room_path) as Node3D
		await _move_to(room.global_position)
		assert_int(_encounters.get_child_count()).is_equal(2)
		await _move_to(room.to_global(SIDE_ROOM_BACK))
		assert_bool(_player.is_on_floor()).is_true()
		var hp: int = _player.health.current
		for frame: int in range(180):
			if _player.health.current < hp:
				break
			await get_tree().physics_frame
		assert_int(_player.health.current).is_less(hp)
		_kill_encounter()
		_player.health.heal(100)


func _start(contract: ContractDef = null) -> RunConfig:
	var config := RunConfig.new()
	config.dungeon = DEFINITION
	config.seed = 19
	config.contract = contract
	_dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	_dungeon.configure(config)
	_dungeon.run_finished.connect(_results.append)
	add_child(_dungeon)
	_player = _dungeon.get_node("Player")
	_encounters = _dungeon.get_node("Mobs")
	return config


func _move_to(point: Vector3) -> void:
	_player.position = point
	for frame: int in range(4):
		await get_tree().physics_frame


func _point(path: NodePath) -> Vector3:
	return (_dungeon.get_node(path) as Node3D).global_position


func _kill_encounter() -> void:
	for mob: Mob in _encounters.get_children():
		_damage(mob.health, 100)


func _damage(health: HealthComponent, amount: int) -> void:
	var hit := DamageInfo.new()
	hit.amount = amount
	health.damage(hit)


func _interact() -> void:
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	_dungeon._unhandled_input(event)
