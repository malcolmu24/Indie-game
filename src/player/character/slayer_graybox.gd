extends RefCounted

enum Channel { SKIN, FIXED_NEUTRAL, HEAD, OUTERWEAR, LEGS, FOOTWEAR, STRAP, AMBER }

const BONES := {
	&"hips": [&"", Vector3(0, 0.81, 0)],
	&"chest": [&"hips", Vector3(0, 1.04, 0)],
	&"head": [&"chest", Vector3(0, 1.43, 0)],
	&"upper_arm_l": [&"chest", Vector3(-0.235, 1.33, 0)],
	&"upper_arm_r": [&"chest", Vector3(0.235, 1.33, 0)],
	&"forearm_l": [&"upper_arm_l", Vector3(-0.255, 1.09, 0)],
	&"forearm_r": [&"upper_arm_r", Vector3(0.255, 1.09, 0)],
	&"hand_l": [&"forearm_l", Vector3(-0.265, 0.88, 0)],
	&"hand_r": [&"forearm_r", Vector3(0.265, 0.88, 0)],
	&"thigh_l": [&"hips", Vector3(-0.101, 0.83, 0)],
	&"thigh_r": [&"hips", Vector3(0.101, 0.83, 0)],
	&"shin_l": [&"thigh_l", Vector3(-0.103, 0.46, 0)],
	&"shin_r": [&"thigh_r", Vector3(0.103, 0.46, 0)],
	&"foot_l": [&"shin_l", Vector3(-0.104, 0.13, 0)],
	&"foot_r": [&"shin_r", Vector3(0.104, 0.13, 0)],
}
const REGIONS := [&"face", &"scalp", &"torso", &"arms", &"hands", &"legs", &"feet"]

static var _unit_box: Array


static func build_skeleton(skeleton: Skeleton3D) -> void:
	for bone: StringName in BONES:
		var def: Array = BONES[bone]
		var parent: StringName = def[0]
		var origin: Vector3 = def[1]
		var index := skeleton.add_bone(bone)
		if parent != &"":
			skeleton.set_bone_parent(index, skeleton.find_bone(parent))
			origin -= BONES[parent][1] as Vector3
		skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, origin))
	skeleton.reset_bone_poses()


static func base_mesh(
	skeleton: Skeleton3D, region: StringName, appearance: CharacterAppearance
) -> Mesh:
	var pieces: Array = []
	var wide_head := appearance.head_id == &"angular"
	var eye_height := 0.016 if appearance.face_preset == 1 else 0.023
	match region:
		&"face":
			var width := 0.243 if wide_head else 0.217
			pieces = [
				[&"head", Vector3(0, 1.55, 0), Vector3(width, 0.22, 0.185), Channel.SKIN, 5],
				[
					&"head",
					Vector3(0, 1.48, -0.011),
					Vector3(width * 0.84, 0.08, 0.183),
					Channel.SKIN,
					4
				],
				[&"head", Vector3(0, 1.554, -0.106), Vector3(0.043, 0.046, 0.037), Channel.SKIN, 6],
				[&"head", Vector3(0, 1.502, -0.104), Vector3(0.064, 0.013, 0.011), Channel.SKIN, 2],
				[
					&"head",
					Vector3(-0.052, 1.598, -0.094),
					Vector3(0.041, eye_height, 0.012),
					Channel.FIXED_NEUTRAL,
					0
				],
				[
					&"head",
					Vector3(0.052, 1.598, -0.094),
					Vector3(0.041, eye_height, 0.012),
					Channel.FIXED_NEUTRAL,
					0
				],
			]
		&"scalp":
			var width := 0.243 if wide_head else 0.217
			pieces = [
				[&"head", Vector3(0, 1.694, 0), Vector3(width, 0.112, 0.185), Channel.SKIN, 5]
			]
		&"torso":
			pieces = [
				[
					&"chest",
					Vector3(0, 1.228, 0),
					Vector3(0.372, 0.351, 0.209),
					Channel.FIXED_NEUTRAL,
					3
				],
				[
					&"hips",
					Vector3(0, 0.932, 0),
					Vector3(0.335, 0.25, 0.201),
					Channel.FIXED_NEUTRAL,
					2
				],
			]
		&"arms":
			pieces = _limbs(
				&"upper_arm",
				Vector3(0.241, 1.218, 0),
				Vector3(0.125, 0.253, 0.137),
				Channel.SKIN,
				5
			)
			pieces.append_array(
				_limbs(
					&"forearm",
					Vector3(0.258, 0.985, 0),
					Vector3(0.109, 0.234, 0.112),
					Channel.SKIN,
					5
				)
			)
		&"hands":
			pieces = _limbs(
				&"hand",
				Vector3(0.265, 0.846, -0.007),
				Vector3(0.111, 0.124, 0.106),
				Channel.SKIN,
				5
			)
		&"legs":
			pieces = _legs(Channel.FIXED_NEUTRAL, 2, 0.153)
		&"feet":
			pieces = _limbs(
				&"foot",
				Vector3(0.104, 0.057, -0.039),
				Vector3(0.138, 0.114, 0.224),
				Channel.SKIN,
				4
			)
	return _mesh(skeleton, pieces)


static func equipment(skeleton: Skeleton3D, slot: StringName, id: StringName) -> CharacterSlot:
	var result := CharacterSlot.new()
	result.slot = slot
	result.id = id
	var pieces: Array = []
	match slot:
		&"head":
			match id:
				&"short_hair", &"swept_hair":
					var sweep := 0.021 if id == &"swept_hair" else 0.0
					pieces = [
						[
							&"head",
							Vector3(sweep, 1.689, 0.013),
							Vector3(0.263, 0.122, 0.214),
							Channel.HEAD,
							2
						],
						[
							&"head",
							Vector3(sweep, 1.603, 0.075),
							Vector3(0.247, 0.134, 0.094),
							Channel.HEAD,
							1
						],
					]
				&"cap":
					pieces = [
						[
							&"head",
							Vector3(0, 1.691, 0),
							Vector3(0.269, 0.118, 0.227),
							Channel.HEAD,
							4
						],
						[
							&"head",
							Vector3(0, 1.64, -0.105),
							Vector3(0.261, 0.027, 0.15),
							Channel.HEAD,
							2
						],
					]
			result.covered_regions = [&"scalp"]
		&"outerwear":
			if id == &"house_jacket" or id == &"margin_coat":
				pieces = _coat(id == &"margin_coat")
			result.covered_regions = [&"torso", &"arms"]
		&"legs":
			if id == &"trousers":
				pieces = _legs(Channel.LEGS, 3, 0.176)
			result.covered_regions = [&"legs"]
		&"footwear":
			if id == &"boots":
				pieces = _limbs(
					&"foot",
					Vector3(0.107, 0.101, -0.039),
					Vector3(0.175, 0.152, 0.256),
					Channel.FOOTWEAR,
					2
				)
				pieces.append_array(
					_limbs(
						&"foot",
						Vector3(0.107, 0.019, -0.045),
						Vector3(0.181, 0.038, 0.266),
						Channel.FOOTWEAR,
						1
					)
				)
			result.covered_regions = [&"feet"]
	if pieces.is_empty():
		return null
	result.mesh = _mesh(skeleton, pieces)
	return result


static func _coat(long_hem: bool) -> Array:
	var hem := 0.19 if long_hem else 0.096
	var pieces: Array = [
		[&"chest", Vector3(0, 1.237, 0), Vector3(0.417, 0.364, 0.25), Channel.OUTERWEAR, 4],
		[&"hips", Vector3(0, 0.949, 0), Vector3(0.385, 0.264, 0.231), Channel.OUTERWEAR, 3],
		[
			&"hips",
			Vector3(-0.099, 0.827 - hem * 0.5, 0.051),
			Vector3(0.201, hem, 0.151),
			Channel.OUTERWEAR,
			3
		],
		[
			&"upper_arm_l",
			Vector3(-0.239, 1.346, 0),
			Vector3(0.164, 0.126, 0.187),
			Channel.OUTERWEAR,
			5
		],
		[
			&"chest",
			Vector3(0.013, 1.233, -0.132),
			Vector3(0.043, 0.403, 0.024),
			Channel.STRAP,
			6,
			0.71
		],
		[
			&"chest",
			Vector3(0.013, 1.233, 0.132),
			Vector3(0.042, 0.403, 0.024),
			Channel.STRAP,
			6,
			0.71
		],
		[
			&"chest",
			Vector3(0.076, 1.154, -0.15),
			Vector3(0.061, 0.052, 0.022),
			Channel.AMBER,
			5,
			0.71
		],
		[&"hips", Vector3(0.146, 0.92, 0.112), Vector3(0.109, 0.134, 0.092), Channel.AMBER, 2],
	]
	pieces.append_array(
		_limbs(
			&"upper_arm",
			Vector3(0.242, 1.219, 0),
			Vector3(0.144, 0.254, 0.163),
			Channel.OUTERWEAR,
			4
		)
	)
	pieces.append_array(
		_limbs(
			&"forearm", Vector3(0.257, 0.98, 0), Vector3(0.128, 0.222, 0.139), Channel.OUTERWEAR, 3
		)
	)
	return pieces


static func _legs(channel: Channel, shade: int, width: float) -> Array:
	var pieces := _limbs(
		&"thigh", Vector3(0.101, 0.654, 0), Vector3(width, 0.39, 0.183), channel, shade
	)
	pieces.append_array(
		_limbs(
			&"shin", Vector3(0.103, 0.294, 0), Vector3(width - 0.02, 0.377, 0.15), channel, shade
		)
	)
	return pieces


static func _limbs(
	bone: StringName, center: Vector3, size: Vector3, channel: Channel, shade: int
) -> Array:
	var left := Vector3(-center.x, center.y, center.z)
	return [
		[StringName("%s_l" % bone), left, size, channel, shade],
		[StringName("%s_r" % bone), center, size, channel, shade]
	]


static func _mesh(skeleton: Skeleton3D, pieces: Array) -> Mesh:
	if _unit_box.is_empty():
		_unit_box = BoxMesh.new().get_mesh_arrays()
	var vertices: PackedVector3Array = _unit_box[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = _unit_box[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = _unit_box[Mesh.ARRAY_INDEX]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in pieces:
		var bone := skeleton.find_bone(part[0])
		var center: Vector3 = part[1]
		var size: Vector3 = part[2]
		var angle: float = part[5] if part.size() > 5 else 0.0
		var rotation := Basis(Vector3.BACK, angle)
		for i: int in indices:
			var normal := rotation * normals[i]
			var bias := int(normal.y > 0.5) - int(normal.y < -0.5 or normal.z > 0.5)
			var shade := clampi(int(part[4]) + bias, 0, 7)
			surface.set_normal(normal)
			surface.set_uv((Vector2(shade, int(part[3])) + Vector2(0.5, 0.5)) / 8.0)
			surface.set_bones(PackedInt32Array([bone, 0, 0, 0]))
			surface.set_weights(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
			surface.add_vertex(rotation * (vertices[i] * size) + center)
	surface.index()
	return surface.commit()
