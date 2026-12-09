class_name Hitbox
extends Area3D

@export var damage: DamageInfo


func strike() -> void:
	if damage == null:
		return
	var hit_health: Array[HealthComponent] = []
	for area: Area3D in get_overlapping_areas():
		var target: Hurtbox = area as Hurtbox
		if target != null and target.health != null and not hit_health.has(target.health):
			hit_health.append(target.health)
			target.receive(damage)
