class_name PosedVisual
extends Node3D

## Rigid-part graybox model posed by code-built animations. Every MeshInstance3D under `model`
## is a part whose origin is its pivot; `_poses()` keys part rotations (degrees) and offsets.
## Pose table: { action: [length, loops, { "Part/Path": [[time, degrees, offset], ...] }] }.

signal action_finished(action: StringName)

const HELD_ACTIONS: Array[StringName] = [&"windup", &"defeat"]

@export var atlas_material: Material
@export var library_name: StringName
@export var model: Node3D

var player: AnimationPlayer


func _ready() -> void:
	for part: Node in model.find_children("*", "MeshInstance3D", true, false):
		(part as MeshInstance3D).material_override = atlas_material
	player = AnimationPlayer.new()
	player.name = "Poses"
	add_child(player)
	player.root_node = player.get_path_to(model)
	player.add_animation_library(library_name, build_library(model, _poses()))
	player.animation_finished.connect(_on_animation_finished)
	play_action(&"idle")


func play_action(action: StringName) -> void:
	player.play(StringName("%s/%s" % [library_name, action]))


func current_action() -> StringName:
	return StringName(String(player.current_animation).get_slice("/", 1))


func actions() -> PackedStringArray:
	var names := PackedStringArray()
	for action: StringName in player.get_animation_library(library_name).get_animation_list():
		names.append(String(action))
	return names


func _poses() -> Dictionary:
	return {}


func _on_animation_finished(animation: StringName) -> void:
	var action := StringName(String(animation).get_slice("/", 1))
	action_finished.emit(action)
	if not HELD_ACTIONS.has(action):
		play_action(&"idle")


static func build_library(root: Node3D, poses: Dictionary) -> AnimationLibrary:
	var library := AnimationLibrary.new()
	var parts: Array[Node] = root.find_children("*", "MeshInstance3D", true, false)
	for action: StringName in poses:
		var spec: Array = poses[action]
		var keyed: Dictionary = spec[2]
		var animation := Animation.new()
		animation.length = spec[0]
		animation.loop_mode = Animation.LOOP_LINEAR if spec[1] else Animation.LOOP_NONE
		for part: Node in parts:
			var node := part as Node3D
			var path: NodePath = root.get_path_to(node)
			var frames: Array = keyed.get(String(path), [[0.0, Vector3.ZERO, Vector3.ZERO]])
			var turn: int = animation.add_track(Animation.TYPE_ROTATION_3D)
			var move: int = animation.add_track(Animation.TYPE_POSITION_3D)
			animation.track_set_path(turn, path)
			animation.track_set_path(move, path)
			for frame: Array in frames:
				var degrees: Vector3 = frame[1]
				var offset: Vector3 = frame[2]
				var euler: Vector3 = degrees * (PI / 180.0)
				animation.rotation_track_insert_key(turn, frame[0], Quaternion.from_euler(euler))
				animation.position_track_insert_key(move, frame[0], node.position + offset)
		library.add_animation(action, animation)
	return library
