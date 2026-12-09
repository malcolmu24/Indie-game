class_name DungeonDef
extends Resource

@export var spawn_table: SpawnTable
@export var room_ids: Array[int] = []
@export_range(0, 100) var mobs_per_room: int = 2
@export_range(0, 10000) var extraction_xp: int
@export_range(0, 10000) var xp_per_kill: int
@export_range(0, 10000) var extraction_gold: int
