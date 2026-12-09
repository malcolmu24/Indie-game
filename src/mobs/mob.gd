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
var _visual: CreatureVisual
var _elapsed: float


func _ready() -> void:
	if definition != null and health != null:
		health.maximum = definition.max_health
		health.current = definition.max_health
		health.depleted.connect(_on_depleted)
		_hit.amount = definition.attack_damage
		if definition.movement != MobDef.Movement.DIRECT:
			_visual = CreatureVisual.new()
			_visual.build(definition.movement)
			add_child(_visual)
			var hurtbox := get_node_or_null("Hurtbox") as Hurtbox
			if hurtbox != null:
				var fallback := hurtbox.get_node("CollisionShape3D") as CollisionShape3D
				fallback.disabled = true
				_visual.build_hurt_shapes(hurtbox)
			if capsule != null:
				capsule.hide()
		elif capsule != null:
			_material = StandardMaterial3D.new()
			_material.albedo_color = definition.placeholder_color
			capsule.material_override = _material
			if definition.lunge_speed == 0.0:
				capsule.scale = Vector3(1.23, 1.0, 1.23)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	var speed: float = velocity.length()
	velocity = Vector3.ZERO
	_update_combat(delta)
	if _visual != null:
		_visual.pose(_phase, _elapsed, speed / definition.chase_speed)
		_visual.update_hurt_shapes()


func _update_combat(delta: float) -> void:
	if target == null or health.current <= 0 or target.health.current <= 0:
		return
	var offset: Vector3 = (target.global_position - global_position).slide(Vector3.UP)
	_time_left -= delta
	match _phase:
		Phase.CHASE:
			if not _in_room(target.global_position):
				return
			if _visual != null and not offset.is_zero_approx():
				_visual.rotation.y = atan2(-offset.x, -offset.z)
			var clear_path: bool = _has_clear_strike()
			if (
				offset.length() <= definition.attack_reach + definition.lunge_speed * 0.1
				and clear_path
			):
				_aim = offset.normalized()
				_set_phase(Phase.WINDUP, definition.windup_seconds)
			else:
				var heading: Vector3 = _chase_heading(offset)
				_advance(_approach_velocity(heading, clear_path), delta)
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
			if (
				definition.movement == MobDef.Movement.SKIRMISH
				and _time_left > definition.recovery_seconds * 0.45
			):
				_advance(-_aim * definition.chase_speed, delta)
			if _time_left <= 0.0:
				_set_phase(Phase.CHASE, 0.0)


func _approach_velocity(offset: Vector3, allow_lateral: bool = true) -> Vector3:
	var forward: Vector3 = offset.normalized()
	var side: Vector3 = forward.cross(Vector3.UP)
	var lateral: float = 0.0
	var pace: float = 1.0
	match definition.movement:
		MobDef.Movement.POUNCE:
			lateral = 0.82 * sin(_elapsed * 7.0)
		MobDef.Movement.SHAMBLE:
			pace = 0.77 + 0.23 * sin(_elapsed * 8.0)
			lateral = 0.16 * sin(_elapsed * 4.0)
		MobDef.Movement.STRAFE:
			lateral = 0.88 if sin(_elapsed * 2.4) >= 0.0 else -0.88
		MobDef.Movement.SCURRY:
			lateral = 0.95 * sin(_elapsed * 17.0)
			pace = 0.75 + 0.25 * sin(_elapsed * 13.0)
		MobDef.Movement.STOMP:
			pace = 0.7 + 0.3 * cos(_elapsed * 5.0)
	if not allow_lateral:
		lateral = 0.0
	return (forward * (1.0 - absf(lateral) * 0.6) + side * lateral) * pace * definition.chase_speed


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
