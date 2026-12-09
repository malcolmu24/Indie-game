class_name Player
extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var state_machine: StateMachine
@export var sword: Hitbox
@export var health: HealthComponent
@export var movement_bounds: Rect2

var _attack_pending: bool = false

@onready var _character: ModularCharacter = get_node_or_null("ModularCharacter") as ModularCharacter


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
	if movement_bounds.has_area():
		position.x = clampf(position.x, movement_bounds.position.x, movement_bounds.end.x)
		position.z = clampf(position.z, movement_bounds.position.y, movement_bounds.end.y)
	if _character != null:
		_character.set_locomotion(movement.length() * 0.5)
		if not movement.is_zero_approx():
			_character.rotation.y = atan2(-movement.x, -movement.y)
	if state_machine != null:
		var moving: bool = movement != Vector2.ZERO
		state_machine.transition(&"move" if moving else &"idle")
	if _attack_pending:
		if _character != null:
			_character.play_attack()
		if sword != null:
			sword.strike()
	_attack_pending = false
