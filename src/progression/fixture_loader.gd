class_name FixtureLoader
extends RefCounted

const FIXTURE_DIR: String = "res://data/fixtures"


static func list_fixture_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	if not DirAccess.dir_exists_absolute(FIXTURE_DIR):
		return ids
	for file_name: String in DirAccess.get_files_at(FIXTURE_DIR):
		if file_name.get_extension() != "tres":
			continue
		var fixture: ProgressionFixture = (
			ResourceLoader.load(FIXTURE_DIR.path_join(file_name)) as ProgressionFixture
		)
		if fixture != null and not fixture.fixture_id.is_empty():
			ids.append(fixture.fixture_id)
	ids.sort()
	return ids


static func load_fixture(fixture_id: StringName) -> ProgressionFixture:
	if fixture_id.is_empty():
		return null
	var direct_path: String = FIXTURE_DIR.path_join("%s.tres" % String(fixture_id))
	if ResourceLoader.exists(direct_path):
		var direct: ProgressionFixture = ResourceLoader.load(direct_path) as ProgressionFixture
		if direct != null and direct.fixture_id == fixture_id:
			return direct
	if not DirAccess.dir_exists_absolute(FIXTURE_DIR):
		return null
	for file_name: String in DirAccess.get_files_at(FIXTURE_DIR):
		if file_name.get_extension() != "tres":
			continue
		var candidate: ProgressionFixture = (
			ResourceLoader.load(FIXTURE_DIR.path_join(file_name)) as ProgressionFixture
		)
		if candidate != null and candidate.fixture_id == fixture_id:
			return candidate
	return null


static func apply_fixture(fixture: ProgressionFixture) -> bool:
	if fixture == null:
		return false
	GameState.reset_state()
	GameState.xp = maxi(fixture.xp, 0)
	GameState.gold = maxi(fixture.gold, 0)
	for faction_key: String in fixture.reputation:
		GameState.reputation[faction_key] = clampi(fixture.reputation[faction_key], 0, 100)
	for proof_key: String in fixture.fresh_proof:
		GameState.fresh_proof[proof_key] = maxi(fixture.fresh_proof[proof_key], 0)
	GameState.owned_items.assign(fixture.owned_items)
	GameState.territory_owners.assign(fixture.territory_owners)
	GameState.active_contract = fixture.active_contract
	GameState.forced_run_seed = fixture.run_seed
	GameState.active_fixture_id = fixture.fixture_id
	return true


static func apply_by_id(fixture_id: StringName) -> bool:
	var fixture: ProgressionFixture = load_fixture(fixture_id)
	return apply_fixture(fixture)


static func parse_cmdline_args(args: PackedStringArray) -> Dictionary:
	var parsed: Dictionary = {}
	for raw_arg: String in args:
		if raw_arg.begins_with("--fixture="):
			var value: String = raw_arg.trim_prefix("--fixture=").strip_edges()
			if not value.is_empty():
				parsed["fixture"] = StringName(value)
		elif raw_arg.begins_with("--seed="):
			var seed_text: String = raw_arg.trim_prefix("--seed=").strip_edges()
			if seed_text.is_valid_int():
				var seed_value: int = seed_text.to_int()
				if seed_value >= 0:
					parsed["seed"] = seed_value
	return parsed


static func apply_cmdline_args(args: PackedStringArray) -> bool:
	var parsed: Dictionary = parse_cmdline_args(args)
	var applied: bool = false
	if parsed.has("fixture"):
		applied = apply_by_id(parsed["fixture"])
	if parsed.has("seed"):
		GameState.forced_run_seed = int(parsed["seed"])
		applied = true
	return applied
