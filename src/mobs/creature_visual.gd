class_name CreatureVisual
extends Node3D

var _body: Node3D
var _limbs: Array[Node3D] = []
var _kind: MobDef.Movement
var _materials: Dictionary[Color, StandardMaterial3D] = {}
var _parts: Array[MeshInstance3D] = []
var _hurt_shapes: Array[CollisionShape3D] = []


func build(kind: MobDef.Movement) -> void:
	_kind = kind
	name = "CreatureVisual"
	_body = Node3D.new()
	add_child(_body)
	match kind:
		MobDef.Movement.POUNCE:
			_spider()
		MobDef.Movement.SCURRY:
			_rat()
		_:
			_biped()


func build_hurt_shapes(hurtbox: Hurtbox) -> void:
	for part: MeshInstance3D in _parts:
		var bounds: AABB = part.get_aabb()
		var shape := BoxShape3D.new()
		shape.size = bounds.size * part.global_basis.get_scale()
		var collider := CollisionShape3D.new()
		collider.shape = shape
		hurtbox.add_child(collider)
		_hurt_shapes.append(collider)
	update_hurt_shapes()


func update_hurt_shapes() -> void:
	for i: int in _hurt_shapes.size():
		var part: MeshInstance3D = _parts[i]
		_hurt_shapes[i].global_transform = part.global_transform.orthonormalized()


func pose(phase: Mob.Phase, time: float, speed_ratio: float) -> void:
	var t: float = floorf(time * 12.0) / 12.0
	var stride: float = minf(speed_ratio, 1.0)
	var frequency: float = 8.0
	match _kind:
		MobDef.Movement.POUNCE, MobDef.Movement.SCURRY:
			frequency = 19.0
		MobDef.Movement.SHAMBLE, MobDef.Movement.STOMP:
			frequency = 6.0
	for i: int in _limbs.size():
		_limbs[i].rotation.x = sin(t * frequency + i * PI) * stride * 0.54
	_body.position.y = absf(sin(t * frequency)) * stride * 0.08
	_body.rotation.x = 0.0
	_body.rotation.z = sin(t * frequency) * stride * 0.06
	if phase == Mob.Phase.WINDUP:
		_body.rotation.x = -0.24
		_body.position.y = -0.08
		if _limbs.size() == 4:
			_limbs[0].rotation.x = -1.35
			_limbs[1].rotation.x = -1.6 if _kind == MobDef.Movement.STOMP else -0.55
	elif phase == Mob.Phase.STRIKE:
		_body.rotation.x = 0.30
		if _kind == MobDef.Movement.POUNCE:
			_body.position.y = 0.24
		elif _limbs.size() == 4:
			_limbs[0].rotation.x = -0.95


func _spider() -> void:
	var shell := Color("#573954")
	var joint := Color("#80566e")
	_ellipsoid(_body, Vector3(0, 0.38, 0.26), Vector3(0.76, 0.63, 0.96), shell)
	_ellipsoid(_body, Vector3(0, 0.29, -0.32), Vector3(0.54, 0.44, 0.55), joint)
	for side: float in [-1.0, 1.0]:
		_box(_body, Vector3(side * 0.11, 0.36, -0.55), Vector3(0.09, 0.07, 0.05), Color("#fb6049"))
		for i: int in 4:
			var leg: Node3D = _pivot(Vector3(side * 0.22, 0.31, (i - 1.5) * 0.22))
			var knee := Vector3(side * (0.43 + 0.07 * (i % 2)), 0.20, (i - 1.5) * 0.2)
			var foot := knee + Vector3(side * 0.23, -0.48, (i - 1.5) * 0.1)
			_rod(leg, Vector3.ZERO, knee, 0.08, joint)
			_rod(leg, knee, foot, 0.065, shell)


func _rat() -> void:
	var fur := Color("#826756")
	var skin := Color("#cb8993")
	_ellipsoid(_body, Vector3(0, 0.30, 0.12), Vector3(0.53, 0.48, 0.88), fur)
	_ellipsoid(_body, Vector3(0, 0.30, -0.32), Vector3(0.42, 0.37, 0.61), fur)
	_box(_body, Vector3(0, 0.26, -0.62), Vector3(0.14, 0.12, 0.10), skin)
	_rod(_body, Vector3(0, 0.22, 0.47), Vector3(0.11, 0.12, 0.84), 0.08, skin)
	_rod(_body, Vector3(0.11, 0.12, 0.84), Vector3(0.36, 0.11, 1.03), 0.05, skin)
	for side: float in [-1.0, 1.0]:
		_ellipsoid(_body, Vector3(side * 0.16, 0.52, -0.23), Vector3(0.19, 0.24, 0.09), skin)
		_box(_body, Vector3(side * 0.14, 0.36, -0.49), Vector3(0.06, 0.06, 0.06), Color("#30222c"))
		for z: float in [-0.25, 0.3]:
			var leg: Node3D = _pivot(Vector3(side * 0.18, 0.22, z))
			_rod(leg, Vector3.ZERO, Vector3(side * 0.05, -0.19, -0.07), 0.10, fur)


func _biped() -> void:
	var skin := Color("#a5ad76")
	var cloth := Color("#564951")
	var size: float = 1.0
	var width: float = 0.47
	var bone: bool = _kind == MobDef.Movement.STRAFE
	match _kind:
		MobDef.Movement.STRAFE:
			skin = Color("#d8cda2")
			cloth = Color("#b4a784")
		MobDef.Movement.SKIRMISH:
			skin = Color("#75ad59")
			cloth = Color("#a34246")
			size = 0.77
			width = 0.50
		MobDef.Movement.STOMP:
			skin = Color("#638574")
			cloth = Color("#63483e")
			size = 1.36
			width = 0.72
	_body.scale = Vector3.ONE * size
	_box(_body, Vector3(0, 0.71, 0), Vector3(width * 0.86, 0.21, 0.26), cloth)
	if bone:
		_box(_body, Vector3(0, 1.01, 0.07), Vector3(0.11, 0.45, 0.14), skin)
		for i: int in 3:
			_box(_body, Vector3(0, 0.9 + i * 0.12, -0.04), Vector3(0.43, 0.055, 0.21), skin)
	else:
		_box(_body, Vector3(0, 1.00, 0), Vector3(width, 0.48, width * 0.61), cloth)
	_head(skin, cloth, bone, width)
	for side: float in [-1.0, 1.0]:
		var arm: Node3D = _pivot(Vector3(side * width * 0.58, 1.18, 0.02))
		var thick: float = 0.095 if bone else width * 0.34
		var end := Vector3(side * 0.035, -0.50, -0.09)
		_rod(arm, Vector3.ZERO, end, thick, skin)
		if _kind == MobDef.Movement.SKIRMISH and side > 0:
			_rod(arm, end, end + Vector3(0, 0, -0.34), 0.07, Color("#b3bec5"))
	for side: float in [-1.0, 1.0]:
		var leg: Node3D = _pivot(Vector3(side * width * 0.26, 0.66, 0))
		var thick: float = 0.09 if bone else width * 0.31
		_rod(leg, Vector3.ZERO, Vector3(0, -0.53, 0), thick, cloth)
		_box(leg, Vector3(0, -0.58, -0.04), Vector3(thick * 1.18, 0.14, 0.20), skin)


func _head(skin: Color, cloth: Color, bone: bool, width: float) -> void:
	var head_width: float = width * 0.7
	_box(_body, Vector3(0, 1.43, -0.04), Vector3(head_width, 0.31, 0.28), skin)
	for side: float in [-1.0, 1.0]:
		var eye := Vector3(side * head_width * 0.25, 1.46, -0.19)
		_box(_body, eye, Vector3(0.065, 0.055, 0.03), Color("#392938"))
		if _kind == MobDef.Movement.SKIRMISH:
			var ear := Vector3(side * head_width * 0.45, 1.48, -0.04)
			_rod(_body, ear, ear + Vector3(side * 0.20, 0.12, 0.02), 0.09, skin)
		elif _kind == MobDef.Movement.STOMP:
			_box(
				_body, eye + Vector3(0, -0.18, -0.08), Vector3(0.065, 0.13, 0.06), Color("#dad2a8")
			)
	if bone:
		_box(_body, Vector3(0, 1.26, -0.10), Vector3(0.23, 0.07, 0.18), skin)
	elif _kind == MobDef.Movement.SHAMBLE:
		_box(_body, Vector3(0.035, 1.59, -0.02), Vector3(0.28, 0.10, 0.30), cloth)


func _pivot(point: Vector3) -> Node3D:
	var limb := Node3D.new()
	limb.position = point
	_body.add_child(limb)
	_limbs.append(limb)
	return limb


func _rod(parent: Node3D, start: Vector3, end: Vector3, width: float, color: Color) -> void:
	var direction: Vector3 = end - start
	var part: MeshInstance3D = _box(
		parent, (start + end) * 0.5, Vector3(width, direction.length(), width), color
	)
	part.quaternion = Quaternion(Vector3.UP, direction.normalized())


func _box(parent: Node3D, point: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(parent, mesh, point, color)


func _ellipsoid(parent: Node3D, point: Vector3, size: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 8
	mesh.rings = 3
	_part(parent, mesh, point, color).scale = size


func _part(parent: Node3D, mesh: Mesh, point: Vector3, color: Color) -> MeshInstance3D:
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		_materials[color] = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = point
	part.material_override = _materials[color]
	parent.add_child(part)
	_parts.append(part)
	return part
