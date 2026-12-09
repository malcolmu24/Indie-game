class_name ModularCharacter
extends Node3D

signal attack_hit_window(active: bool)
signal action_finished(action: StringName)

const Graybox := preload("res://src/player/character/slayer_graybox.gd")
const SlayerMeshes := preload("res://src/player/character/slayer_meshes.gd")
const Palette := preload("res://src/player/character/slayer_palette.gd")
const Motions := preload("res://src/player/character/slayer_motions.gd")
const SLOTS := [&"head", &"outerwear", &"legs", &"footwear"]
const ACTIONS := [&"attack", &"hit", &"dodge"]
const BODY_WIDTHS := {"body_slim": 0.93, "body_broad": 1.09}

@export var equipment: Array[CharacterSlot] = []

var _appearance: CharacterAppearance
var _bind_skin: Skin
var _material: ShaderMaterial
var _asset_material: ShaderMaterial
var _attack_in_progress := false
var _window_open := false

@onready var _skeleton: Skeleton3D = $Skeleton3D
@onready var _base: Node3D = $Skeleton3D/Base
@onready var _outfit: Node3D = $Skeleton3D/Outfit
@onready var _tree: AnimationTree = $AnimationTree


func _ready() -> void:
	Graybox.build_skeleton(_skeleton)
	_bind_skin = _skeleton.create_skin_from_rest_transforms()
	_material = Palette.material()
	_asset_material = Palette.material()
	_asset_material.set_shader_parameter(&"use_asset_atlas", true)
	for part: StringName in Graybox.REGIONS:
		_add_mesh_instance(_base, part)
	for slot: StringName in SLOTS:
		_add_mesh_instance(_outfit, slot)
	_tree.animation_finished.connect(_on_animation_finished)
	Motions.setup(_tree, $AnimationPlayer, _skeleton)
	apply_appearance(_appearance if _appearance != null else CharacterAppearance.new())


func apply_appearance(a: CharacterAppearance) -> void:
	if a == null:
		return
	_appearance = a
	if _material == null:
		return
	_skeleton.scale.x = BODY_WIDTHS.get(a.body_type, 1.0)
	Palette.apply(_material, a)
	Palette.apply(_asset_material, a)
	var item_ids := {
		&"head": a.head_id,
		&"outerwear": a.outerwear_id,
		&"legs": a.legs_id,
		&"footwear": a.footwear_id
	}
	var covered: Array[StringName] = []
	for slot: StringName in SLOTS:
		var item := _find_equipment(slot, StringName(item_ids[slot]))
		var instance := _outfit.get_node(NodePath(slot)) as MeshInstance3D
		var mesh: Mesh = null
		if item != null and item not in equipment:
			mesh = SlayerMeshes.skinned(_skeleton, item.id)
		instance.mesh = mesh if mesh != null else (item.mesh if item != null else null)
		instance.material_override = _asset_material if mesh != null else _material
		instance.skin = item.skin if item != null and item.skin != null else _bind_skin
		instance.visible = instance.mesh != null
		if instance.visible:
			covered.append_array(item.covered_regions)
	for part: StringName in Graybox.REGIONS:
		var instance := _base.get_node(NodePath(part)) as MeshInstance3D
		var mesh: Mesh = null
		if part != &"face" or a.face_preset == "face_steady":
			mesh = SlayerMeshes.skinned(_skeleton, part)
		instance.mesh = mesh if mesh != null else Graybox.base_mesh(_skeleton, part, a.face_preset)
		instance.material_override = _asset_material if mesh != null else _material
		instance.visible = not covered.has(part)


func set_locomotion(speed_ratio: float) -> void:
	var blend: float = clampf(speed_ratio, 0.0, 1.0)
	_tree.set("parameters/locomotion/blend_position", blend)
	_tree.set("parameters/stride_rate/scale", clampf(blend * 2.0, 0.35, 1.5))


func play_attack() -> bool:
	if _attack_in_progress:
		return false
	_play_action(&"attack")
	return true


func play_hit() -> void:
	_play_action(&"hit")


func play_dodge() -> void:
	_play_action(&"dodge")


func _find_equipment(slot: StringName, id: StringName) -> CharacterSlot:
	if id == &"":
		return null
	for item: CharacterSlot in equipment:
		if item != null and item.slot == slot and item.id == id and item.mesh != null:
			return item
	return Graybox.equipment(_skeleton, slot, id)


func _add_mesh_instance(group: Node3D, id: StringName) -> void:
	var instance := MeshInstance3D.new()
	instance.name = id
	instance.material_override = _material
	instance.skin = _bind_skin
	group.add_child(instance)
	instance.skeleton = instance.get_path_to(_skeleton)


func _play_action(action: StringName) -> void:
	_attack_in_progress = action == &"attack"
	_set_attack_window(false)
	for other: StringName in ACTIONS:
		var request := AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT
		if other == action:
			request = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		_tree.set("parameters/%s/request" % other, request)


func _set_attack_window(active: bool) -> void:
	if active != _window_open:
		_window_open = active
		attack_hit_window.emit(active)


func _on_animation_finished(animation: StringName) -> void:
	if animation == &"attack":
		_attack_in_progress = false
	if animation in ACTIONS:
		action_finished.emit(animation)
