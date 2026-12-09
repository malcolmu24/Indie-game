class_name Hurtbox
extends Area3D

@export var health: HealthComponent


func receive(hit: DamageInfo) -> void:
	if health != null:
		health.damage(hit)
