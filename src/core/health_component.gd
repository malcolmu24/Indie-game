class_name HealthComponent
extends Node

signal changed(current: int, maximum: int)
signal depleted

@export_range(1, 10000) var maximum: int = 100

var invulnerable: bool = false

@onready var current: int = maximum


func damage(hit: DamageInfo) -> void:
	if invulnerable or current <= 0 or hit.amount <= 0:
		return
	current = maxi(current - hit.amount, 0)
	AudioManager.play_combat_hit()
	changed.emit(current, maximum)
	if current == 0:
		depleted.emit()


func heal(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = mini(current + amount, maximum)
	changed.emit(current, maximum)
