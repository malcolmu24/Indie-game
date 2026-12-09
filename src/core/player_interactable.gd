class_name PlayerInteractable
extends Interactable
## Interactable only the living player can use, from inside its volume, with `interact`.

signal player_in_range_changed(in_range: bool)

@export var prompt: Node3D

var _player: Player


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_show_prompt()


func player_in_range() -> bool:
	return _player != null and (_player.health == null or _player.health.current > 0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and player_in_range():
		get_viewport().set_input_as_handled()
		interact(_player)


func _on_body_entered(body: Node3D) -> void:
	var player: Player = body as Player
	if player != null:
		_player = player
		_show_prompt()
		player_in_range_changed.emit(true)


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_show_prompt()
		player_in_range_changed.emit(false)


func _show_prompt() -> void:
	if prompt != null:
		prompt.visible = _player != null
