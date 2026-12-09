extends GdUnitTestSuite

const SLAYER: PackedScene = preload("res://assets/models/slayer/slayer_visual.tscn")
const SLOTS: Array[String] = ["Head", "Outerwear", "Legs", "Footwear"]


func test_default_visual_replaces_covered_base_and_fits_budget() -> void:
	var visual: Node3D = auto_free(SLAYER.instantiate()) as Node3D
	add_child(visual)
	for slot_name: String in SLOTS:
		var slot: Node3D = visual.get_node(slot_name) as Node3D
		assert_bool((slot.get_node("Base") as Node3D).visible).is_false()
		assert_bool((slot.get_node("Equipped") as Node3D).visible).is_true()

	var bounds := AABB()
	var triangles := 0
	var mesh_count := 0
	for part: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		mesh_count += 1
		bounds = bounds.merge(part.get_aabb())
		triangles += roundi(part.mesh.get_faces().size() / 3.0)
		var material: StandardMaterial3D = part.material_override as StandardMaterial3D
		assert_object(material).is_not_null()
		assert_object(material.albedo_texture).is_not_null()
		assert_int(material.albedo_texture.get_width()).is_equal(128)
		assert_int(material.albedo_texture.get_height()).is_equal(128)
		assert_int(material.texture_filter).is_equal(BaseMaterial3D.TEXTURE_FILTER_NEAREST)
	assert_int(mesh_count).is_equal(6)
	assert_int(triangles).is_equal(1474)
	assert_float(bounds.position.y).is_equal_approx(0.0, 0.001)
	assert_float(bounds.end.y).is_equal_approx(1.75, 0.001)
