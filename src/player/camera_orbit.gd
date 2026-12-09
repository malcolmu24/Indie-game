extends Node3D

const OCCLUDER_GROUP: StringName = &"camera_occluder"
const SOFT_OCCLUDER_GROUP: StringName = &"camera_soft_occluder"
const WALL_TRANSPARENCY: float = 0.8
const FADE_SPEED: float = 6.0

@export var mouse_sensitivity: float = 0.003
@export var stick_speed: float = 2.2

var _original_transparency: Dictionary[MeshInstance3D, float] = {}

@onready var _pitch: Node3D = $Pitch
@onready var _arm: SpringArm3D = $Pitch/SpringArm3D
@onready var _player_rid: RID = (get_parent() as CharacterBody3D).get_rid()


func _ready() -> void:
	_arm.add_excluded_object(_player_rid)
	_exclude_soft_occluders.call_deferred()


func _exclude_soft_occluders() -> void:
	for body: StaticBody3D in get_tree().get_nodes_in_group(SOFT_OCCLUDER_GROUP):
		_arm.add_excluded_object(body.get_rid())


func _exit_tree() -> void:
	for mesh: MeshInstance3D in _original_transparency:
		if is_instance_valid(mesh):
			mesh.transparency = _original_transparency[mesh]
	_original_transparency.clear()


func _unhandled_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and (motion.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		_orbit(motion.screen_relative * mouse_sensitivity)


func _physics_process(delta: float) -> void:
	var look: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	if not look.is_zero_approx():
		_orbit(look * stick_speed * delta)
	_update_wall_fades(delta)


func _orbit(offset: Vector2) -> void:
	rotation.y = wrapf(rotation.y - offset.x, -PI, PI)
	_pitch.rotation.x = clampf(_pitch.rotation.x - offset.y, deg_to_rad(-70), deg_to_rad(-10))


func _update_wall_fades(delta: float) -> void:
	var blockers: Array[MeshInstance3D] = _occluding_meshes()
	for mesh: MeshInstance3D in blockers:
		if not _original_transparency.has(mesh):
			_original_transparency[mesh] = mesh.transparency
	for mesh: MeshInstance3D in _original_transparency.keys():
		if not is_instance_valid(mesh):
			_original_transparency.erase(mesh)
			continue
		var original: float = _original_transparency[mesh]
		var faded: bool = mesh in blockers
		var target: float = maxf(original, WALL_TRANSPARENCY) if faded else original
		if faded and mesh.get_parent().is_in_group(SOFT_OCCLUDER_GROUP):
			mesh.transparency = target
		else:
			mesh.transparency = move_toward(mesh.transparency, target, FADE_SPEED * delta)
		if not faded and mesh.transparency == original:
			_original_transparency.erase(mesh)


func _occluding_meshes() -> Array[MeshInstance3D]:
	var start: Vector3 = _arm.global_position
	# Use the unshortened arm so a collision does not immediately clear the fade.
	var end: Vector3 = start + _arm.global_basis.z * _arm.spring_length
	var excluded: Array[RID] = [_player_rid]
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		start, end, _arm.collision_mask, excluded
	)
	query.hit_from_inside = true
	var meshes: Array[MeshInstance3D] = []
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	while true:
		var hit: Dictionary = space.intersect_ray(query)
		var wall: StaticBody3D = hit.get("collider") as StaticBody3D
		if wall == null:
			break
		if wall.is_in_group(OCCLUDER_GROUP):
			for child: Node in wall.find_children("*", "MeshInstance3D", true, false):
				meshes.append(child as MeshInstance3D)
		excluded.append(wall.get_rid())
		query.exclude = excluded
	return meshes
