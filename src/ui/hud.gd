class_name DungeonHUD
extends Control

@export var health: HealthComponent

@onready var _bar: ProgressBar = %HealthBar
@onready var _health_text: Label = %HealthText
@onready var _items: Label = %Items


func _ready() -> void:
	if health != null:
		health.changed.connect(show_health)
		show_health(health.current, health.maximum)


func show_health(current: int, maximum: int) -> void:
	_bar.max_value = maximum
	_bar.value = current
	_health_text.text = "%d / %d HP" % [current, maximum]


func show_items(tonics: int) -> void:
	_items.text = "Tonic x%d" % tonics
