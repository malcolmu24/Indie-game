extends GdUnitTestSuite

const CATALOG: AppearanceCatalog = preload("res://data/character/appearance_catalog.tres")
const CREATOR_SCENE: PackedScene = preload("res://scenes/ui/CharacterCreator.tscn")


func test_catalog_cycles_sanitizes_and_tracks_hidden_parts() -> void:
	var appearance: CharacterAppearance = CATALOG.default_appearance()
	assert_bool(CATALOG.is_valid_appearance(appearance)).is_true()

	var body_ids: Array[String] = CATALOG.ids_for(&"body_type")
	assert_str(CATALOG.cycle_id(&"body_type", body_ids[0], 1)).is_equal(body_ids[1])
	assert_str(CATALOG.cycle_id(&"body_type", body_ids[0], -1)).is_equal(body_ids[-1])

	var broken: CharacterAppearance = appearance.duplicate_appearance()
	broken.palette_id = "invalid_palette"
	var clean: CharacterAppearance = CATALOG.sanitize(broken)
	assert_str(clean.palette_id).is_equal(appearance.palette_id)

	var hidden_default: Array[StringName] = CATALOG.hidden_base_parts(appearance)
	assert_bool(hidden_default.has(&"torso")).is_true()
	assert_bool(hidden_default.has(&"legs")).is_true()
	assert_bool(hidden_default.has(&"feet")).is_true()
	assert_bool(hidden_default.has(&"hair")).is_false()

	appearance.head_id = "head_courier_cap"
	var hidden_with_cap: Array[StringName] = CATALOG.hidden_base_parts(appearance)
	assert_bool(hidden_with_cap.has(&"hair")).is_true()


func test_creator_only_offers_the_margin_coat_if_owned() -> void:
	var original: CharacterAppearance = GameState.appearance.duplicate_appearance()
	var owned_items: Array[String] = GameState.owned_items.duplicate()
	var coat_id: String = CharacterCreator.MARGIN_COAT.item_id
	GameState.owned_items.erase(coat_id)
	var legacy: CharacterAppearance = original.duplicate_appearance()
	legacy.outerwear_id = coat_id
	GameState.set_appearance(legacy)

	var locked: CharacterCreator = auto_free(CREATOR_SCENE.instantiate()) as CharacterCreator
	add_child(locked)
	assert_str(locked.get_draft().outerwear_id).is_not_equal(coat_id)
	var count: int = CATALOG.outerwear_options.size()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4242
	for index: int in count * 10:
		locked.step_option(&"outerwear_id", 1)
		assert_str(locked.get_draft().outerwear_id).is_not_equal(coat_id)
		locked.randomize_draft(rng)
		assert_str(locked.get_draft().outerwear_id).is_not_equal(coat_id)

	GameState.owned_items.append(coat_id)
	GameState.set_appearance(CATALOG.default_appearance())
	var unlocked: CharacterCreator = auto_free(CREATOR_SCENE.instantiate()) as CharacterCreator
	add_child(unlocked)
	var offered: Array[String] = []
	for index: int in count:
		offered.append(unlocked.get_draft().outerwear_id)
		unlocked.step_option(&"outerwear_id", 1)
	assert_array(offered).contains([coat_id])
	GameState.owned_items.assign(owned_items)
	GameState.set_appearance(original)


func test_creator_steps_randomizes_and_confirms() -> void:
	var original: CharacterAppearance = GameState.appearance.duplicate_appearance()
	var creator: CharacterCreator = auto_free(CREATOR_SCENE.instantiate()) as CharacterCreator
	creator.auto_route = false
	add_child(creator)

	var initial_body: String = creator.get_draft().body_type
	creator.step_option(&"body_type", 1)
	assert_str(creator.get_draft().body_type).is_not_equal(initial_body)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4242
	creator.randomize_draft(rng)
	var randomized: CharacterAppearance = creator.get_draft()
	assert_bool(CATALOG.is_valid_appearance(randomized)).is_true()

	var confirmed_results: Array[CharacterAppearance] = []
	creator.confirmed.connect(
		func(saved: CharacterAppearance) -> void: confirmed_results.append(saved)
	)
	creator.confirm()

	assert_int(confirmed_results.size()).is_equal(1)
	assert_bool(GameState.appearance.equals(randomized)).is_true()
	assert_bool(confirmed_results[0].equals(randomized)).is_true()

	GameState.set_appearance(original)
