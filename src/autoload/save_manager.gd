extends Node

const PATH: String = "user://save.json"
const VERSION: int = 2


func save_game() -> Error:
	return save_to_path(PATH)


func save_to_path(path: String) -> Error:
	if path == PATH and not GameState.active_fixture_id.is_empty():
		return OK
	var file: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var current_appearance: CharacterAppearance = GameState.APPEARANCE_CATALOG.sanitize(
		GameState.appearance
	)
	var snapshot: Dictionary = {
		"version": VERSION,
		"xp": GameState.xp,
		"gold": GameState.gold,
		"reputation": GameState.reputation,
		"fresh_proof": GameState.fresh_proof,
		"owned_items": GameState.owned_items,
		"territory_owners": GameState.territory_owners,
		"negotiation_resolved": GameState.negotiation_resolved,
		"leona_deal_signed": GameState.leona_deal_signed,
		"demo_end_seen": GameState.demo_end_seen,
		"appearance": current_appearance.to_dict(),
	}
	file.store_string(JSON.stringify(snapshot))
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		return error
	return DirAccess.rename_absolute(path + ".tmp", path)


func load_game() -> Error:
	return load_from_path(PATH)


func load_from_path(path: String) -> Error:
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var migrated: Variant = migrate_snapshot(decoded)
	if not is_current_schema(migrated):
		return ERR_INVALID_DATA
	var snapshot: Dictionary = migrated
	GameState.xp = int(snapshot.xp)
	GameState.gold = int(snapshot.gold)
	GameState.reputation.assign(snapshot.reputation)
	GameState.fresh_proof.clear()
	if snapshot.has("fresh_proof"):
		GameState.fresh_proof.assign(snapshot.fresh_proof)
	GameState.owned_items.assign(snapshot.owned_items)
	GameState.territory_owners.assign(snapshot.territory_owners)
	GameState.negotiation_resolved = snapshot.get("negotiation_resolved", false)
	GameState.leona_deal_signed = snapshot.get(
		"leona_deal_signed",
		(
			GameState.negotiation_resolved
			and (
				GameState.territory_owners.get(String(GameState.GLASS_MILE.territory_id), "")
				== String(GameState.LEONA.faction_id)
			)
		)
	)
	GameState.demo_end_seen = snapshot.get("demo_end_seen", false)
	GameState.set_appearance(CharacterAppearance.from_dict(snapshot.appearance))
	return OK


func migrate_snapshot(data: Variant) -> Variant:
	if not data is Dictionary:
		return data
	var snapshot: Dictionary = data
	if snapshot.get("version") == 1 and _has_valid_v1_fields(snapshot):
		var upgraded: Dictionary = snapshot.duplicate(true)
		upgraded["version"] = VERSION
		upgraded["appearance"] = GameState.APPEARANCE_CATALOG.default_appearance().to_dict()
		return upgraded
	return data


func is_current_schema(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var snapshot: Dictionary = data
	if snapshot.get("version") != VERSION:
		return false
	if not _has_valid_v1_fields(snapshot):
		return false
	return GameState.APPEARANCE_CATALOG.is_valid_appearance_dict(snapshot.get("appearance"))


func _has_valid_v1_fields(snapshot: Dictionary) -> bool:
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
	for field: String in ["negotiation_resolved", "leona_deal_signed", "demo_end_seen"]:
		if snapshot.has(field) and not snapshot[field] is bool:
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
