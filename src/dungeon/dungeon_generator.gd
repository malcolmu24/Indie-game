class_name DungeonGenerator
extends RefCounted


static func rooms_for(dungeon: DungeonDef) -> Array[int]:
	return dungeon.room_ids.duplicate()
