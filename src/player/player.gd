class_name Player
extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var state_machine: StateMachine
@export var sword: Hitbox
@export var health: HealthComponent

var _attack_pending: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		_attack_pending = true


func _physics_process(_delta: float) -> void:
	if state_machine != null and state_machine.state == &"dead":
		return
	var movement: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_back"
	)
	velocity = Vector3(movement.x, 0.0, movement.y) * walk_speed
	move_and_slide()
	if state_machine != null:
		var moving: bool = movement != Vector2.ZERO
		state_machine.transition(&"move" if moving else &"idle")
	if _attack_pending and sword != null:
		sword.strike()
	_attack_pending = false
