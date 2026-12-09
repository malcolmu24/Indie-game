extends GdUnitTestSuite

const DUNGEON_SCENE: PackedScene = preload("res://scenes/Dungeon.tscn")
const DEFINITION: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const CLEAR: ContractDef = preload("res://data/contracts/leona_clear.tres")


func test_health_and_tonic_slot_show_live_run_state() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("%Player")
	var hud: DungeonHUD = dungeon.get_node("%HUD")
	var health_text: Label = hud.get_node("%HealthText")
	var tonic_count: Label = hud.get_node("%TonicCount")
	assert_str(health_text.text).is_equal("100 / 100 HP")
	assert_str(tonic_count.text).is_equal("x1")
	player.use_tonic()
	assert_str(tonic_count.text).is_equal("x1")
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 47
	player.health.damage(damage)
	assert_str(health_text.text).is_equal("53 / 100 HP")
	player.use_tonic()
	assert_str(health_text.text).is_equal("88 / 100 HP")
	assert_str(tonic_count.text).is_equal("x0")
	var tonic_voice: AudioStreamPlayer = AudioManager.get_node("SFX0")
	assert_bool(tonic_voice.playing).is_true()
	assert_str(tonic_voice.stream.resource_path.get_file()).is_equal("tonic_use.wav")
	tonic_voice.stop()
	player.use_tonic()
	assert_str(health_text.text).is_equal("88 / 100 HP")
	assert_bool(tonic_voice.playing).is_false()


func test_sword_reports_only_real_damage_and_uses_the_lost_hp() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("%Player")
	var mob: Mob = DEFINITION.spawn_table.mobs[0].scene.instantiate() as Mob
	mob.definition = DEFINITION.spawn_table.mobs[0]
	mob.position = player.position + Vector3.RIGHT
	dungeon.get_node("%Mobs").add_child(mob)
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


func test_reduced_effects_shortcut_toggles_hud_and_combat_feedback() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var hud: DungeonHUD = dungeon.get_node("%HUD")
	var feedback: CombatFeedback = dungeon.get_node("%CombatFeedback")
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_R
	key.pressed = true
	get_viewport().push_input(key)
	assert_bool(hud.reduced_effects and feedback.reduced_effects).is_true()

	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_BACK
	button.pressed = true
	get_viewport().push_input(button)
	assert_bool(hud.reduced_effects or feedback.reduced_effects).is_false()


func test_spawn_cue_uses_the_same_seeded_room_anchors() -> void:
	var dungeon: Dungeon = _make_dungeon()
	var player: Player = dungeon.get_node("%Player")
	var mobs: Node3D = dungeon.get_node("%Mobs")
	var feedback: CombatFeedback = dungeon.get_node("%CombatFeedback")
	var room: EncounterRoom = dungeon.get_node("%Rooms/Room1")
	var expected: Array[MobDef] = MobSpawner.new().enter_room(
		42, DEFINITION.room_ids[0], DEFINITION.spawn_table, DEFINITION.mobs_per_room
	)
	assert_int(mobs.get_child_count()).is_equal(0)
	await _move_to(player, room.global_position)
	assert_int(mobs.get_child_count()).is_equal(expected.size())
	assert_int(feedback._cues.size()).is_equal(expected.size())
	for index: int in range(expected.size()):
		assert_object((mobs.get_child(index) as Mob).definition).is_same(expected[index])
		assert_int(feedback._cues[index].kind).is_equal(CombatFeedback.Kind.SPAWN)
		assert_vector(feedback._cues[index].at).is_equal(room.anchors[index].global_position)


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
	var original_fixture: StringName = GameState.active_fixture_id
	var original_seed: int = GameState.last_run_seed
	var original_mount: Node = SceneRouter._mount
	var original_scene: Node = SceneRouter._current
	GameState.reputation.clear()
	GameState.fresh_proof.clear()
	GameState.active_contract = CLEAR
	GameState.active_fixture_id = &""

	var mount: Node = auto_free(Node.new())
	add_child(mount)
	SceneRouter._mount = mount
	SceneRouter._current = null
	SceneRouter.enter_dungeon(DEFINITION, 42)
	var alive: Dungeon = mount.get_child(0) as Dungeon
	var player: Player = alive.get_node("%Player")
	var mobs: Node3D = alive.get_node("%Mobs")
	await _move_to(player, _point(alive, ^"%Rooms/Room1"))
	_defeat_mobs(mobs)
	await _move_to(player, _point(alive, ^"%Rooms/Room2"))
	_defeat_mobs(mobs)
	await _move_to(player, _point(alive, ^"%Extraction"))
	alive.finish(true)
	alive.finish(false)
	alive.finish(true)
	var extraction: Label = alive.get_node("%HUD").get_node("%Outcome")
	assert_str(extraction.text).starts_with("EXTRACTED")
	assert_bool(extraction.visible and alive.is_inside_tree()).is_true()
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

	await get_tree().create_timer(Dungeon.OUTCOME_HOLD + 0.05).timeout
	var hub: MarketHub = mount.get_child(0) as MarketHub
	assert_object(hub).is_not_null()
	if hub != null:
		assert_str(hub.run_recap).contains("4 kills banked")
	assert_int(GameState.xp).is_equal(expected_xp)
	assert_int(GameState.gold).is_equal(expected_gold)

	var dead: Dungeon = _make_dungeon()
	player = dead.get_node("%Player")
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 100
	player.health.damage(damage)
	var defeat: Label = dead.get_node("%HUD").get_node("%Outcome")
	assert_bool(defeat.visible).is_false()
	dead.finish(false)
	assert_str(defeat.text).starts_with("RUN LOST")
	assert_bool(defeat.visible).is_true()
	player.use_tonic()
	assert_int(player.health.current).is_equal(0)
	assert_int(GameState.xp).is_equal(expected_xp)
	assert_int(GameState.gold).is_equal(expected_gold)

	GameState.xp = original_xp
	GameState.gold = original_gold
	GameState.reputation.assign(original_reputation)
	GameState.fresh_proof.assign(original_proof)
	GameState.active_contract = original_contract
	GameState.active_fixture_id = original_fixture
	GameState.last_run_seed = original_seed
	SceneRouter._mount = original_mount
	SceneRouter._current = original_scene
	if save_exists:
		var file: FileAccess = FileAccess.open(SaveManager.PATH, FileAccess.WRITE)
		file.store_buffer(original_save)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.PATH))


func _make_dungeon() -> Dungeon:
	var config: RunConfig = RunConfig.new()
	config.dungeon = DEFINITION
	config.seed = 42
	var dungeon: Dungeon = auto_free(DUNGEON_SCENE.instantiate()) as Dungeon
	dungeon.configure(config)
	add_child(dungeon)
	return dungeon


func _move_to(player: Player, point: Vector3) -> void:
	player.position = point
	for frame: int in range(4):
		await get_tree().physics_frame


func _point(dungeon: Dungeon, path: NodePath) -> Vector3:
	return (dungeon.get_node(path) as Node3D).global_position


func _defeat_mobs(mobs: Node3D) -> void:
	var damage: DamageInfo = DamageInfo.new()
	damage.amount = 100
	for mob: Mob in mobs.get_children():
		mob.health.damage(damage)
