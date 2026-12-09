class_name MobSpawner
extends RefCounted

var _rolled_rooms: Dictionary = {}


func enter_room(run_seed: int, room_id: int, table: SpawnTable, slots: int) -> Array[MobDef]:
	var picks: Array[MobDef] = []
	if _rolled_rooms.has(room_id) or table == null or table.mobs.is_empty():
		return picks
	_rolled_rooms[room_id] = true
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = ("%d:%d" % [run_seed, room_id]).sha256_text().substr(0, 15).hex_to_int()
	for slot: int in slots:
		picks.append(table.mobs[rng.randi_range(0, table.mobs.size() - 1)])
	return picks
