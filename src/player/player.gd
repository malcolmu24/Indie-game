class_name Player
extends CharacterBody3D

signal attack_requested
signal dodge_invulnerability_changed(active: bool)
signal dodge_cooldown_changed(active: bool)

@export var walk_speed: float = 4.0
@export var dodge_speed: float = 8.5
@export var dodge_duration: float = 0.26
@export var dodge_invulnerability: float = 0.18
@export var dodge_cooldown: float = 0.6
@export var character_scene: PackedScene
@export var state_machine: StateMachine
@export var sword: Hitbox
@export var health: HealthComponent
@export var movement_bounds: Rect2

var _dodge_pending: bool = false
var _attack_pending: bool = false
var _dodge_direction: Vector3
var _dodge_remaining: float
var _invulnerability_remaining: float
var _cooldown_remaining: float
var _previous_health: int
var _locomotion_blend: float
var _character: Node3D
var _uses_attack_window: bool = false
var _hit_stop_remaining: float = 0.0

@onready var _visual: Node3D = $Visual
@onready var _orbit: Node3D = $CameraOrbit


func _ready() -> void:
	if character_scene != null:
		_character = character_scene.instantiate() as Node3D
		$Visual/Placeholder.hide()
		_visual.add_child(_character)
		if _character is ModularCharacter:
			(_character as ModularCharacter).apply_appearance(GameState.appearance)
		_uses_attack_window = _character.has_signal(&"attack_hit_window")
		if _uses_attack_window:
			_character.connect(&"attack_hit_window", _on_attack_hit_window)
	if health != null:
		_previous_health = health.current
		health.changed.connect(_on_health_changed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dodge"):
		_dodge_pending = true
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		_attack_pending = true


func _physics_process(delta: float) -> void:
	if _hit_stop_remaining > 0.0:
		_hit_stop_remaining = maxf(_hit_stop_remaining - delta, 0.0)
		if _hit_stop_remaining == 0.0:
			_character.process_mode = Node.PROCESS_MODE_INHERIT
	_tick_dodge(delta)
	if state_machine != null and state_machine.state == &"dead":
		return
	var movement: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_back"
	)
	var direction: Vector3 = _orbit.global_basis * Vector3(movement.x, 0.0, movement.y)
	if _dodge_pending and _cooldown_remaining <= 0.0 and _dodge_remaining <= 0.0:
		_start_dodge(direction)
	_dodge_pending = false

	var dodging: bool = _dodge_remaining > 0.0
	var heading: Vector3 = _dodge_direction if dodging else direction
	if not heading.is_zero_approx():
		var local_heading: Vector3 = global_basis.inverse() * heading
		_visual.rotation.y = atan2(-local_heading.x, -local_heading.z)
	var speed: float = dodge_speed if dodging else walk_speed
	velocity.x = heading.x * speed
	velocity.z = heading.z * speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	var previous_position: Vector3 = position
	move_and_slide()
	if movement_bounds.has_area():
		position.x = clampf(position.x, movement_bounds.position.x, movement_bounds.end.x)
		position.z = clampf(position.z, movement_bounds.position.y, movement_bounds.end.y)
	if state_machine != null:
		var locomotion_state: StringName = &"move" if not movement.is_zero_approx() else &"idle"
		state_machine.transition(&"dodge" if dodging else locomotion_state)
	if _character != null and _character.has_method(&"set_locomotion"):
		var planar_speed: float = (position - previous_position).slide(Vector3.UP).length() / delta
		var blend: float = 0.5 * clampf(planar_speed / maxf(walk_speed, 0.001), 0.0, 1.0)
		_locomotion_blend = move_toward(_locomotion_blend, 0.0 if dodging else blend, 4.0 * delta)
		_character.call(&"set_locomotion", _locomotion_blend)
	if _attack_pending and not dodging:
		attack_requested.emit()
		_play_character_action(&"play_attack")
		if not _uses_attack_window:
			_on_attack_hit_window(true)
	_attack_pending = false


func _start_dodge(direction: Vector3) -> void:
	_dodge_direction = -_visual.global_basis.z if direction.is_zero_approx() else direction
	_dodge_direction = _dodge_direction.normalized()
	_dodge_remaining = dodge_duration
	_invulnerability_remaining = clampf(dodge_invulnerability, 0.0, dodge_duration)
	_cooldown_remaining = maxf(dodge_cooldown, dodge_duration)
	dodge_cooldown_changed.emit(true)
	if _invulnerability_remaining > 0.0:
		_set_dodge_invulnerability(true)
	_play_character_action(&"play_dodge")


func _tick_dodge(delta: float) -> void:
	_dodge_remaining = maxf(_dodge_remaining - delta, 0.0)
	if _invulnerability_remaining > 0.0:
		_invulnerability_remaining = maxf(_invulnerability_remaining - delta, 0.0)
		if _invulnerability_remaining == 0.0:
			_set_dodge_invulnerability(false)
	if _cooldown_remaining > 0.0:
		_cooldown_remaining = maxf(_cooldown_remaining - delta, 0.0)
		if _cooldown_remaining == 0.0:
			dodge_cooldown_changed.emit(false)


func _set_dodge_invulnerability(active: bool) -> void:
	if health != null:
		health.invulnerable = active
	dodge_invulnerability_changed.emit(active)


func _play_character_action(method: StringName) -> void:
	if _character != null and _character.has_method(method):
		_character.call(method)


func _on_attack_hit_window(active: bool) -> void:
	if active and sword != null:
		sword.strike(-_visual.global_basis.z)


func pause_hit_animation() -> void:
	if _uses_attack_window:
		_hit_stop_remaining = 0.045
		_character.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)


func _on_health_changed(current: int, _maximum: int) -> void:
	if current == 0 and state_machine != null:
		state_machine.transition(&"dead")
	elif current < _previous_health:
		_play_character_action(&"play_hit")
	_previous_health = current
