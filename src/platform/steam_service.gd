extends Node

var _steam: Object


func _ready() -> void:
	if not Engine.has_singleton(&"Steam"):
		return
	var singleton: Object = Engine.get_singleton(&"Steam")
	var status: Dictionary = singleton.call(&"steamInitEx")
	if status.get("status", -1) == 0:
		_steam = singleton


func _process(_delta: float) -> void:
	if is_available():
		_steam.call(&"run_callbacks")


func is_available() -> bool:
	return is_instance_valid(_steam)


func unlock_achievement(achievement_id: StringName) -> void:
	if is_available() and _steam.call(&"setAchievement", String(achievement_id)):
		_steam.call(&"storeStats")
