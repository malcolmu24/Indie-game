extends SceneTree

var _ids: Dictionary[String, String] = {}
var _contracts: Array[Dictionary] = []
var _checked: int = 0
var _failed: bool = false
var _ui_font: Font = load(NarrativeCopy.UI_FONT_PATH)


func _initialize() -> void:
	_check_directory("res://data")
	_check_contract_factions()
	print("Validated %d data resources" % _checked)
	quit(1 if _failed or _checked == 0 else 0)


func _check_directory(path: String) -> void:
	for directory: String in DirAccess.get_directories_at(path):
		_check_directory(path.path_join(directory))
	for file: String in DirAccess.get_files_at(path):
		if file.get_extension() != "tres":
			continue
		var resource_path: String = path.path_join(file)
		var resource: Resource = ResourceLoader.load(resource_path)
		if resource == null:
			_fail("Cannot load %s" % resource_path)
			continue
		_checked += 1
		_check_resource(resource, resource_path)


func _check_resource(resource: Resource, resource_path: String) -> void:
	for field: String in [
		"mob_id",
		"contract_id",
		"faction_id",
		"territory_id",
		"item_id",
		"option_id",
		"ramp_id",
		"dialogue_id",
		"copy_id",
		"notice_id",
		"fixture_id",
	]:
		if field in resource and not (resource is ContractDef and field == "faction_id"):
			_check_id(field, String(resource.get(field)), resource_path)
	if resource is DungeonDef:
		_check_dungeon(resource, resource_path)
	elif resource is SpawnTable and (resource.mobs.is_empty() or resource.mobs.has(null)):
		_fail("Missing mob definitions: %s" % resource_path)
	elif resource is SlayerRank and not resource.is_monotonic():
		_fail("Non-monotonic or mismatched rank thresholds/names: %s" % resource_path)
	elif resource is ContractDef:
		_check_contract(resource, resource_path)
	elif resource is FactionDef:
		_check_faction(resource, resource_path)
	elif resource is ProgressionFixture:
		_check_fixture(resource, resource_path)
	elif resource is BossDialogueDef or resource is ContractCopyDef or resource is TradeNoticeDef:
		_check_copy(resource, resource_path)
	elif resource is AppearanceCatalog:
		_check_appearance_catalog(resource, resource_path)
	elif resource is CharacterAppearance:
		var catalog: AppearanceCatalog = ResourceLoader.load(
			"res://data/character/appearance_catalog.tres"
		)
		if catalog == null or not catalog.is_valid_appearance(resource):
			_fail("Invalid CharacterAppearance: %s" % resource_path)


func _check_dungeon(dungeon: DungeonDef, resource_path: String) -> void:
	if dungeon.spawn_table == null:
		_fail("Missing spawn table: %s" % resource_path)
	if dungeon.room_ids.is_empty() or dungeon.mobs_per_room < 1:
		_fail("Dungeon must have rooms and at least 1 mob per room: %s" % resource_path)


func _check_contract(contract: ContractDef, resource_path: String) -> void:
	if contract.kill_quota < 1 or contract.min_rank < 1:
		_fail("Invalid contract bounds: %s" % resource_path)
	if contract.faction_id.is_empty():
		_fail("Missing faction_id in contract: %s" % resource_path)
	_contracts.append({"faction_id": String(contract.faction_id), "path": resource_path})


func _check_faction(faction: FactionDef, resource_path: String) -> void:
	if faction.boss_name.is_empty() or faction.negotiation == null or faction.territories.has(null):
		_fail("Faction missing boss_name, negotiation, or territory: %s" % resource_path)


func _check_fixture(fixture: ProgressionFixture, resource_path: String) -> void:
	if fixture.run_seed < -1:
		_fail("Fixture run_seed must be >= -1: %s" % resource_path)
	for faction_key: String in fixture.reputation:
		var value: int = fixture.reputation[faction_key]
		if value < 0 or value > 100:
			_fail("Fixture reputation out of 0..100 for '%s' in %s" % [faction_key, resource_path])
	for proof_key: String in fixture.fresh_proof:
		if fixture.fresh_proof[proof_key] < 0:
			_fail("Fixture fresh_proof negative for '%s' in %s" % [proof_key, resource_path])


func _check_contract_factions() -> void:
	for entry: Dictionary in _contracts:
		var key: String = "faction_id:%s" % entry["faction_id"]
		if not _ids.has(key):
			_fail(
				(
					"Contract references unknown faction '%s': %s"
					% [entry["faction_id"], entry["path"]]
				)
			)


func _check_appearance_catalog(catalog: AppearanceCatalog, path: String) -> void:
	for field: StringName in CharacterAppearance.FIELDS:
		if catalog.ids_for(field).is_empty():
			_fail("Empty catalog category '%s' in %s" % [String(field), path])


func _check_copy(copy: Resource, path: String) -> void:
	for problem: String in NarrativeCopy.problems(copy, _ui_font):
		_fail("%s in %s" % [problem, path])
	var linked: Resource = null
	if copy is BossDialogueDef:
		linked = copy.faction
	elif copy is ContractCopyDef:
		linked = copy.contract
	elif copy is TradeNoticeDef:
		linked = copy.territory
	if linked == null:
		_fail("Copy is not linked to its definition: %s" % path)


func _check_id(field: String, id: String, path: String) -> void:
	var key: String = "%s:%s" % [field, id]
	if id.is_empty() or _ids.has(key):
		_fail("Empty or duplicate ID '%s' in %s" % [key, path])
	_ids[key] = path


func _fail(message: String) -> void:
	push_error(message)
	_failed = true
