class_name MobDef
extends Resource

enum Movement { DIRECT, POUNCE, SHAMBLE, STRAFE, SCURRY, SKIRMISH, STOMP }

@export var mob_id: StringName
@export var scene: PackedScene
@export_range(1, 10000) var max_health: int = 1
@export var tags: Array[StringName] = []
@export var placeholder_color: Color = Color("#b6ab61")
@export var chase_speed: float = 3.4
@export var attack_damage: int = 15
@export var attack_reach: float = 1.1
@export var windup_seconds: float = 0.4
@export var recovery_seconds: float = 0.65
@export var lunge_speed: float = 6.0
@export var movement: Movement = Movement.DIRECT
