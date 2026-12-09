extends GdUnitTestSuite


func test_accepts_current_schema_and_rejects_invalid_values() -> void:
	var snapshot: Dictionary = {
		"version": 1,
		"xp": 40.0,
		"gold": 25.0,
		"reputation": {"margin_office": 20.0},
		"fresh_proof": {"margin_office": 1.0},
		"owned_items": ["margin_coat"],
		"territory_owners": {},
	}
	assert_bool(SaveManager.is_current_schema(snapshot)).is_true()
	snapshot.fresh_proof = {"margin_office": -1}
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.erase("fresh_proof")
	assert_bool(SaveManager.is_current_schema(snapshot)).is_true()
	snapshot.gold = -1
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
	snapshot.gold = 25
	snapshot.version = 2
	assert_bool(SaveManager.is_current_schema(snapshot)).is_false()
