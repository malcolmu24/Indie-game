class_name MobSpawner
extends RefCounted

var _rolled_rooms: Dictionary = {}


static func seed_for_slot(run_seed: int, room_id: int, slot_index: int) -> int:
	return ("%d:%d:%d" % [run_seed, room_id, slot_index]).sha256_text().substr(0, 15).hex_to_int()


static func pick_for_slot(
	run_seed: int, room_id: int, slot_index: int, table: SpawnTable
) -> MobDef:
	if table == null or table.mobs.is_empty():
		return null
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_for_slot(run_seed, room_id, slot_index)
	return table.mobs[rng.randi_range(0, table.mobs.size() - 1)]


static func preview_run(run_seed: int, dungeon: DungeonDef) -> Dictionary:
	var result: Dictionary = {}
	if dungeon == null or dungeon.spawn_table == null:
		return result
	var spawner: MobSpawner = MobSpawner.new()
	for room_id: int in DungeonGenerator.rooms_for(dungeon):
		result[room_id] = spawner.enter_room(
			run_seed, room_id, dungeon.spawn_table, dungeon.mobs_per_room
		)
	return result


func enter_room(run_seed: int, room_id: int, table: SpawnTable, slots: int) -> Array[MobDef]:
	var picks: Array[MobDef] = []
	if _rolled_rooms.has(room_id) or table == null or table.mobs.is_empty() or slots <= 0:
		return picks
	for slot_index: int in range(slots):
		picks.append(pick_for_slot(run_seed, room_id, slot_index, table))
	_rolled_rooms[room_id] = picks.duplicate()
	return picks


func has_rolled_room(room_id: int) -> bool:
	return _rolled_rooms.has(room_id)


func spawns_for_room(room_id: int) -> Array[MobDef]:
	if not _rolled_rooms.has(room_id):
		return []
	var stored: Array[MobDef] = _rolled_rooms[room_id]
	return stored.duplicate()
