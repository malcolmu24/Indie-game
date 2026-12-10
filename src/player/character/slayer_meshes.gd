extends RefCounted

const SOURCES: Dictionary[StringName, PackedScene] = {
	&"face": preload("res://assets/models/slayer/base_face.glb"),
	&"hands": preload("res://assets/models/slayer/base_hands.glb"),
	&"scalp": preload("res://assets/models/slayer/base_scalp.glb"),
	&"head_short_crop": preload("res://assets/models/slayer/head_hair.glb"),
	&"outer_courier_coat": preload("res://assets/models/slayer/outerwear_coat.glb"),
	&"outer_margin_coat": preload("res://assets/models/slayer/outerwear_margin_coat.glb"),
	&"legs_field_trousers": preload("res://assets/models/slayer/legs_trousers.glb"),
	&"foot_squared_boots": preload("res://assets/models/slayer/footwear_boots.glb"),
}

static var _meshes: Dictionary[StringName, ArrayMesh] = {}


static func skinned(skeleton: Skeleton3D, part: StringName) -> ArrayMesh:
	if not SOURCES.has(part):
		return null
	if _meshes.has(part):
		return _meshes[part]
	var source: Node3D = SOURCES[part].instantiate() as Node3D
	var instance: MeshInstance3D = source.find_children("*", "MeshInstance3D", true, false)[0]
	var result := ArrayMesh.new()
	for surface: int in instance.mesh.get_surface_count():
		var arrays: Array = instance.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		for vertex: Vector3 in vertices:
			var bind: Array = _bind(part, vertex)
			bones.append_array(
				PackedInt32Array([skeleton.find_bone(bind[0]), skeleton.find_bone(bind[1]), 0, 0])
			)
			weights.append_array(PackedFloat32Array([bind[2], 1.0 - bind[2], 0.0, 0.0]))
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	source.free()
	_meshes[part] = result
	return result


static func _bind(part: StringName, vertex: Vector3) -> Array:
	var side: String = "_l" if vertex.x < 0.0 else "_r"
	match part:
		&"hands":
			return [StringName("hand" + side), &"hips", 1.0]
		&"outer_courier_coat", &"outer_margin_coat":
			if part == &"outer_margin_coat" and vertex.y < 0.86:
				var skirt: float = 0.6 * (1.0 - smoothstep(0.5, 0.86, vertex.y))
				return [StringName("thigh" + side), &"hips", skirt]
			if absf(vertex.x) > 0.22 and vertex.y > 0.94:
				var shoulder: float = smoothstep(1.03, 1.16, vertex.y)
				return [StringName("upper_arm" + side), StringName("forearm" + side), shoulder]
			return [&"chest", &"hips", smoothstep(0.91, 1.18, vertex.y)]
		&"legs_field_trousers":
			var thigh: float = smoothstep(0.37, 0.55, vertex.y)
			return [StringName("thigh" + side), StringName("shin" + side), thigh]
		&"foot_squared_boots":
			return [StringName("foot" + side), &"hips", 1.0]
	return [&"head", &"hips", 1.0]
