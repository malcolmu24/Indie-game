class_name PixelCamera
extends Camera3D

## Orthographic render camera. Follows smoothly in simulation space, then snaps only its own
## translation along the screen-plane axes to the virtual texel grid. Presentation only: never
## feed the snapped position back into gameplay.

@export var target: Node3D
## Camera distance from the target along its view axis, in world units.
@export var follow_distance: float = 20.0
## Exponential follow rate; 0 jumps straight to the target.
@export_range(0.0, 30.0) var follow_rate: float = 8.0
@export var virtual_height: int = PixelGridCanvas.LOGICAL_SIZE.y
@export var snap_enabled: bool = true

## Unsnapped camera position the simulation drives.
var desired_position: Vector3
## Sub-texel offset between desired and snapped positions, in texels (screen x right, y up).
var texel_residual: Vector2 = Vector2.ZERO


func _ready() -> void:
	projection = PROJECTION_ORTHOGONAL
	keep_aspect = KEEP_HEIGHT
	process_priority = 100
	desired_position = global_position
	if target != null:
		desired_position = _follow_point()
	apply_snap()


func _process(delta: float) -> void:
	if target != null:
		var weight: float = 1.0 if follow_rate <= 0.0 else 1.0 - exp(-follow_rate * delta)
		desired_position = desired_position.lerp(_follow_point(), weight)
	apply_snap()


func texel_size() -> float:
	return size / float(virtual_height)


func apply_snap() -> void:
	var basis_now: Basis = global_basis.orthonormalized()
	if not snap_enabled:
		global_position = desired_position
		texel_residual = Vector2.ZERO
		return
	var snapped: Vector3 = snap_to_texel_grid(desired_position, basis_now, texel_size())
	var offset: Vector3 = basis_now.inverse() * (desired_position - snapped)
	texel_residual = Vector2(offset.x, offset.y) / texel_size()
	global_position = snapped


static func snap_to_texel_grid(world_position: Vector3, view_basis: Basis, texel: float) -> Vector3:
	var local: Vector3 = view_basis.inverse() * world_position
	local.x = roundf(local.x / texel) * texel
	local.y = roundf(local.y / texel) * texel
	return view_basis * local


func _follow_point() -> Vector3:
	return target.global_position + global_basis.orthonormalized().z * follow_distance
