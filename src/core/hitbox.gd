class_name Hitbox
extends Area3D

signal swung(origin: Vector3, direction: Vector3)
signal hit_confirmed(position: Vector3, direction: Vector3, amount: int, lethal: bool)

@export var damage: DamageInfo


func strike(facing: Vector3 = Vector3.ZERO, wielder: CollisionObject3D = null) -> void:
	if damage == null:
		return
	swung.emit(global_position + Vector3.UP * 0.9, facing)
	var hit_health: Array[HealthComponent] = []
	for area: Area3D in get_overlapping_areas():
		var target: Hurtbox = area as Hurtbox
		if target != null and target.health != null and not hit_health.has(target.health):
			var offset: Vector3 = (target.global_position - global_position).slide(Vector3.UP)
			if not facing.is_zero_approx() and facing.dot(offset.normalized()) < 0.35:
				continue
			if wielder != null and not _has_line_of_sight(target, wielder):
				continue
			hit_health.append(target.health)
			var previous: int = target.health.current
			var contact: Vector3 = target.global_position + Vector3.UP * 0.85
			target.receive(damage)
			var current: int = target.health.current
			if current < previous:
				hit_confirmed.emit(contact, offset.normalized(), previous - current, current == 0)


func _has_line_of_sight(target: Hurtbox, wielder: CollisionObject3D) -> bool:
	var height := Vector3.UP * 0.75
	var query := PhysicsRayQueryParameters3D.create(
		global_position + height, target.global_position + height, 1, [wielder.get_rid()]
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == target.get_parent()
