extends Node

const PATH: String = "user://save.json"
const VERSION: int = 1


func save_game() -> Error:
	var file: FileAccess = FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var snapshot: Dictionary = {
		"version": VERSION,
		"xp": GameState.xp,
		"gold": GameState.gold,
		"reputation": GameState.reputation,
		"fresh_proof": GameState.fresh_proof,
		"owned_items": GameState.owned_items,
		"territory_owners": GameState.territory_owners,
	}
	file.store_string(JSON.stringify(snapshot))
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		return error
	return DirAccess.rename_absolute(PATH + ".tmp", PATH)


func load_game() -> Error:
	if not FileAccess.file_exists(PATH):
		return ERR_FILE_NOT_FOUND
	var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not is_current_schema(decoded):
		return ERR_INVALID_DATA
	var snapshot: Dictionary = decoded
	GameState.xp = int(snapshot.xp)
	GameState.gold = int(snapshot.gold)
	GameState.reputation.assign(snapshot.reputation)
	GameState.fresh_proof.clear()
	if snapshot.has("fresh_proof"):
		GameState.fresh_proof.assign(snapshot.fresh_proof)
	GameState.owned_items.assign(snapshot.owned_items)
	GameState.territory_owners.assign(snapshot.territory_owners)
	return OK


func is_current_schema(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var snapshot: Dictionary = data
	if snapshot.get("version") != VERSION:
		return false
	if (
		not _is_nonnegative_integer(snapshot.get("xp"))
		or not _is_nonnegative_integer(snapshot.get("gold"))
	):
		return false
	var reputation: Variant = snapshot.get("reputation")
	var owned_items: Variant = snapshot.get("owned_items")
	var owners: Variant = snapshot.get("territory_owners")
	if not reputation is Dictionary or not owned_items is Array or not owners is Dictionary:
		return false
	if snapshot.has("fresh_proof") and not _is_valid_proof_map(snapshot.get("fresh_proof")):
		return false
	return _has_valid_collections(reputation, owned_items, owners)


func _is_valid_proof_map(proof: Variant) -> bool:
	if not proof is Dictionary:
		return false
	for key: Variant in proof:
		if not key is String or not _is_nonnegative_integer(proof[key]):
			return false
	return true


func _has_valid_collections(reputation: Dictionary, owned_items: Array, owners: Dictionary) -> bool:
	for key: Variant in reputation:
		if (
			not key is String
			or not _is_nonnegative_integer(reputation[key])
			or int(reputation[key]) > 100
		):
			return false
	for item: Variant in owned_items:
		if not item is String:
			return false
	for key: Variant in owners:
		if not key is String or not owners[key] is String:
			return false
	return true


func _is_nonnegative_integer(value: Variant) -> bool:
	return (
		(value is int or value is float)
		and value >= 0
		and value <= 2147483647
		and floorf(float(value)) == float(value)
	)
