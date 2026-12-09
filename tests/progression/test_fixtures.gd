extends GdUnitTestSuite

const DUNGEON: DungeonDef = preload("res://data/dungeons/demo_dungeon.tres")
const LEONA: PersuasionConfig = preload("res://data/factions/leona_persuasion.tres")
const LEONA_FACTION: FactionDef = preload("res://data/factions/margin_office.tres")


func before_test() -> void:
	GameState.reset_state()


func after_test() -> void:
	GameState.reset_state()


func test_low_and_high_reputation_fixtures_drive_spinner_odds() -> void:
	assert_bool(FixtureLoader.apply_by_id(&"low_reputation")).is_true()
	var low_rep: int = GameState.reputation_for(LEONA_FACTION.faction_id)
	assert_int(low_rep).is_equal(0)
	assert_int(GameState.rank()).is_equal(1)
	assert_bool(GameState.can_negotiate_with(LEONA_FACTION.faction_id)).is_false()
	assert_int(SpinnerMath.target_bins(LEONA, low_rep)).is_equal(1500)
	assert_float(SpinnerMath.section_degrees(1500)).is_equal_approx(54.0, 0.0001)

	assert_bool(FixtureLoader.apply_by_id(&"leona_first_clear")).is_true()
	var first_clear_rep: int = GameState.reputation_for(LEONA_FACTION.faction_id)
	assert_int(first_clear_rep).is_equal(20)
	assert_int(GameState.rank()).is_equal(2)
	assert_bool(GameState.can_negotiate_with(LEONA_FACTION.faction_id)).is_true()
	assert_int(SpinnerMath.target_bins(LEONA, first_clear_rep)).is_equal(2000)
	assert_float(SpinnerMath.section_degrees(2000)).is_equal_approx(72.0, 0.0001)

	assert_bool(FixtureLoader.apply_by_id(&"high_reputation")).is_true()
	var high_rep: int = GameState.reputation_for(LEONA_FACTION.faction_id)
	assert_int(high_rep).is_equal(100)
	assert_int(GameState.rank()).is_equal(4)
	assert_bool(GameState.can_negotiate_with(LEONA_FACTION.faction_id)).is_true()
	assert_int(SpinnerMath.target_bins(LEONA, high_rep)).is_equal(6800)
	assert_float(SpinnerMath.section_degrees(6800)).is_equal_approx(244.8, 0.0001)


func test_all_skitter_and_all_brute_fixtures_complete_clear_contract() -> void:
	for case: Dictionary in [
		{"fixture": &"all_skitter_run", "mob_id": &"spider"},
		{"fixture": &"all_brute_run", "mob_id": &"troll"},
	]:
		assert_bool(FixtureLoader.apply_by_id(case["fixture"])).is_true()
		assert_object(GameState.active_contract).is_not_null()
		var preview: Dictionary = MobSpawner.preview_run(GameState.resolve_run_seed(), DUNGEON)
		var tracker: ContractTracker = ContractTracker.new()
		tracker.definition = GameState.active_contract
		var spawned: int = 0
		for room_id: int in DUNGEON.room_ids:
			for mob: MobDef in preview[room_id]:
				assert_str(String(mob.mob_id)).is_equal(String(case["mob_id"]))
				spawned += 1
				if spawned <= 4:
					tracker.record_kill([mob.mob_id])
		assert_int(spawned).is_equal(6)
		assert_bool(tracker.completed(true)).is_true()


func test_cmdline_fixture_and_seed_override() -> void:
	var args: PackedStringArray = PackedStringArray(["--fixture=high_reputation", "--seed=999"])
	assert_bool(FixtureLoader.apply_cmdline_args(args)).is_true()
	assert_str(String(GameState.active_fixture_id)).is_equal("high_reputation")
	assert_int(GameState.reputation_for(LEONA_FACTION.faction_id)).is_equal(100)
	assert_int(GameState.resolve_run_seed()).is_equal(999)


func test_fixture_session_does_not_overwrite_player_save() -> void:
	var save_path: String = ProjectSettings.globalize_path(SaveManager.PATH)
	var had_existing: bool = FileAccess.file_exists(SaveManager.PATH)
	var previous_contents: String = (
		FileAccess.get_file_as_string(SaveManager.PATH) if had_existing else ""
	)
	GameState.xp = 12
	GameState.gold = 34
	assert_int(SaveManager.save_game()).is_equal(OK)

	assert_bool(FixtureLoader.apply_by_id(&"high_reputation")).is_true()
	assert_int(SaveManager.save_game()).is_equal(OK)
	assert_int(SaveManager.save_to_path(SaveManager.PATH)).is_equal(OK)

	GameState.reset_state()
	assert_int(SaveManager.load_game()).is_equal(OK)
	assert_int(GameState.xp).is_equal(12)
	assert_int(GameState.gold).is_equal(34)

	if had_existing:
		var restore: FileAccess = FileAccess.open(SaveManager.PATH, FileAccess.WRITE)
		restore.store_string(previous_contents)
		restore.close()
	else:
		DirAccess.remove_absolute(save_path)


func test_cleared_hub_seed_input_resets_forced_run_seed() -> void:
	var hub_script: Script = load("res://src/ui/hub.gd")
	const FIXTURE: ProgressionFixture = preload("res://data/fixtures/all_skitter_run.tres")
	assert_bool(FixtureLoader.apply_by_id(&"all_skitter_run")).is_true()
	assert_int(GameState.forced_run_seed).is_equal(FIXTURE.run_seed)
	assert_int(hub_script.call("resolve_seed_input", "77")).is_equal(77)
	assert_int(hub_script.call("resolve_seed_input", "   ")).is_equal(-1)
	assert_int(GameState.forced_run_seed).is_equal(-1)
