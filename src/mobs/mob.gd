class_name Mob
extends CharacterBody3D

signal defeated(tags: Array[StringName])

enum Phase { CHASE, WINDUP, STRIKE, RECOVERY }

@export var definition: MobDef
@export var health: HealthComponent
@export var navigation: NavigationAgent3D
@export var capsule: MeshInstance3D

var target: Player
var chase_bounds: Rect2
var _phase: Phase = Phase.CHASE
var _time_left: float
var _aim: Vector3
var _struck: bool
var _hit: DamageInfo = DamageInfo.new()
var _material: StandardMaterial3D


func _ready() -> void:
	if definition != null and health != null:
		health.maximum = definition.max_health
		health.current = definition.max_health
		health.depleted.connect(_on_depleted)
		_hit.amount = definition.attack_damage
		if capsule != null:
			_material = StandardMaterial3D.new()
			_material.albedo_color = definition.placeholder_color
			capsule.material_override = _material
			if definition.lunge_speed == 0.0:
				capsule.scale = Vector3(1.23, 1.0, 1.23)


func _physics_process(delta: float) -> void:
	if target == null or health.current <= 0 or target.health.current <= 0:
		return
	var offset: Vector3 = (target.global_position - global_position).slide(Vector3.UP)
	_time_left -= delta
	match _phase:
		Phase.CHASE:
			if not _in_room(target.global_position):
				return
			if offset.length() <= definition.attack_reach + definition.lunge_speed * 0.1:
				_aim = offset.normalized()
				_set_phase(Phase.WINDUP, definition.windup_seconds)
			else:
				_advance(_chase_heading(offset) * definition.chase_speed, delta)
		Phase.WINDUP:
			if _time_left <= 0.0:
				_struck = false
				_set_phase(Phase.STRIKE, 0.16)
		Phase.STRIKE:
			if definition.lunge_speed > 0.0:
				_advance(_aim * definition.lunge_speed, delta)
			offset = (target.global_position - global_position).slide(Vector3.UP)
			if (
				not _struck
				and offset.length() <= definition.attack_reach
				and offset.normalized().dot(_aim) >= 0.25
				and _has_clear_strike()
			):
				_struck = true
				target.health.damage(_hit)
			if _time_left <= 0.0:
				_set_phase(Phase.RECOVERY, definition.recovery_seconds)
		Phase.RECOVERY:
			if _time_left <= 0.0:
				_set_phase(Phase.CHASE, 0.0)


func _advance(heading: Vector3, delta: float) -> void:
	var destination: Vector3 = global_position + heading * delta
	if chase_bounds.has_area():
		destination.x = clampf(destination.x, chase_bounds.position.x, chase_bounds.end.x)
		destination.z = clampf(destination.z, chase_bounds.position.y, chase_bounds.end.y)
	velocity = (destination - global_position) / delta
	move_and_slide()
	if chase_bounds.has_area():
		global_position.x = clampf(global_position.x, chase_bounds.position.x, chase_bounds.end.x)
		global_position.z = clampf(global_position.z, chase_bounds.position.y, chase_bounds.end.y)


## Follows the baked navmesh around cover; steers straight at the target without one.
func _chase_heading(offset: Vector3) -> Vector3:
	if navigation == null:
		return offset.normalized()
	navigation.target_position = target.global_position
	var step: Vector3 = (navigation.get_next_path_position() - global_position).slide(Vector3.UP)
	return step.normalized() if step.length() > 0.05 else offset.normalized()


func _in_room(point: Vector3) -> bool:
	return not chase_bounds.has_area() or chase_bounds.has_point(Vector2(point.x, point.z))


func _has_clear_strike() -> bool:
	var height := Vector3.UP * 0.75
	var query := PhysicsRayQueryParameters3D.create(
		global_position + height, target.global_position + height, collision_mask, [get_rid()]
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == target


func _set_phase(phase: Phase, duration: float) -> void:
	_phase = phase
	_time_left = duration
	if _material == null:
		return
	var winding_up: bool = phase == Phase.WINDUP
	_material.albedo_color = Color(1.0, 0.64, 0.2) if winding_up else definition.placeholder_color
	capsule.scale.y = 0.7 if winding_up else 1.0


func _on_depleted() -> void:
	defeated.emit(definition.tags)
	EventBus.mob_killed.emit(definition.tags)
	queue_free()
