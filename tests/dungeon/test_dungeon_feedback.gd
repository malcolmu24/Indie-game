extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const DEFINITION: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")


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
	var tonic_voice: AudioStreamPlayer = AudioManager.get_node("SFX0")
	assert_bool(tonic_voice.playing).is_true()
	assert_str(tonic_voice.stream.resource_path.get_file()).is_equal("tonic_use.wav")
	tonic_voice.stop()
	assert_bool(dungeon.use_tonic()).is_false()
	assert_bool(tonic_voice.playing).is_false()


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


func test_extraction_saves_rewards_before_the_banner_and_does_not_bank_twice() -> void:
	var save_exists: bool = FileAccess.file_exists(SaveManager.PATH)
	var original_save: PackedByteArray
	if save_exists:
		original_save = FileAccess.get_file_as_bytes(SaveManager.PATH)
	var original_xp: int = GameState.xp
	var original_gold: int = GameState.gold
	var original_reputation: Dictionary[String, int] = GameState.reputation.duplicate()
	var original_proof: Dictionary[String, int] = GameState.fresh_proof.duplicate()
	var original_contract: ContractDef = GameState.active_contract
	GameState.reputation.clear()
	GameState.fresh_proof.clear()
	GameState.active_contract = CLEAR

	var alive: Dungeon = _make_dungeon(CLEAR)
	var tags: Array[StringName] = []
	for kill: int in range(CLEAR.kill_quota):
		EventBus.mob_killed.emit(tags)
	alive.finish(true)
	alive.finish(false)
	alive.finish(true)
	var extraction: Label = alive.get_node("%HUD").get_node("%Outcome")
	assert_str(extraction.text).starts_with("EXTRACTED")
	assert_bool(extraction.visible and alive.is_inside_tree()).is_true()
	assert_bool((alive.get_node("%Extract") as Button).disabled).is_true()
	var earned_xp: int = DEFINITION.extraction_xp + DEFINITION.xp_per_kill * CLEAR.kill_quota
	var expected_xp: int = original_xp + earned_xp + CLEAR.xp_reward
	var expected_gold: int = original_gold + DEFINITION.extraction_gold + CLEAR.gold_reward
	assert_int(GameState.xp).is_equal(expected_xp)
	assert_int(GameState.gold).is_equal(expected_gold)
	assert_object(GameState.active_contract).is_null()
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.PATH))
	assert_bool(SaveManager.is_current_schema(saved)).is_true()
	if saved is Dictionary:
		assert_int(int(saved.get("xp", -1))).is_equal(expected_xp)
		assert_int(int(saved.get("gold", -1))).is_equal(expected_gold)
		assert_int(int(saved.reputation.get(String(CLEAR.faction_id), -1))).is_equal(
			CLEAR.reputation_reward
		)
		assert_int(int(saved.get("fresh_proof", {}).get(String(CLEAR.faction_id), -1))).is_equal(1)

	var dead: Dungeon = _make_dungeon()
	var player: Player = dead.get_node("Player")
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 100
	player.health.damage(damage)
	var defeat: Label = dead.get_node("%HUD").get_node("%Outcome")
	assert_str(defeat.text).starts_with("RUN LOST")
	assert_bool(defeat.visible).is_true()
	assert_bool(dead.use_tonic()).is_false()
	assert_int(GameState.xp).is_equal(expected_xp)
	assert_int(GameState.gold).is_equal(expected_gold)

	GameState.xp = original_xp
	GameState.gold = original_gold
	GameState.reputation.assign(original_reputation)
	GameState.fresh_proof.assign(original_proof)
	GameState.active_contract = original_contract
	if save_exists:
		var file: FileAccess = FileAccess.open(SaveManager.PATH, FileAccess.WRITE)
		file.store_buffer(original_save)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.PATH))


func _make_dungeon(contract: ContractDef = null) -> Dungeon:
	var config: RunConfig = RunConfig.new()
	config.dungeon = DEFINITION
	config.seed = 42
	config.contract = contract
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	dungeon.configure(config)
	add_child(dungeon)
	return dungeon
