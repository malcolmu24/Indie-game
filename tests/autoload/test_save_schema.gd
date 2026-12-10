extends GdUnitTestSuite


func test_accepts_current_schema_and_rejects_invalid_values() -> void:
	var appearance: Dictionary = GameState.APPEARANCE_CATALOG.default_appearance().to_dict()
	var snapshot: Dictionary = {
		"version": SaveManager.VERSION,
		"xp": 40.0,
		"gold": 25.0,
		"reputation": {"margin_office": 20.0},
		"fresh_proof": {"margin_office": 1.0},
		"owned_items": ["margin_coat"],
		"territory_owners": {},
		"appearance": appearance,
	}
	assert_bool(SaveManager.is_current_schema(snapshot)).is_true()
	snapshot.fresh_proof = {"margin_office": -1}
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.erase("fresh_proof")
	assert_bool(SaveManager.is_current_schema(snapshot)).is_true()
	snapshot.leona_deal_signed = "true"
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.leona_deal_signed = true
	assert_bool(SaveManager.is_current_schema(snapshot)).is_true()
	snapshot.gold = -1
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.gold = 25

	snapshot.version = SaveManager.VERSION + 1
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.version = SaveManager.VERSION

	var bad_appearance: Dictionary = appearance.duplicate()
	bad_appearance["outerwear_id"] = "nonexistent_coat"
	snapshot["appearance"] = bad_appearance
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()

	snapshot.erase("appearance")
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()


func test_migrates_v1_snapshot_with_default_appearance() -> void:
	var v1_snapshot: Dictionary = {
		"version": 1,
		"xp": 15.0,
		"gold": 10.0,
		"reputation": {"margin_office": 5.0},
		"owned_items": [],
		"territory_owners": {},
	}
	var migrated: Variant = SaveManager.migrate_snapshot(v1_snapshot)
	assert_bool(SaveManager.is_current_schema(migrated)).is_true()
	var dict: Dictionary = migrated
	assert_int(int(dict["version"])).is_equal(SaveManager.VERSION)
	assert_dict(dict["appearance"]).is_equal(
		GameState.APPEARANCE_CATALOG.default_appearance().to_dict()
	)


func test_save_and_load_round_trips_character_appearance() -> void:
	var test_path: String = "user://test_appearance_save.json"
	var original: CharacterAppearance = GameState.appearance.duplicate_appearance()
	var original_negotiation: bool = GameState.negotiation_resolved
	var original_signing: bool = GameState.leona_deal_signed
	var original_demo_end: bool = GameState.demo_end_seen
	var custom: CharacterAppearance = CharacterAppearance.new()
	custom.body_type = "body_broad"
	custom.skin_tone = "skin_clay_deep"
	custom.head_id = "head_courier_cap"
	custom.face_preset = "face_weathered"
	custom.outerwear_id = "outer_margin_coat"
	custom.legs_id = "legs_tailored_slacks"
	custom.footwear_id = "foot_arcade_loafers"
	custom.palette_id = "palette_ember"

	GameState.set_appearance(custom)
	GameState.negotiation_resolved = true
	GameState.leona_deal_signed = true
	GameState.demo_end_seen = true
	assert_int(SaveManager.save_to_path(test_path)).is_equal(OK)

	GameState.set_appearance(GameState.APPEARANCE_CATALOG.default_appearance())
	GameState.negotiation_resolved = false
	GameState.leona_deal_signed = false
	GameState.demo_end_seen = false
	assert_bool(GameState.appearance.equals(custom)).is_false()

	assert_int(SaveManager.load_from_path(test_path)).is_equal(OK)
	assert_bool(GameState.appearance.equals(custom)).is_true()
	assert_bool(GameState.negotiation_resolved and GameState.demo_end_seen).is_true()
	assert_bool(GameState.leona_deal_signed).is_true()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	GameState.set_appearance(original)
	GameState.negotiation_resolved = original_negotiation
	GameState.leona_deal_signed = original_signing
	GameState.demo_end_seen = original_demo_end
