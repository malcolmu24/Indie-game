extends SceneTree

var _ids: Dictionary[String, String] = {}
var _checked: int = 0
var _failed: bool = false


func _initialize() -> void:
	_check_directory("res://data")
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
		for field: String in [
			"mob_id",
			"contract_id",
			"faction_id",
			"territory_id",
			"item_id",
			"option_id",
			"ramp_id",
		]:
			if field in resource and not (resource is ContractDef and field == "faction_id"):
				_check_id(field, String(resource.get(field)), resource_path)
		if resource is DungeonDef and resource.spawn_table == null:
			_fail("Missing spawn table: %s" % resource_path)
		if resource is SpawnTable and (resource.mobs.is_empty() or resource.mobs.has(null)):
			_fail("Missing mob definitions: %s" % resource_path)
		if resource is AppearanceCatalog:
			_check_appearance_catalog(resource, resource_path)
		if resource is CharacterAppearance:
			var catalog: AppearanceCatalog = ResourceLoader.load(
				"res://data/character/appearance_catalog.tres"
			)
			if catalog == null or not catalog.is_valid_appearance(resource):
				_fail("Invalid CharacterAppearance: %s" % resource_path)


func _check_appearance_catalog(catalog: AppearanceCatalog, path: String) -> void:
	for field: StringName in CharacterAppearance.FIELDS:
		if catalog.ids_for(field).is_empty():
			_fail("Empty catalog category '%s' in %s" % [String(field), path])


func _check_id(field: String, id: String, path: String) -> void:
	var key: String = "%s:%s" % [field, id]
	if id.is_empty() or _ids.has(key):
		_fail("Empty or duplicate ID '%s' in %s" % [key, path])
	_ids[key] = path


func _fail(message: String) -> void:
	push_error(message)
	_failed = true
