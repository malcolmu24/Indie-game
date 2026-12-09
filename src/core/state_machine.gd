class_name StateMachine
extends Node

signal transitioned(previous: StringName, next: StringName)

@export var state: StringName = &"idle"


func transition(next: StringName) -> void:
	if state == next:
		return
	var previous: StringName = state
	state = next
	transitioned.emit(previous, state)
