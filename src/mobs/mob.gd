class_name Mob
extends CharacterBody3D

@export var definition: MobDef
@export var health: HealthComponent
@export var navigation: NavigationAgent3D


func _ready() -> void:
	if definition != null and health != null:
		health.maximum = definition.max_health
		health.current = definition.max_health
		health.depleted.connect(_on_depleted)


func _on_depleted() -> void:
	EventBus.mob_killed.emit(definition.tags)
	queue_free()
