class_name ModularCharacter
extends Node3D

signal attack_hit_window(active: bool)
signal action_finished(action: StringName)

const Graybox := preload("res://src/player/character/slayer_graybox.gd")
const Palette := preload("res://src/player/character/slayer_palette.gd")
const Motions := preload("res://src/player/character/slayer_motions.gd")
const SLOTS := [&"head", &"outerwear", &"legs", &"footwear"]
const ACTIONS := [&"attack", &"hit", &"dodge"]

@export var equipment: Array[CharacterSlot] = []

var _appearance: CharacterAppearance
var _bind_skin: Skin
var _material: ShaderMaterial
var _window_open := false

@onready var _skeleton: Skeleton3D = $Skeleton3D
@onready var _base: Node3D = $Skeleton3D/Base
@onready var _outfit: Node3D = $Skeleton3D/Outfit
@onready var _tree: AnimationTree = $AnimationTree


func _ready() -> void:
	Graybox.build_skeleton(_skeleton)
	_bind_skin = _skeleton.create_skin_from_rest_transforms()
	_material = Palette.material()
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
	_skeleton.scale.x = 1.09 if a.body_type == &"b" else 1.0
	Palette.apply(_material, a)
	var covered: Array[StringName] = []
	for slot: StringName in SLOTS:
		var item_id := StringName(a.slots.get(slot, &""))
		var item := _find_equipment(slot, item_id)
		if slot == &"head" and item == null:
			item = _find_equipment(slot, a.hair_id)
		var instance := _outfit.get_node(NodePath(slot)) as MeshInstance3D
		instance.mesh = item.mesh if item != null else null
		instance.skin = item.skin if item != null and item.skin != null else _bind_skin
		instance.visible = instance.mesh != null
		if instance.visible:
			covered.append_array(item.covered_regions)
	for part: StringName in Graybox.REGIONS:
		var instance := _base.get_node(NodePath(part)) as MeshInstance3D
		instance.mesh = Graybox.base_mesh(_skeleton, part, a)
		instance.visible = not covered.has(part)


func set_locomotion(speed_ratio: float) -> void:
	_tree.set("parameters/locomotion/blend_position", clampf(speed_ratio, 0.0, 1.0))


func play_attack() -> void:
	_play_action(&"attack")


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
	if animation in ACTIONS:
		action_finished.emit(animation)
