class_name MobDef
extends Resource

@export var mob_id: StringName
@export var scene: PackedScene
@export_range(1, 10000) var max_health: int = 1
@export var tags: Array[StringName] = []
@export var placeholder_color: Color = Color("#b6ab61")
