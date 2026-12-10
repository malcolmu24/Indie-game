extends GdUnitTestSuite

const LEONA: PackedScene = preload("res://assets/models/bosses/boss_leona.tscn")
const RIG_SCENE: PackedScene = preload("res://src/player/character/modular_character.tscn")


func test_leona_visual_reads_at_boss_height_with_ledger_gesture() -> void:
	var leona: BossVisual = auto_free(LEONA.instantiate()) as BossVisual
	add_child(leona)
	assert_int(_triangles(leona)).is_less_equal(1500)
	_assert_palette_atlas(leona, 128)
	var bounds: AABB = _bounds(leona)
	assert_float(bounds.position.y).is_equal_approx(0.0, 0.001)
	assert_float(bounds.end.y).is_between(1.76, 1.80)
	assert_object(leona.model.get_node("Body/ArmLedger")).is_not_null()
	assert_bool(leona.actions().has("gesture")).is_true()
	leona.play_action(&"gesture")
	assert_str(String(leona.current_action())).is_equal("gesture")


func test_margin_coat_uses_authored_long_coat_in_shared_outerwear_slot() -> void:
	var rig: ModularCharacter = auto_free(RIG_SCENE.instantiate()) as ModularCharacter
	add_child(rig)
	var appearance := CharacterAppearance.from_dict({"outerwear_id": "outer_margin_coat"})
	rig.apply_appearance(appearance)
	var coat: MeshInstance3D = rig.get_node("Skeleton3D/Outfit/outerwear")
	var material := coat.material_override as ShaderMaterial
	assert_bool(material.get_shader_parameter(&"use_asset_atlas")).is_true()
	assert_float(coat.mesh.get_aabb().position.y).is_less(0.5)
	assert_bool(rig.get_node("Skeleton3D/Base/torso").visible).is_false()
	assert_bool(rig.get_node("Skeleton3D/Base/arms").visible).is_false()
	var triangles := 0
	for group: Node3D in [rig.get_node("Skeleton3D/Base"), rig.get_node("Skeleton3D/Outfit")]:
		for part: MeshInstance3D in group.get_children():
			if part.visible:
				triangles += floori(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3.0)
	assert_int(triangles).is_less_equal(1500)


func _parts(visual: PosedVisual) -> Array[Node]:
	return visual.model.find_children("*", "MeshInstance3D", true, false)


func _triangles(visual: PosedVisual) -> int:
	var count := 0
	for part: Node in _parts(visual):
		count += roundi((part as MeshInstance3D).mesh.get_faces().size() / 3.0)
	return count


func _bounds(visual: PosedVisual) -> AABB:
	var bounds := AABB()
	var first := true
	for part: Node in _parts(visual):
		var mesh := part as MeshInstance3D
		var local: Transform3D = visual.global_transform.affine_inverse() * mesh.global_transform
		var box: AABB = local * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	return bounds


func _assert_palette_atlas(visual: PosedVisual, size: int) -> void:
	var material := visual.atlas_material as ShaderMaterial
	assert_object(material.shader).is_same(preload("res://assets/shaders/toon.gdshader"))
	var atlas: Texture2D = material.get_shader_parameter(&"albedo_texture")
	assert_int(atlas.get_width()).is_equal(size)
	assert_int(atlas.get_height()).is_equal(size)
	var image: Image = atlas.get_image()
	image.convert(Image.FORMAT_RGBA8)
	var on_palette: Image = MasterPalette.quantize(image)
	on_palette.convert(Image.FORMAT_RGBA8)
	assert_bool(on_palette.get_data() == image.get_data()).is_true()
	for part: Node in _parts(visual):
		assert_object((part as MeshInstance3D).material_override).is_same(material)
