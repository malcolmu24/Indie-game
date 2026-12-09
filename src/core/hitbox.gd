class_name Hitbox
extends Area3D

signal swung(origin: Vector3, direction: Vector3)
signal hit_confirmed(position: Vector3, direction: Vector3, amount: int, lethal: bool)

@export var damage: DamageInfo


func strike(direction: Vector3 = Vector3.FORWARD) -> void:
	if damage == null:
		return
	swung.emit(global_position + Vector3.UP * 0.9, direction)
	var hit_health: Array[HealthComponent] = []
	for area: Area3D in get_overlapping_areas():
		var target: Hurtbox = area as Hurtbox
		if target != null and target.health != null and not hit_health.has(target.health):
			hit_health.append(target.health)
			var previous: int = target.health.current
			var contact: Vector3 = target.global_position + Vector3.UP * 0.85
			target.receive(damage)
			var current: int = target.health.current
			if current < previous:
				var outward: Vector3 = (target.global_position - global_position).normalized()
				hit_confirmed.emit(contact, outward, previous - current, current == 0)
