class_name Player
extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var state_machine: StateMachine
@export var sword: Hitbox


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
	if sword != null and Input.is_action_just_pressed(&"attack"):
		sword.strike()
