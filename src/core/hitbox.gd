class_name Hitbox
extends Area3D

signal swung(origin: Vector3, direction: Vector3)
signal hit_confirmed(position: Vector3, direction: Vector3, amount: int, lethal: bool)

@export var damage: DamageInfo

@onready var _reach: CollisionShape3D = $CollisionShape3D


func strike(facing: Vector3 = Vector3.ZERO, wielder: CollisionObject3D = null) -> void:
	if damage == null:
		return
	swung.emit(global_position + Vector3.UP * 0.9, facing)
	var hit_health: Array[HealthComponent] = []
	for area: Area3D in get_overlapping_areas():
		var target: Hurtbox = area as Hurtbox
		if target != null and target.health != null and not hit_health.has(target.health):
			if not _has_contact(target, facing):
				continue
			if wielder != null and not _has_line_of_sight(target, wielder):
				continue
			hit_health.append(target.health)
			var previous: int = target.health.current
			var contact: Vector3 = target.global_position + Vector3.UP * 0.85
			target.receive(damage)
			var current: int = target.health.current
			if current < previous:
				var offset: Vector3 = (target.global_position - global_position).slide(Vector3.UP)
				hit_confirmed.emit(contact, offset.normalized(), previous - current, current == 0)


func _has_contact(target: Hurtbox, facing: Vector3) -> bool:
	var center: Vector3 = _reach.global_position
	var radius: float = (_reach.shape as SphereShape3D).radius
	for child: Node in target.get_children():
		var collider := child as CollisionShape3D
		if collider == null or collider.disabled:
			continue
		var local_center: Vector3 = collider.to_local(center)
		var closest: Vector3
		if collider.shape is BoxShape3D:
			var half_size: Vector3 = (collider.shape as BoxShape3D).size * 0.5
			closest = local_center.clamp(-half_size, half_size)
		elif collider.shape is CapsuleShape3D:
			var capsule := collider.shape as CapsuleShape3D
			var half_segment: float = capsule.height * 0.5 - capsule.radius
			var axis_point := Vector3(0, clampf(local_center.y, -half_segment, half_segment), 0)
			closest = axis_point + (local_center - axis_point).limit_length(capsule.radius)
		else:
			continue
		var offset: Vector3 = collider.to_global(closest) - center
		if offset.length_squared() > radius * radius:
			continue
		var planar: Vector3 = offset.slide(Vector3.UP)
		if (
			facing.is_zero_approx()
			or planar.is_zero_approx()
			or facing.dot(planar.normalized()) >= 0.35
		):
			return true
	return false


func _has_line_of_sight(target: Hurtbox, wielder: CollisionObject3D) -> bool:
	var height := Vector3.UP * 0.75
	var query := PhysicsRayQueryParameters3D.create(
		global_position + height, target.global_position + height, 1, [wielder.get_rid()]
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == target.get_parent()
